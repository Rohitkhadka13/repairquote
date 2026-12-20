import logging
from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload, selectinload

from app.core.clock import utc_now
from app.core.errors import AppError
from app.core.problem_details import ProblemFieldError
from app.modules.businesses.eligibility import (
    is_accepted_shop_for_request,
    is_eligible_for_shop,
)
from app.modules.catalog.models import Area, DeviceBrand, DeviceModel, RepairCategory
from app.modules.notifications.models import NotificationType
from app.modules.quotes.lifecycle import (
    close_submitted_quotes,
    expire_overdue_requests,
    expire_request,
    record_request_status,
)
from app.modules.repair_requests.images import (
    ImageValidationError,
    PrivateImageStorage,
    ProcessedImage,
    process_image,
)
from app.modules.repair_requests.models import (
    MAX_IMAGES_PER_REQUEST,
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestImage,
    RepairRequestStatus,
)
from app.modules.repair_requests.schemas import RepairRequestCreate, RepairRequestUpdate
from app.modules.users.models import User

logger = logging.getLogger(__name__)

_LOAD_OPTIONS = (
    joinedload(RepairRequest.device_model).joinedload(DeviceModel.brand),
    joinedload(RepairRequest.repair_category),
    joinedload(RepairRequest.area).joinedload(Area.district),
    selectinload(RepairRequest.images),
)


def _not_found() -> AppError:
    return AppError(
        status_code=404,
        error_type="not-found",
        title="Not found",
        detail="The requested repair request was not found.",
    )


def _state_conflict(detail: str) -> AppError:
    return AppError(
        status_code=409,
        error_type="conflict",
        title="Conflict",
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


class RepairRequestService:
    """Owner-scoped repair request and private image operations."""

    def __init__(
        self,
        session: Session,
        storage: PrivateImageStorage,
        max_upload_bytes: int,
    ) -> None:
        self._session = session
        self._storage = storage
        self._max_upload_bytes = max_upload_bytes

    # -- drafts -----------------------------------------------------------------

    def create(self, user: User, data: RepairRequestCreate) -> tuple[RepairRequest, bool]:
        existing = self._find_by_client_id(user.id, data.client_request_id)
        if existing is not None:
            return existing, True

        self._validate_device(
            device_model_id=data.device_model_id,
            custom_device_label=data.custom_device_label,
        )
        self._validate_category(data.repair_category_id)
        self._validate_area(data.area_id)

        request = RepairRequest(
            consumer_user_id=user.id,
            client_request_id=data.client_request_id,
            device_model_id=data.device_model_id,
            custom_device_label=data.custom_device_label,
            repair_category_id=data.repair_category_id,
            description=data.description,
            area_id=data.area_id,
            status=RepairRequestStatus.draft.value,
        )
        self._session.add(request)
        try:
            self._session.flush()
            record_request_status(
                self._session,
                request,
                from_status=None,
                to_status=RepairRequestStatus.draft.value,
                actor_user_id=user.id,
            )
            self._session.commit()
        except IntegrityError:
            # A concurrent retry with the same client UUID won the insert.
            self._session.rollback()
            existing = self._find_by_client_id(user.id, data.client_request_id)
            if existing is None:
                raise
            return existing, True

        loaded = self._load_owned(user.id, request.id)
        if loaded is None:  # pragma: no cover - the row was just committed
            raise _not_found()
        return loaded, False

    def list_owned(
        self,
        user: User,
        *,
        status: RepairRequestStatus | None,
        limit: int,
        offset: int,
    ) -> tuple[list[RepairRequest], int]:
        expire_overdue_requests(self._session, consumer_user_id=user.id)

        filters = [RepairRequest.consumer_user_id == user.id]
        if status is not None:
            filters.append(RepairRequest.status == status.value)

        total = int(
            self._session.scalar(select(func.count()).select_from(RepairRequest).where(*filters))
            or 0
        )
        items = self._session.scalars(
            select(RepairRequest)
            .where(*filters)
            .options(*_LOAD_OPTIONS)
            .order_by(RepairRequest.created_at.desc(), RepairRequest.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def get_owned(self, user: User, request_id: UUID) -> RepairRequest:
        expire_overdue_requests(
            self._session,
            consumer_user_id=user.id,
            request_id=request_id,
        )
        request = self._load_owned(user.id, request_id)
        if request is None:
            raise _not_found()
        return request

    def update(self, user: User, request_id: UUID, data: RepairRequestUpdate) -> RepairRequest:
        request = self._load_owned(user.id, request_id, for_update=True)
        if request is None:
            raise _not_found()
        if request.status != RepairRequestStatus.draft.value:
            raise _state_conflict("Only draft requests can be edited.")

        fields_set = data.model_fields_set
        if data.device_model_id is not None:
            self._validate_device(
                device_model_id=data.device_model_id,
                custom_device_label=None,
            )
            request.device_model_id = data.device_model_id
            request.custom_device_label = None
        elif data.custom_device_label is not None:
            self._validate_device(
                device_model_id=None,
                custom_device_label=data.custom_device_label,
            )
            request.custom_device_label = data.custom_device_label
            request.device_model_id = None

        if "repair_category_id" in fields_set:
            self._validate_category(data.repair_category_id)
            request.repair_category_id = data.repair_category_id
        if "description" in fields_set:
            request.description = data.description
        if "area_id" in fields_set:
            self._validate_area(data.area_id)
            request.area_id = data.area_id

        self._session.commit()
        loaded = self._load_owned(user.id, request_id, populate_existing=True)
        if loaded is None:  # pragma: no cover - the row cannot disappear under an owner lock
            raise _not_found()
        return loaded

    def submit(self, user: User, request_id: UUID) -> RepairRequest:
        request = self._load_owned(user.id, request_id, for_update=True)
        if request is None:
            raise _not_found()

        if self._expire_if_due(request):
            self._session.commit()
            raise _state_conflict("This request has expired.")

        if request.status == RepairRequestStatus.submitted.value:
            return self.get_owned(user, request_id)
        if request.status != RepairRequestStatus.draft.value:
            raise _state_conflict("This request can no longer be submitted.")

        missing = []
        if request.repair_category_id is None:
            missing.append("repair_category_id")
        if request.description is None:
            missing.append("description")
        if request.area_id is None:
            missing.append("area_id")
        if missing:
            raise _invalid_field(
                missing[0],
                "required",
                "Complete the repair category, description, and area before submitting.",
            )

        now = utc_now()
        request.status = RepairRequestStatus.submitted.value
        request.submitted_at = now
        request.updated_at = now
        record_request_status(
            self._session,
            request,
            from_status=RepairRequestStatus.draft.value,
            to_status=RepairRequestStatus.submitted.value,
            actor_user_id=user.id,
            created_at=now,
        )
        self._session.commit()
        return self.get_owned(user, request_id)

    def cancel(self, user: User, request_id: UUID) -> RepairRequest:
        request = self._load_owned(user.id, request_id, for_update=True)
        if request is None:
            raise _not_found()

        if self._expire_if_due(request):
            self._session.commit()
            raise _state_conflict("This request has expired.")

        if request.status == RepairRequestStatus.cancelled.value:
            return self.get_owned(user, request_id)
        if request.status == RepairRequestStatus.accepted.value:
            raise _state_conflict("An accepted request cannot be cancelled.")
        if request.status == RepairRequestStatus.expired.value:
            raise _state_conflict("This request has expired.")

        now = utc_now()
        previous_status = request.status
        request.status = RepairRequestStatus.cancelled.value
        request.cancelled_at = now
        request.updated_at = now
        record_request_status(
            self._session,
            request,
            from_status=previous_status,
            to_status=RepairRequestStatus.cancelled.value,
            actor_user_id=user.id,
            reason="Cancelled by the customer.",
            created_at=now,
        )
        if previous_status == RepairRequestStatus.submitted.value:
            close_submitted_quotes(
                self._session,
                request.id,
                reason="The customer cancelled the repair request.",
                notify_type=NotificationType.request_cancelled,
                notification_title="Request cancelled",
                notification_body="The customer cancelled the repair request.",
            )
        self._session.commit()
        return self.get_owned(user, request_id)

    # -- images -----------------------------------------------------------------

    def add_image(self, user: User, request_id: UUID, raw: bytes) -> RepairRequestImage:
        request = self._load_owned(user.id, request_id, for_update=True)
        if request is None:
            raise _not_found()
        if request.status != RepairRequestStatus.draft.value:
            raise _state_conflict("Photos can only be added while the request is a draft.")

        if len(raw) > self._max_upload_bytes:
            raise AppError(
                status_code=413,
                error_type="request-too-large",
                title="Request too large",
                detail="The uploaded image exceeds the allowed size.",
            )

        existing_positions = {image.position for image in self._images_for(request.id)}
        if len(existing_positions) >= MAX_IMAGES_PER_REQUEST:
            raise _invalid_field(
                "file",
                "too-many-images",
                "You can add up to three photos.",
            )

        processed = self._process_upload(raw)
        position = next(
            candidate
            for candidate in range(1, MAX_IMAGES_PER_REQUEST + 1)
            if candidate not in existing_positions
        )
        storage_key = self._storage.save(request.id, processed.data)
        image = RepairRequestImage(
            request_id=request.id,
            storage_key=storage_key,
            content_type="image/jpeg",
            byte_size=len(processed.data),
            width=processed.width,
            height=processed.height,
            sha256=processed.sha256,
            position=position,
        )
        self._session.add(image)
        try:
            self._session.commit()
        except IntegrityError:
            self._session.rollback()
            self._storage.delete(storage_key)
            raise _state_conflict("The photo could not be added. Try again.") from None

        self._session.refresh(image)
        return image

    def delete_image(self, user: User, request_id: UUID, image_id: UUID) -> None:
        request = self._load_owned(user.id, request_id, for_update=True)
        if request is None:
            raise _not_found()
        if request.status != RepairRequestStatus.draft.value:
            raise _state_conflict("Photos can only be removed while the request is a draft.")

        image = self._session.scalar(
            select(RepairRequestImage).where(
                RepairRequestImage.id == image_id,
                RepairRequestImage.request_id == request_id,
            )
        )
        if image is None:
            raise _not_found()

        storage_key = image.storage_key
        self._session.delete(image)
        self._session.commit()
        try:
            self._storage.delete(storage_key)
        except OSError:
            logger.warning(
                "image_file_delete_failed",
                extra={"event": "image_file_delete_failed", "request_id": str(request_id)},
            )

    def get_image(self, user: User, request_id: UUID, image_id: UUID) -> RepairRequestImage:
        expire_overdue_requests(self._session, request_id=request_id)
        request = self._load_owned(user.id, request_id)
        if request is None and not (
            is_eligible_for_shop(self._session, user.id, request_id)
            or is_accepted_shop_for_request(self._session, user.id, request_id)
        ):
            raise _not_found()
        image = self._session.scalar(
            select(RepairRequestImage).where(
                RepairRequestImage.id == image_id,
                RepairRequestImage.request_id == request_id,
            )
        )
        if image is None:
            raise _not_found()
        return image

    # -- internals --------------------------------------------------------------

    def _find_by_client_id(self, user_id: UUID, client_request_id: UUID) -> RepairRequest | None:
        return self._session.scalar(
            select(RepairRequest)
            .where(
                RepairRequest.consumer_user_id == user_id,
                RepairRequest.client_request_id == client_request_id,
            )
            .options(*_LOAD_OPTIONS)
        )

    def _load_owned(
        self,
        user_id: UUID,
        request_id: UUID,
        *,
        for_update: bool = False,
        populate_existing: bool = False,
    ) -> RepairRequest | None:
        statement = (
            select(RepairRequest)
            .where(
                RepairRequest.id == request_id,
                RepairRequest.consumer_user_id == user_id,
            )
            .options(*_LOAD_OPTIONS)
        )
        if populate_existing:
            statement = statement.execution_options(populate_existing=True)
        if for_update:
            # Eager loading adds outer joins; lock only the request row.
            statement = statement.with_for_update(of=RepairRequest)
        return self._session.scalar(statement)

    def _images_for(self, request_id: UUID) -> list[RepairRequestImage]:
        return list(
            self._session.scalars(
                select(RepairRequestImage).where(RepairRequestImage.request_id == request_id)
            ).all()
        )

    def _expire_if_due(self, request: RepairRequest) -> bool:
        if (
            request.status == RepairRequestStatus.submitted.value
            and request.submitted_at is not None
            and request.submitted_at <= utc_now() - REQUEST_EXPIRY
        ):
            expire_request(self._session, request)
            return True
        return False

    def _validate_device(
        self,
        *,
        device_model_id: UUID | None,
        custom_device_label: str | None,
    ) -> None:
        if device_model_id is None:
            if custom_device_label is None:  # pragma: no cover - schema enforces this
                raise _invalid_field(
                    "custom_device_label", "required", "Select a device or enter a model name."
                )
            return

        model = self._session.scalar(
            select(DeviceModel)
            .join(DeviceBrand, DeviceModel.brand_id == DeviceBrand.id)
            .where(
                DeviceModel.id == device_model_id,
                DeviceModel.is_active.is_(True),
                DeviceBrand.is_active.is_(True),
            )
        )
        if model is None:
            raise _invalid_field(
                "device_model_id",
                "invalid",
                "Select an active device model.",
            )

    def _validate_category(self, category_id: UUID | None) -> None:
        if category_id is None:
            return
        category = self._session.scalar(
            select(RepairCategory).where(
                RepairCategory.id == category_id,
                RepairCategory.is_active.is_(True),
            )
        )
        if category is None:
            raise _invalid_field(
                "repair_category_id",
                "invalid",
                "Select an active repair category.",
            )

    def _validate_area(self, area_id: UUID | None) -> None:
        if area_id is None:
            return
        area = self._session.scalar(
            select(Area).where(Area.id == area_id, Area.is_active.is_(True))
        )
        if area is None:
            raise _invalid_field("area_id", "invalid", "Select an active area.")

    def _process_upload(self, raw: bytes) -> ProcessedImage:
        try:
            return process_image(raw)
        except ImageValidationError as exc:
            if exc.code in {"unsupported-format", "invalid-image"}:
                raise AppError(
                    status_code=415,
                    error_type="unsupported-media-type",
                    title="Unsupported media type",
                    detail=exc.message,
                    errors=[ProblemFieldError(field=exc.field, code=exc.code, message=exc.message)],
                ) from exc
            raise _invalid_field(exc.field, exc.code, exc.message) from exc
