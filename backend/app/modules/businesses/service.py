import logging
from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload, selectinload

from app.core.clock import utc_now
from app.core.errors import AppError
from app.core.problem_details import ProblemFieldError
from app.modules.businesses.eligibility import (
    BUSINESS_LOAD_OPTIONS,
    accepted_quote_business_id,
    eligible_request_filters,
    owned_business_for_user,
)
from app.modules.businesses.models import (
    Business,
    BusinessLocation,
    BusinessMember,
    BusinessMemberRole,
    BusinessMemberStatus,
    BusinessRepairCategory,
    BusinessServiceArea,
    BusinessStatus,
)
from app.modules.businesses.schemas import BusinessCreateRequest, BusinessUpdateRequest
from app.modules.catalog.models import Area, DeviceModel, District, RepairCategory
from app.modules.quotes.lifecycle import expire_overdue_requests
from app.modules.quotes.models import Quote
from app.modules.repair_requests.models import (
    RepairRequest,
    RepairRequestStatus,
)
from app.modules.users.models import User, UserStatus

logger = logging.getLogger(__name__)

_SHOP_REQUEST_LOAD_OPTIONS = (
    joinedload(RepairRequest.device_model).joinedload(DeviceModel.brand),
    joinedload(RepairRequest.repair_category),
    joinedload(RepairRequest.area).joinedload(Area.district),
    selectinload(RepairRequest.images),
)


def _not_found(detail: str = "No shop profile was found.") -> AppError:
    return AppError(
        status_code=404,
        error_type="not-found",
        title="Not found",
        detail=detail,
    )


def _conflict(detail: str) -> AppError:
    return AppError(
        status_code=409,
        error_type="conflict",
        title="Conflict",
        detail=detail,
    )


def _forbidden(detail: str) -> AppError:
    return AppError(
        status_code=403,
        error_type="forbidden",
        title="Forbidden",
        detail=detail,
    )


def _invalid_field(field: str, code: str, message: str) -> AppError:
    return AppError(
        status_code=422,
        error_type="validation-error",
        title="Validation failed",
        detail="The request contains invalid fields.",
        errors=[ProblemFieldError(field=field, code=code, message=message)],
    )


def _dedupe(values: list[UUID]) -> list[UUID]:
    return list(dict.fromkeys(values))


class BusinessService:
    """Owner-scoped shop onboarding and eligible-request inbox."""

    def __init__(self, session: Session) -> None:
        self._session = session

    # -- onboarding and profile -------------------------------------------------

    def create(self, user: User, data: BusinessCreateRequest) -> Business:
        existing = self._session.scalar(
            select(BusinessMember.id).where(
                BusinessMember.user_id == user.id,
                BusinessMember.role == BusinessMemberRole.owner.value,
                BusinessMember.status == BusinessMemberStatus.active.value,
            )
        )
        if existing is not None:
            raise _conflict("You already have a shop profile.")

        self._validate_areas(
            [data.area_id],
            field="area_id",
            code="invalid",
            message="Select an active area.",
        )
        service_area_ids = _dedupe([data.area_id, *data.service_area_ids])
        self._validate_areas(
            service_area_ids,
            field="service_area_ids",
            code="invalid",
            message="Select active service areas.",
        )
        category_ids = _dedupe(data.repair_category_ids)
        self._validate_categories(category_ids)

        now = utc_now()
        business = Business(
            name=data.name,
            description=data.description,
            phone=data.phone,
            status=BusinessStatus.pending.value,
            created_by_user_id=user.id,
            created_at=now,
            updated_at=now,
        )
        try:
            self._session.add(business)
            self._session.flush()
            self._session.add(
                BusinessMember(
                    business_id=business.id,
                    user_id=user.id,
                    role=BusinessMemberRole.owner.value,
                    status=BusinessMemberStatus.active.value,
                )
            )
            self._session.add(
                BusinessLocation(
                    business_id=business.id,
                    area_id=data.area_id,
                    address_line=data.address_line,
                    landmark=data.landmark,
                    is_primary=True,
                )
            )
            self._session.add_all(
                [
                    BusinessServiceArea(business_id=business.id, area_id=area_id)
                    for area_id in service_area_ids
                ]
            )
            self._session.add_all(
                [
                    BusinessRepairCategory(
                        business_id=business.id,
                        repair_category_id=category_id,
                    )
                    for category_id in category_ids
                ]
            )
            self._session.commit()
        except IntegrityError as exc:
            self._session.rollback()
            raise _conflict("You already have a shop profile.") from exc

        logger.info(
            "business_created",
            extra={
                "event": "business_created",
                "business_id": str(business.id),
                "user_id": str(user.id),
            },
        )
        return self._get_owned(user.id, populate_existing=True)

    def get_owned(self, user: User) -> Business:
        return self._get_owned(user.id)

    def get_public_profile(self, user: User, business_id: UUID) -> Business:
        has_quote = self._session.scalar(
            select(Quote.id)
            .join(RepairRequest, RepairRequest.id == Quote.repair_request_id)
            .where(
                Quote.business_id == business_id,
                RepairRequest.consumer_user_id == user.id,
            )
            .limit(1)
        )
        if has_quote is None:
            raise _not_found("No shop profile was found.")
        business = self._session.scalar(
            select(Business).where(Business.id == business_id).options(*BUSINESS_LOAD_OPTIONS)
        )
        if business is None:  # pragma: no cover - quote FK guarantees it exists
            raise _not_found("No shop profile was found.")
        return business

    def update(self, user: User, data: BusinessUpdateRequest) -> Business:
        business = owned_business_for_user(self._session, user.id, for_update=True)
        if business is None:
            raise _not_found()
        if business.status == BusinessStatus.closed.value:
            raise _conflict("A closed shop profile cannot be edited.")

        fields = data.model_fields_set
        if "name" in fields and data.name is not None:
            business.name = data.name
        if "description" in fields:
            business.description = data.description
        if "phone" in fields and data.phone is not None:
            business.phone = data.phone

        primary_location = self._primary_location(business)
        if "area_id" in fields and data.area_id is not None:
            self._validate_areas(
                [data.area_id],
                field="area_id",
                code="invalid",
                message="Select an active area.",
            )
            primary_location.area_id = data.area_id
            if all(row.area_id != data.area_id for row in business.service_areas):
                business.service_areas.append(
                    BusinessServiceArea(
                        business_id=business.id,
                        area_id=data.area_id,
                    )
                )
        if "address_line" in fields:
            primary_location.address_line = data.address_line
        if "landmark" in fields:
            primary_location.landmark = data.landmark

        now = utc_now()
        primary_location.updated_at = now
        business.updated_at = now
        self._session.commit()
        return self._get_owned(user.id, populate_existing=True)

    def replace_categories(self, user: User, category_ids: list[UUID]) -> Business:
        business = self._owned_for_edit(user.id)
        unique_ids = _dedupe(category_ids)
        self._validate_categories(unique_ids)

        business.repair_categories.clear()
        self._session.flush()
        business.repair_categories.extend(
            BusinessRepairCategory(
                business_id=business.id,
                repair_category_id=category_id,
            )
            for category_id in unique_ids
        )
        business.updated_at = utc_now()
        self._session.commit()
        return self._get_owned(user.id, populate_existing=True)

    def replace_service_areas(self, user: User, area_ids: list[UUID]) -> Business:
        business = self._owned_for_edit(user.id)
        unique_ids = _dedupe(area_ids)
        primary_location = self._primary_location(business)
        if primary_location.area_id not in unique_ids:
            raise _invalid_field(
                "service_area_ids",
                "primary-area-required",
                "Include the primary location area in your service areas.",
            )
        self._validate_areas(
            unique_ids,
            field="service_area_ids",
            code="invalid",
            message="Select active service areas.",
        )

        business.service_areas.clear()
        self._session.flush()
        business.service_areas.extend(
            BusinessServiceArea(business_id=business.id, area_id=area_id) for area_id in unique_ids
        )
        business.updated_at = utc_now()
        self._session.commit()
        return self._get_owned(user.id, populate_existing=True)

    # -- shop inbox -------------------------------------------------------------

    def list_inbox(
        self,
        user: User,
        *,
        limit: int,
        offset: int,
    ) -> tuple[list[RepairRequest], int]:
        business = self._require_active_business(user)
        expire_overdue_requests(self._session)
        now = utc_now()
        filters = eligible_request_filters(business, now=now)
        total = int(
            self._session.scalar(select(func.count()).select_from(RepairRequest).where(*filters))
            or 0
        )
        items = self._session.scalars(
            select(RepairRequest)
            .where(*filters)
            .options(*_SHOP_REQUEST_LOAD_OPTIONS)
            .order_by(RepairRequest.submitted_at.desc(), RepairRequest.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def get_inbox_request(self, user: User, request_id: UUID) -> RepairRequest:
        business = self._require_active_business(user)
        expire_overdue_requests(self._session, request_id=request_id)
        now = utc_now()
        request = self._session.scalar(
            select(RepairRequest)
            .where(
                RepairRequest.id == request_id,
                *eligible_request_filters(business, now=now),
            )
            .options(*_SHOP_REQUEST_LOAD_OPTIONS)
        )
        if request is None and accepted_quote_business_id(self._session, request_id) == business.id:
            request = self._session.scalar(
                select(RepairRequest)
                .where(
                    RepairRequest.id == request_id,
                    RepairRequest.status == RepairRequestStatus.accepted.value,
                )
                .options(*_SHOP_REQUEST_LOAD_OPTIONS)
            )
        if request is None:
            raise _not_found("The requested repair request was not found.")
        return request

    # -- internals --------------------------------------------------------------

    def _get_owned(
        self,
        user_id: UUID,
        *,
        populate_existing: bool = False,
    ) -> Business:
        business = owned_business_for_user(
            self._session,
            user_id,
            populate_existing=populate_existing,
        )
        if business is None:
            raise _not_found()
        return business

    def _owned_for_edit(self, user_id: UUID) -> Business:
        business = owned_business_for_user(self._session, user_id, for_update=True)
        if business is None:
            raise _not_found()
        if business.status == BusinessStatus.closed.value:
            raise _conflict("A closed shop profile cannot be edited.")
        return business

    def _require_active_business(self, user: User) -> Business:
        business = owned_business_for_user(self._session, user.id)
        if business is None:
            raise _forbidden("Set up a shop profile to use shop tools.")
        if business.status == BusinessStatus.pending.value:
            raise _forbidden("Your shop is awaiting approval.")
        if business.status == BusinessStatus.suspended.value:
            raise _forbidden("Your shop is suspended.")
        if business.status == BusinessStatus.closed.value:
            raise _forbidden("Your shop is closed.")
        if business.status != BusinessStatus.active.value:
            raise _forbidden("Your shop is not active.")
        return business

    @staticmethod
    def _primary_location(business: Business) -> BusinessLocation:
        for location in business.locations:
            if location.is_primary:
                return location
        if business.locations:  # pragma: no cover - schema enforces a primary row
            return business.locations[0]
        raise _not_found()

    def _validate_areas(
        self,
        area_ids: list[UUID],
        *,
        field: str,
        code: str,
        message: str,
    ) -> None:
        if not area_ids:
            return
        found = set(
            self._session.scalars(
                select(Area.id)
                .join(District, Area.district_id == District.id)
                .where(
                    Area.id.in_(area_ids),
                    Area.is_active.is_(True),
                    District.is_active.is_(True),
                )
            ).all()
        )
        if len(found) != len(area_ids):
            raise _invalid_field(field, code, message)

    def _validate_categories(self, category_ids: list[UUID]) -> None:
        if not category_ids:
            return
        found = set(
            self._session.scalars(
                select(RepairCategory.id).where(
                    RepairCategory.id.in_(category_ids),
                    RepairCategory.is_active.is_(True),
                )
            ).all()
        )
        if len(found) != len(category_ids):
            raise _invalid_field(
                "repair_category_ids",
                "invalid",
                "Select active repair categories.",
            )


class BusinessAdministrationService:
    """Operator-only status management used by the server CLI."""

    def __init__(self, session: Session) -> None:
        self._session = session

    def list_businesses(
        self,
        *,
        status: BusinessStatus | None,
        limit: int,
        offset: int,
    ) -> tuple[list[Business], int]:
        filters = []
        if status is not None:
            filters.append(Business.status == status.value)
        total = int(
            self._session.scalar(select(func.count()).select_from(Business).where(*filters)) or 0
        )
        items = self._session.scalars(
            select(Business)
            .where(*filters)
            .order_by(Business.created_at.desc(), Business.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def approve(
        self,
        operator: User,
        business_id: UUID,
        *,
        reason: str | None = None,
    ) -> Business:
        self._require_operator(operator)
        business = self._load_for_update(business_id)
        if business.status == BusinessStatus.active.value:
            return business
        if business.status == BusinessStatus.closed.value:
            raise _conflict("A closed business cannot be approved.")

        previous = business.status
        now = utc_now()
        business.status = BusinessStatus.active.value
        business.approved_by_user_id = operator.id
        business.approved_at = now
        business.updated_at = now
        self._commit_and_log(
            business,
            operator=operator,
            previous_status=previous,
            reason=reason,
        )
        return business

    def suspend(
        self,
        operator: User,
        business_id: UUID,
        *,
        reason: str,
    ) -> Business:
        self._require_operator(operator)
        if not reason or not reason.strip():
            raise _invalid_field("reason", "required", "A suspension reason is required.")
        business = self._load_for_update(business_id)
        if business.status == BusinessStatus.suspended.value:
            return business
        if business.status != BusinessStatus.active.value:
            raise _conflict("Only an active business can be suspended.")

        previous = business.status
        now = utc_now()
        business.status = BusinessStatus.suspended.value
        business.updated_at = now
        self._commit_and_log(
            business,
            operator=operator,
            previous_status=previous,
            reason=reason.strip(),
        )
        return business

    def close(
        self,
        operator: User,
        business_id: UUID,
        *,
        reason: str,
    ) -> Business:
        self._require_operator(operator)
        if not reason or not reason.strip():
            raise _invalid_field("reason", "required", "A closure reason is required.")
        business = self._load_for_update(business_id)
        if business.status == BusinessStatus.closed.value:
            return business

        previous = business.status
        now = utc_now()
        business.status = BusinessStatus.closed.value
        business.updated_at = now
        self._commit_and_log(
            business,
            operator=operator,
            previous_status=previous,
            reason=reason.strip(),
        )
        return business

    def promote_admin(self, user_email: str) -> User:
        return self._set_admin(user_email, is_admin=True)

    def demote_admin(self, user_email: str) -> User:
        return self._set_admin(user_email, is_admin=False)

    def _set_admin(self, user_email: str, *, is_admin: bool) -> User:
        email = user_email.strip().lower()
        user = self._session.scalar(select(User).where(User.email == email))
        if user is None:
            raise _not_found("No account with that email exists.")
        user.is_platform_admin = is_admin
        user.updated_at = utc_now()
        self._session.commit()
        logger.info(
            "platform_admin_changed",
            extra={
                "event": "platform_admin_changed",
                "user_id": str(user.id),
                "is_platform_admin": is_admin,
            },
        )
        return user

    def _require_operator(self, operator: User) -> None:
        if (
            not operator.is_platform_admin
            or operator.status != UserStatus.active.value
            or operator.deleted_at is not None
        ):
            raise _forbidden("An active platform administrator is required.")

    def _load_for_update(self, business_id: UUID) -> Business:
        business = self._session.scalar(
            select(Business).where(Business.id == business_id).with_for_update()
        )
        if business is None:
            raise _not_found("No business with that id was found.")
        return business

    def _commit_and_log(
        self,
        business: Business,
        *,
        operator: User,
        previous_status: str,
        reason: str | None,
    ) -> None:
        self._session.commit()
        logger.info(
            "business_status_changed",
            extra={
                "event": "business_status_changed",
                "business_id": str(business.id),
                "user_id": str(operator.id),
                "previous_status": previous_status,
                "new_status": business.status,
                "reason": reason,
            },
        )
