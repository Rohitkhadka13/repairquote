from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.modules.repair_requests.models import (
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestImage,
    RepairRequestStatus,
)


class DeviceModelSummary(BaseModel):
    id: UUID
    brand_id: UUID
    brand_name: str
    name: str
    release_year: int | None


class RepairCategorySummary(BaseModel):
    id: UUID
    name: str
    slug: str


class AreaSummary(BaseModel):
    id: UUID
    district_id: UUID
    district_name: str
    name: str


class RequestImageResponse(BaseModel):
    id: UUID
    content_type: str
    byte_size: int
    width: int
    height: int
    created_at: datetime
    url: str

    @classmethod
    def from_model(cls, request_id: UUID, image: RepairRequestImage) -> "RequestImageResponse":
        return cls(
            id=image.id,
            content_type=image.content_type,
            byte_size=image.byte_size,
            width=image.width,
            height=image.height,
            created_at=image.created_at,
            url=f"/api/v1/repair-requests/{request_id}/images/{image.id}",
        )


class RepairRequestResponse(BaseModel):
    id: UUID
    client_request_id: UUID
    status: RepairRequestStatus
    device_model: DeviceModelSummary | None
    custom_device_label: str | None
    repair_category: RepairCategorySummary | None
    description: str | None
    area: AreaSummary | None
    images: list[RequestImageResponse]
    image_count: int
    created_at: datetime
    updated_at: datetime
    submitted_at: datetime | None
    cancelled_at: datetime | None
    expired_at: datetime | None
    expires_at: datetime | None

    @classmethod
    def from_model(cls, request: RepairRequest) -> "RepairRequestResponse":
        device = None
        if request.device_model is not None:
            device = DeviceModelSummary(
                id=request.device_model.id,
                brand_id=request.device_model.brand_id,
                brand_name=request.device_model.brand.name,
                name=request.device_model.name,
                release_year=request.device_model.release_year,
            )

        category = None
        if request.repair_category is not None:
            category = RepairCategorySummary(
                id=request.repair_category.id,
                name=request.repair_category.name,
                slug=request.repair_category.slug,
            )

        area = None
        if request.area is not None:
            area = AreaSummary(
                id=request.area.id,
                district_id=request.area.district_id,
                district_name=request.area.district.name,
                name=request.area.name,
            )

        expires_at = None
        if request.submitted_at is not None:
            expires_at = request.submitted_at + REQUEST_EXPIRY

        return cls(
            id=request.id,
            client_request_id=request.client_request_id,
            status=RepairRequestStatus(request.status),
            device_model=device,
            custom_device_label=request.custom_device_label,
            repair_category=category,
            description=request.description,
            area=area,
            images=[
                RequestImageResponse.from_model(request.id, image)
                for image in sorted(request.images, key=lambda item: item.position)
            ],
            image_count=len(request.images),
            created_at=request.created_at,
            updated_at=request.updated_at,
            submitted_at=request.submitted_at,
            cancelled_at=request.cancelled_at,
            expired_at=request.expired_at,
            expires_at=expires_at,
        )


class RepairRequestListResponse(BaseModel):
    items: list[RepairRequestResponse]
    total: int
    limit: int
    offset: int


class _DeviceChoice(BaseModel):
    model_config = ConfigDict(extra="forbid")

    device_model_id: UUID | None = None
    custom_device_label: str | None = Field(default=None, max_length=120)

    @field_validator("custom_device_label")
    @classmethod
    def normalize_label(cls, value: str | None) -> str | None:
        if value is None:
            return None
        normalized = value.strip()
        if not normalized:
            raise ValueError("must not be blank")
        return normalized


class RepairRequestCreate(_DeviceChoice):
    client_request_id: UUID
    repair_category_id: UUID | None = None
    description: str | None = Field(default=None, max_length=2000)
    area_id: UUID | None = None

    @field_validator("description")
    @classmethod
    def normalize_description(cls, value: str | None) -> str | None:
        if value is None:
            return None
        normalized = value.strip()
        if not normalized:
            raise ValueError("must not be blank")
        return normalized

    @model_validator(mode="after")
    def require_one_device(self) -> "RepairRequestCreate":
        if (self.device_model_id is None) == (self.custom_device_label is None):
            raise ValueError("exactly one of device_model_id or custom_device_label is required")
        return self


class RepairRequestUpdate(_DeviceChoice):
    # Fields omitted by the client are left unchanged. Nullable fields clear
    # the draft value when explicitly sent as null.
    repair_category_id: UUID | None = None
    description: str | None = Field(default=None, max_length=2000)
    area_id: UUID | None = None

    @field_validator("description")
    @classmethod
    def normalize_description(cls, value: str | None) -> str | None:
        if value is None:
            return None
        normalized = value.strip()
        if not normalized:
            raise ValueError("must not be blank")
        return normalized

    @model_validator(mode="after")
    def validate_patch(self) -> "RepairRequestUpdate":
        if not self.model_fields_set:
            raise ValueError("at least one field is required")

        device_fields = {"device_model_id", "custom_device_label"} & self.model_fields_set
        if len(device_fields) == 2:
            raise ValueError("update only one of device_model_id or custom_device_label")
        if device_fields:
            if "device_model_id" in device_fields and self.device_model_id is None:
                raise ValueError("device_model_id cannot be null")
            if "custom_device_label" in device_fields and self.custom_device_label is None:
                raise ValueError("custom_device_label cannot be null")
        return self


def build_request_response(request: RepairRequest) -> RepairRequestResponse:
    return RepairRequestResponse.from_model(request)
