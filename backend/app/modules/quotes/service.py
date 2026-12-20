import logging
from datetime import datetime, timedelta
from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload, selectinload

from app.core.clock import utc_now
from app.core.errors import AppError
from app.core.problem_details import ProblemFieldError
from app.modules.businesses.eligibility import (
    eligible_request_filters,
    owned_business_for_user,
)
from app.modules.businesses.models import (
    Business,
    BusinessLocation,
    BusinessStatus,
)
from app.modules.catalog.models import Area, DeviceModel
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import add_notification, notify_business_members
from app.modules.quotes.lifecycle import (
    close_submitted_quotes,
    expire_overdue_quotes,
    expire_overdue_requests,
    expire_request,
    record_quote_status,
    record_request_status,
)
from app.modules.quotes.models import (
    MAX_REVISION_CHAIN,
    Quote,
    QuoteStatus,
    QuoteStatusHistory,
)
from app.modules.quotes.schemas import (
    QuoteAcceptRequest,
    QuoteCreateRequest,
    QuoteDeclineRequest,
    QuoteRevisionRequest,
)
from app.modules.repair_requests.models import (
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestStatus,
)
from app.modules.users.models import User

logger = logging.getLogger(__name__)

_QUOTE_LOAD_OPTIONS = (
    joinedload(Quote.business)
    .selectinload(Business.locations)
    .joinedload(BusinessLocation.area)
    .joinedload(Area.district),
    joinedload(Quote.repair_request)
    .joinedload(RepairRequest.device_model)
    .joinedload(DeviceModel.brand),
    joinedload(Quote.repair_request).joinedload(RepairRequest.repair_category),
    joinedload(Quote.repair_request).joinedload(RepairRequest.area).joinedload(Area.district),
    joinedload(Quote.repair_request).joinedload(RepairRequest.consumer),
    joinedload(Quote.supersedes_quote),
    selectinload(Quote.status_history),
)


def _not_found(detail: str = "The requested estimate was not found.") -> AppError:
    return AppError(
        status_code=404,
        error_type="not-found",
        title="Not found",
        detail=detail,
    )


def _forbidden(detail: str) -> AppError:
    return AppError(
        status_code=403,
        error_type="forbidden",
        title="Forbidden",
        detail=detail,
    )


def _conflict(detail: str, *, error_type: str = "conflict", title: str = "Conflict") -> AppError:
    return AppError(
        status_code=409,
        error_type=error_type,
        title=title,
        detail=detail,
    )


def _quote_not_acceptable(detail: str = "This estimate is no longer available.") -> AppError:
    return _conflict(
        detail,
        error_type="quote-not-acceptable",
        title="Estimate cannot be accepted",
    )


def _invalid_field(field: str, code: str, message: str) -> AppError:
    return AppError(
        status_code=422,
        error_type="validation-error",
        title="Validation failed",
        detail="The request contains invalid fields.",
        errors=[ProblemFieldError(field=field, code=code, message=message)],
    )


class QuoteService:
    """Role-scoped quote submission, comparison, acceptance, and revisions."""

    def __init__(self, session: Session) -> None:
        self._session = session

    # -- shop operations --------------------------------------------------------

    def submit(
        self,
        user: User,
        request_id: UUID,
        data: QuoteCreateRequest,
    ) -> Quote:
        business = self._require_active_business(user)
        expire_overdue_requests(self._session, request_id=request_id)
        expire_overdue_quotes(self._session, request_id=request_id)

        request = self._session.scalar(
            select(RepairRequest)
            .where(
                RepairRequest.id == request_id,
                *eligible_request_filters(business),
            )
            .with_for_update()
        )
        if request is None:
            raise _not_found("The requested repair request was not found.")

        existing = self._session.scalar(
            select(Quote.id).where(
                Quote.repair_request_id == request_id,
                Quote.business_id == business.id,
                Quote.status == QuoteStatus.submitted.value,
            )
        )
        if existing is not None:
            raise _conflict("You already have a current estimate for this request.")

        now = utc_now()
        quote = self._new_quote(
            user=user,
            business=business,
            request=request,
            data=data,
            revision_no=self._next_revision_no(request_id, business.id),
            supersedes_quote_id=None,
            now=now,
        )
        self._session.add(quote)
        try:
            self._session.flush()
            self._session.refresh(quote)
            record_quote_status(
                self._session,
                quote,
                from_status=None,
                to_status=QuoteStatus.submitted.value,
                actor_user_id=user.id,
                created_at=now,
            )
            add_notification(
                self._session,
                user_id=request.consumer_user_id,
                notification_type=NotificationType.quote_submitted,
                title="New estimate received",
                body="A shop submitted an estimate for your repair request.",
                data={
                    "request_id": str(request.id),
                    "quote_id": str(quote.id),
                    "total_cost_npr": quote.total_cost_npr,
                },
            )
            self._session.commit()
        except IntegrityError:
            self._session.rollback()
            raise _conflict("You already have a current estimate for this request.") from None

        logger.info(
            "quote_submitted",
            extra={
                "event": "quote_submitted",
                "quote_id": str(quote.id),
                "request_id": str(request_id),
                "business_id": str(business.id),
            },
        )
        return self._load_quote(quote.id)

    def list_shop_quotes(
        self,
        user: User,
        *,
        limit: int,
        offset: int,
    ) -> tuple[list[Quote], int]:
        business = self._require_active_business(user)
        expire_overdue_quotes(self._session, business_id=business.id)
        filters = [Quote.business_id == business.id]
        total = int(
            self._session.scalar(select(func.count()).select_from(Quote).where(*filters)) or 0
        )
        items = self._session.scalars(
            select(Quote)
            .where(*filters)
            .options(*_QUOTE_LOAD_OPTIONS)
            .order_by(Quote.created_at.desc(), Quote.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def get_shop_quote(self, user: User, quote_id: UUID) -> Quote:
        business = self._require_active_business(user)
        quote = self._session.scalar(
            select(Quote)
            .where(Quote.id == quote_id, Quote.business_id == business.id)
            .options(*_QUOTE_LOAD_OPTIONS)
        )
        if quote is None:
            raise _not_found()
        expire_overdue_requests(self._session, request_id=quote.repair_request_id)
        expire_overdue_quotes(self._session, quote_id=quote.id)
        return self._load_quote(quote.id)

    def withdraw(self, user: User, quote_id: UUID) -> Quote:
        business = self._require_active_business(user)
        quote = self._session.scalar(
            select(Quote).where(Quote.id == quote_id, Quote.business_id == business.id)
        )
        if quote is None:
            raise _not_found()
        request, quote = self._lock_request_and_quote(quote)
        now = utc_now()
        if self._expire_locked_request_if_due(request, now):
            self._session.commit()
            raise _conflict("This repair request has expired.")
        if self._expire_locked_quote_if_due(quote, now):
            self._session.commit()
            raise _conflict("This estimate has expired.")

        if quote.status == QuoteStatus.withdrawn.value:
            return self._load_quote(quote.id)
        if quote.status != QuoteStatus.submitted.value:
            raise _conflict("Only a submitted estimate can be withdrawn.")

        quote.status = QuoteStatus.withdrawn.value
        quote.withdrawn_at = now
        quote.updated_at = now
        record_quote_status(
            self._session,
            quote,
            from_status=QuoteStatus.submitted.value,
            to_status=QuoteStatus.withdrawn.value,
            actor_user_id=user.id,
            reason="Withdrawn by the shop.",
            created_at=now,
        )
        add_notification(
            self._session,
            user_id=request.consumer_user_id,
            notification_type=NotificationType.quote_withdrawn,
            title="Estimate withdrawn",
            body="A shop withdrew its estimate for your repair request.",
            data={"request_id": str(request.id), "quote_id": str(quote.id)},
        )
        self._session.commit()
        logger.info(
            "quote_withdrawn",
            extra={
                "event": "quote_withdrawn",
                "quote_id": str(quote.id),
                "business_id": str(business.id),
            },
        )
        return self._load_quote(quote.id)

    def revise(
        self,
        user: User,
        quote_id: UUID,
        data: QuoteRevisionRequest,
    ) -> Quote:
        business = self._require_active_business(user)
        quote = self._session.scalar(
            select(Quote).where(Quote.id == quote_id, Quote.business_id == business.id)
        )
        if quote is None:
            raise _not_found()
        request, quote = self._lock_request_and_quote(quote)
        now = utc_now()
        if self._expire_locked_request_if_due(request, now):
            self._session.commit()
            raise _conflict("This repair request has expired.")
        if self._expire_locked_quote_if_due(quote, now):
            self._session.commit()
            raise _conflict("This estimate has expired.")

        if quote.status == QuoteStatus.submitted.value:
            if request.status != RepairRequestStatus.submitted.value:
                raise _conflict("This estimate can no longer be revised.")
            old_status = QuoteStatus.submitted.value
        elif quote.status == QuoteStatus.accepted.value:
            if request.status != RepairRequestStatus.accepted.value:
                raise _conflict("This estimate can no longer be revised.")
            old_status = QuoteStatus.accepted.value
        else:
            raise _conflict("Only a submitted or accepted estimate can be revised.")

        if self._revision_chain_length(quote) >= MAX_REVISION_CHAIN:
            raise _conflict("This estimate has reached its revision limit.")

        try:
            if old_status == QuoteStatus.submitted.value:
                # Release the one-open-quote-per-shop slot before inserting the
                # successor; both changes stay in this transaction.
                quote.status = QuoteStatus.superseded.value
                quote.updated_at = now
                record_quote_status(
                    self._session,
                    quote,
                    from_status=QuoteStatus.submitted.value,
                    to_status=QuoteStatus.superseded.value,
                    actor_user_id=user.id,
                    reason=data.reason,
                    created_at=now,
                )
                self._session.flush()

            revision = self._new_quote(
                user=user,
                business=business,
                request=request,
                data=data,
                revision_no=self._next_revision_no(request.id, business.id),
                supersedes_quote_id=quote.id,
                now=now,
            )
            self._session.add(revision)
            self._session.flush()
            self._session.refresh(revision)
            record_quote_status(
                self._session,
                revision,
                from_status=None,
                to_status=QuoteStatus.submitted.value,
                actor_user_id=user.id,
                reason=data.reason,
                created_at=now,
            )
            add_notification(
                self._session,
                user_id=request.consumer_user_id,
                notification_type=NotificationType.quote_revised,
                title="Revised estimate received",
                body="A shop sent a revised estimate for your repair request.",
                data={
                    "request_id": str(request.id),
                    "quote_id": str(revision.id),
                    "total_cost_npr": revision.total_cost_npr,
                },
            )
            self._session.commit()
        except IntegrityError as exc:
            self._session.rollback()
            logger.warning(
                "quote_revision_conflict",
                extra={
                    "event": "quote_revision_conflict",
                    "quote_id": str(quote.id),
                    "constraint": getattr(
                        getattr(exc.orig, "diag", None),
                        "constraint_name",
                        None,
                    ),
                },
            )
            raise _conflict("The revision could not be submitted. Refresh and try again.") from None

        logger.info(
            "quote_revised",
            extra={
                "event": "quote_revised",
                "quote_id": str(revision.id),
                "supersedes_quote_id": str(quote.id),
                "business_id": str(business.id),
            },
        )
        return self._load_quote(revision.id)

    # -- customer operations ----------------------------------------------------

    def list_for_request(
        self,
        user: User,
        request_id: UUID,
        *,
        limit: int,
        offset: int,
    ) -> tuple[list[Quote], int]:
        expire_overdue_requests(self._session, consumer_user_id=user.id, request_id=request_id)
        expire_overdue_quotes(self._session, request_id=request_id)
        owned = self._session.scalar(
            select(RepairRequest.id).where(
                RepairRequest.id == request_id,
                RepairRequest.consumer_user_id == user.id,
            )
        )
        if owned is None:
            raise _not_found("The requested repair request was not found.")

        filters = [
            Quote.repair_request_id == request_id,
            Quote.status.in_([QuoteStatus.submitted.value, QuoteStatus.accepted.value]),
        ]
        total = int(
            self._session.scalar(select(func.count()).select_from(Quote).where(*filters)) or 0
        )
        items = self._session.scalars(
            select(Quote)
            .where(*filters)
            .options(*_QUOTE_LOAD_OPTIONS)
            .order_by(Quote.created_at.desc(), Quote.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def get_quote(self, user: User, quote_id: UUID) -> tuple[str, Quote]:
        quote = self._session.scalar(
            select(Quote).where(Quote.id == quote_id).options(*_QUOTE_LOAD_OPTIONS)
        )
        if quote is None:
            raise _not_found()

        if quote.repair_request.consumer_user_id == user.id:
            expire_overdue_requests(
                self._session,
                consumer_user_id=user.id,
                request_id=quote.repair_request_id,
            )
            expire_overdue_quotes(self._session, quote_id=quote.id)
            quote = self._load_quote(quote.id)
            if quote.viewed_at is None:
                quote.viewed_at = utc_now()
                self._session.commit()
                quote = self._load_quote(quote.id)
            return "customer", quote

        business = owned_business_for_user(self._session, user.id)
        if (
            business is None
            or business.status != BusinessStatus.active.value
            or business.id != quote.business_id
        ):
            raise _not_found()
        expire_overdue_requests(self._session, request_id=quote.repair_request_id)
        expire_overdue_quotes(self._session, quote_id=quote.id)
        return "shop", self._load_quote(quote.id)

    def accept(
        self,
        user: User,
        quote_id: UUID,
        data: QuoteAcceptRequest,
    ) -> Quote:
        quote = self._session.scalar(
            select(Quote).where(Quote.id == quote_id).options(*_QUOTE_LOAD_OPTIONS)
        )
        if quote is None:
            raise _not_found()
        self._require_customer_or_owning_shop(user, quote)

        request, quote = self._lock_request_and_quote(quote)
        now = utc_now()
        if self._expire_locked_request_if_due(request, now):
            self._session.commit()
            raise _quote_not_acceptable("This repair request has expired.")
        if self._expire_locked_quote_if_due(quote, now):
            self._session.commit()
            raise _quote_not_acceptable()

        if quote.status == QuoteStatus.accepted.value:
            if request.status == RepairRequestStatus.accepted.value:
                return self._load_quote(quote.id)
            raise _quote_not_acceptable()

        if quote.status != QuoteStatus.submitted.value:
            raise _quote_not_acceptable()

        is_revision = request.status == RepairRequestStatus.accepted.value
        if request.status == RepairRequestStatus.submitted.value:
            if data.share_phone and not user.phone:
                raise _invalid_field(
                    "phone",
                    "required_for_consent",
                    "Add a phone number or decline contact sharing.",
                )
            self._accept_initial(user, request, quote, data, now)
        elif is_revision:
            self._accept_revision(user, request, quote, now)
        else:
            raise _quote_not_acceptable()

        try:
            self._session.commit()
        except IntegrityError:
            self._session.rollback()
            raise _quote_not_acceptable(
                "Another estimate was accepted first. Refresh to see the current state."
            ) from None

        logger.info(
            "quote_accepted",
            extra={
                "event": "quote_accepted",
                "quote_id": str(quote.id),
                "request_id": str(request.id),
                "business_id": str(quote.business_id),
                "revision": is_revision,
            },
        )
        return self._load_quote(quote.id)

    def decline(
        self,
        user: User,
        quote_id: UUID,
        data: QuoteDeclineRequest,
    ) -> Quote:
        quote = self._session.scalar(
            select(Quote).where(Quote.id == quote_id).options(*_QUOTE_LOAD_OPTIONS)
        )
        if quote is None:
            raise _not_found()
        self._require_customer_or_owning_shop(user, quote)

        request, quote = self._lock_request_and_quote(quote)
        now = utc_now()
        if self._expire_locked_request_if_due(request, now):
            self._session.commit()
            raise _quote_not_acceptable("This repair request has expired.")
        if self._expire_locked_quote_if_due(quote, now):
            self._session.commit()
            raise _quote_not_acceptable()

        if quote.status == QuoteStatus.declined.value:
            return self._load_quote(quote.id)
        if quote.status != QuoteStatus.submitted.value:
            raise _quote_not_acceptable("This estimate can no longer be declined.")
        if request.status not in {
            RepairRequestStatus.submitted.value,
            RepairRequestStatus.accepted.value,
        }:
            raise _quote_not_acceptable("This repair request is no longer open.")
        if (
            request.status == RepairRequestStatus.accepted.value
            and quote.supersedes_quote_id is None
        ):
            raise _quote_not_acceptable("Only a pending revision can be declined.")

        is_revision = request.status == RepairRequestStatus.accepted.value
        quote.status = QuoteStatus.declined.value
        quote.declined_at = now
        quote.updated_at = now
        record_quote_status(
            self._session,
            quote,
            from_status=QuoteStatus.submitted.value,
            to_status=QuoteStatus.declined.value,
            actor_user_id=user.id,
            reason=data.reason or ("Revision declined by the customer." if is_revision else None),
            created_at=now,
        )
        notify_business_members(
            self._session,
            business_id=quote.business_id,
            notification_type=NotificationType.quote_declined,
            title="Revision declined" if is_revision else "Estimate declined",
            body=(
                "A customer declined your revised estimate."
                if is_revision
                else "A customer declined your estimate."
            ),
            data={"request_id": str(request.id), "quote_id": str(quote.id)},
        )
        self._session.commit()
        logger.info(
            "quote_declined",
            extra={
                "event": "quote_declined",
                "quote_id": str(quote.id),
                "request_id": str(request.id),
                "business_id": str(quote.business_id),
            },
        )
        return self._load_quote(quote.id)

    def history(
        self,
        user: User,
        quote_id: UUID,
        *,
        limit: int,
        offset: int,
    ) -> tuple[list[QuoteStatusHistory], int, UUID]:
        quote = self._session.scalar(
            select(Quote)
            .where(Quote.id == quote_id)
            .options(
                joinedload(Quote.repair_request),
                joinedload(Quote.business),
            )
        )
        if quote is None:
            raise _not_found()
        is_owner = quote.repair_request.consumer_user_id == user.id
        if not is_owner:
            business = owned_business_for_user(self._session, user.id)
            if business is None:
                raise _not_found()
            if business.id != quote.business_id:
                raise _not_found()
            if business.status != BusinessStatus.active.value:
                raise _forbidden("Your shop must be active to use quote tools.")

        filters = [QuoteStatusHistory.quote_id == quote.id]
        total = int(
            self._session.scalar(
                select(func.count()).select_from(QuoteStatusHistory).where(*filters)
            )
            or 0
        )
        items = self._session.scalars(
            select(QuoteStatusHistory)
            .where(*filters)
            .order_by(QuoteStatusHistory.created_at, QuoteStatusHistory.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total, quote.repair_request.consumer_user_id

    # -- internals --------------------------------------------------------------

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

    def _require_customer_or_owning_shop(self, user: User, quote: Quote) -> None:
        if quote.repair_request.consumer_user_id == user.id:
            return
        business = owned_business_for_user(self._session, user.id)
        if business is not None and business.id == quote.business_id:
            raise _forbidden("Only the customer can accept or decline an estimate.")
        raise _not_found()

    def _lock_request_and_quote(self, quote: Quote) -> tuple[RepairRequest, Quote]:
        request = self._session.scalar(
            select(RepairRequest)
            .where(RepairRequest.id == quote.repair_request_id)
            .with_for_update()
        )
        locked_quote = self._session.scalar(
            select(Quote).where(Quote.id == quote.id).with_for_update()
        )
        if request is None or locked_quote is None:  # pragma: no cover - FK guarantees
            raise _not_found()
        return request, locked_quote

    def _accept_initial(
        self,
        user: User,
        request: RepairRequest,
        quote: Quote,
        data: QuoteAcceptRequest,
        now: datetime,
    ) -> None:
        quote.status = QuoteStatus.accepted.value
        quote.accepted_at = now
        quote.updated_at = now
        quote.share_phone = data.share_phone
        quote.contact_share_consent_at = now if data.share_phone else None
        record_quote_status(
            self._session,
            quote,
            from_status=QuoteStatus.submitted.value,
            to_status=QuoteStatus.accepted.value,
            actor_user_id=user.id,
            reason="Estimate accepted.",
            created_at=now,
        )

        request.status = RepairRequestStatus.accepted.value
        request.updated_at = now
        record_request_status(
            self._session,
            request,
            from_status=RepairRequestStatus.submitted.value,
            to_status=RepairRequestStatus.accepted.value,
            actor_user_id=user.id,
            reason="An estimate was accepted.",
            created_at=now,
        )

        close_submitted_quotes(
            self._session,
            request.id,
            reason="Another estimate was accepted.",
            exclude_quote_id=quote.id,
            notify_type=NotificationType.quote_declined,
            notification_title="Estimate not selected",
            notification_body="The customer chose another estimate.",
        )
        notify_business_members(
            self._session,
            business_id=quote.business_id,
            notification_type=NotificationType.quote_accepted,
            title="Estimate accepted",
            body=(
                "A customer accepted your estimate. Open the quote to see contact "
                "details if they shared their phone."
            ),
            data={
                "request_id": str(request.id),
                "quote_id": str(quote.id),
                "total_cost_npr": quote.total_cost_npr,
            },
        )

    def _accept_revision(
        self,
        user: User,
        request: RepairRequest,
        quote: Quote,
        now: datetime,
    ) -> None:
        old_accepted = self._session.scalar(
            select(Quote)
            .where(
                Quote.repair_request_id == request.id,
                Quote.status == QuoteStatus.accepted.value,
            )
            .with_for_update()
        )
        if (
            old_accepted is None
            or quote.supersedes_quote_id != old_accepted.id
            or old_accepted.business_id != quote.business_id
        ):
            raise _quote_not_acceptable("This revision is no longer awaiting approval.")

        old_accepted.status = QuoteStatus.superseded.value
        old_accepted.updated_at = now
        record_quote_status(
            self._session,
            old_accepted,
            from_status=QuoteStatus.accepted.value,
            to_status=QuoteStatus.superseded.value,
            actor_user_id=user.id,
            reason="A revision was approved.",
            created_at=now,
        )

        quote.status = QuoteStatus.accepted.value
        quote.accepted_at = now
        quote.updated_at = now
        quote.share_phone = old_accepted.share_phone
        quote.contact_share_consent_at = old_accepted.contact_share_consent_at
        record_quote_status(
            self._session,
            quote,
            from_status=QuoteStatus.submitted.value,
            to_status=QuoteStatus.accepted.value,
            actor_user_id=user.id,
            reason="Revision approved.",
            created_at=now,
        )
        notify_business_members(
            self._session,
            business_id=quote.business_id,
            notification_type=NotificationType.quote_accepted,
            title="Revision approved",
            body="A customer approved your revised estimate.",
            data={
                "request_id": str(request.id),
                "quote_id": str(quote.id),
                "total_cost_npr": quote.total_cost_npr,
            },
        )

    def _expire_locked_request_if_due(self, request: RepairRequest, now: datetime) -> bool:
        if (
            request.status == RepairRequestStatus.submitted.value
            and request.submitted_at is not None
            and request.submitted_at <= now - REQUEST_EXPIRY
        ):
            expire_request(self._session, request, now=now)
            return True
        return False

    def _expire_locked_quote_if_due(self, quote: Quote, now: datetime) -> bool:
        if quote.status == QuoteStatus.submitted.value and quote.expires_at <= now:
            quote.status = QuoteStatus.expired.value
            quote.updated_at = now
            record_quote_status(
                self._session,
                quote,
                from_status=QuoteStatus.submitted.value,
                to_status=QuoteStatus.expired.value,
                reason="The estimate expired.",
                created_at=now,
            )
            return True
        return False

    def _new_quote(
        self,
        *,
        user: User,
        business: Business,
        request: RepairRequest,
        data: QuoteCreateRequest,
        revision_no: int,
        supersedes_quote_id: UUID | None,
        now: datetime,
    ) -> Quote:
        return Quote(
            repair_request_id=request.id,
            business_id=business.id,
            created_by_user_id=user.id,
            revision_no=revision_no,
            supersedes_quote_id=supersedes_quote_id,
            status=QuoteStatus.submitted.value,
            labour_cost_npr=data.labour_cost_npr,
            parts_cost_npr=data.parts_cost_npr,
            part_quality=data.part_quality.value,
            estimated_days_min=data.estimated_days_min,
            estimated_days_max=data.estimated_days_max,
            expires_at=now + timedelta(days=data.expires_in_days),
            warranty_days=data.warranty_days,
            warranty_text=data.warranty_text,
            notes=data.notes,
            conditions=data.conditions,
            created_at=now,
            updated_at=now,
        )

    def _next_revision_no(self, request_id: UUID, business_id: UUID) -> int:
        current = self._session.scalar(
            select(func.max(Quote.revision_no)).where(
                Quote.repair_request_id == request_id,
                Quote.business_id == business_id,
            )
        )
        return int(current or 0) + 1

    def _revision_chain_length(self, quote: Quote) -> int:
        length = 1
        current = quote
        seen = {current.id}
        while current.supersedes_quote_id is not None:
            parent = self._session.get(Quote, current.supersedes_quote_id)
            if parent is None or parent.id in seen:
                break
            seen.add(parent.id)
            length += 1
            current = parent
        return length

    def _load_quote(self, quote_id: UUID) -> Quote:
        statement = (
            select(Quote)
            .where(Quote.id == quote_id)
            .options(*_QUOTE_LOAD_OPTIONS)
            .execution_options(populate_existing=True)
        )
        quote = self._session.scalar(statement)
        if quote is None:  # pragma: no cover - the row was just committed
            raise _not_found()
        return quote
