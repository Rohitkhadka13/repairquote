from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.core.phone import normalize_phone
from app.modules.businesses.models import Business, BusinessLocation
from app.modules.repair_requests.models import (
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestStatus,
)
from app.modules.repair_requests.schemas import (
    AreaSummary,
    DeviceModelSummary,
    RepairCategorySummary,
    RequestImageResponse,
)


def _trim_non_blank(value: str, field: str) -> str:
    normalized = value.strip()
    if not normalized:
        raise ValueError(f"{field} must not be blank")
    return normalized


class ShopAreaSummary(BaseModel):
    id: UUID
    district_id: UUID
    district_name: str
    name: str


class ShopCategorySummary(BaseModel):
    id: UUID
    name: str
    slug: str


class BusinessLocationResponse(BaseModel):
    id: UUID
    area: ShopAreaSummary
    address_line: str | None
    landmark: str | None
    is_primary: bool


class BusinessResponse(BaseModel):
    id: UUID
    name: str
    description: str | None
    phone: str
    status: str
    location: BusinessLocationResponse | None
    service_areas: list[ShopAreaSummary]
    repair_categories: list[ShopCategorySummary]
    created_at: datetime
    updated_at: datetime
    approved_at: datetime | None

    @classmethod
    def from_model(cls, business: Business) -> "BusinessResponse":
        primary_location: BusinessLocationResponse | None = None
        for location in sorted(
            business.locations,
            key=lambda item: (not item.is_primary, item.created_at, item.id),
        ):
            if location.is_primary or primary_location is None:
                primary_location = BusinessLocationResponse(
                    id=location.id,
                    area=ShopAreaSummary(
                        id=location.area.id,
                        district_id=location.area.district_id,
                        district_name=location.area.district.name,
                        name=location.area.name,
                    ),
                    address_line=location.address_line,
                    landmark=location.landmark,
                    is_primary=location.is_primary,
                )
                if location.is_primary:
                    break

        service_areas = [
            ShopAreaSummary(
                id=row.area.id,
                district_id=row.area.district_id,
                district_name=row.area.district.name,
                name=row.area.name,
            )
            for row in business.service_areas
        ]
        service_areas.sort(key=lambda item: (item.district_name, item.name, str(item.id)))

        categories = [
            ShopCategorySummary(
                id=row.repair_category.id,
                name=row.repair_category.name,
                slug=row.repair_category.slug,
            )
            for row in business.repair_categories
        ]
        categories.sort(key=lambda item: (item.name, str(item.id)))

        return cls(
            id=business.id,
            name=business.name,
            description=business.description,
            phone=business.phone,
            status=business.status,
            location=primary_location,
            service_areas=service_areas,
            repair_categories=categories,
            created_at=business.created_at,
            updated_at=business.updated_at,
            approved_at=business.approved_at,
        )


class BusinessCreateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str = Field(min_length=1, max_length=120)
    description: str | None = Field(default=None, max_length=1000)
    phone: str
    area_id: UUID
    address_line: str | None = Field(default=None, max_length=200)
    landmark: str | None = Field(default=None, max_length=120)
    service_area_ids: list[UUID] = Field(default_factory=list)
    repair_category_ids: list[UUID] = Field(default_factory=list)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        return _trim_non_blank(value, "name")

    @field_validator("description")
    @classmethod
    def normalize_description(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "description")

    @field_validator("phone")
    @classmethod
    def normalize_phone_number(cls, value: str) -> str:
        normalized = normalize_phone(value)
        if normalized is None:
            raise ValueError("must be a valid phone number in E.164 format")
        return normalized

    @field_validator("address_line")
    @classmethod
    def normalize_address_line(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "address_line")

    @field_validator("landmark")
    @classmethod
    def normalize_landmark(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "landmark")


class BusinessUpdateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str | None = Field(default=None, max_length=120)
    description: str | None = Field(default=None, max_length=1000)
    phone: str | None = None
    area_id: UUID | None = None
    address_line: str | None = Field(default=None, max_length=200)
    landmark: str | None = Field(default=None, max_length=120)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "name")

    @field_validator("description")
    @classmethod
    def normalize_description(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "description")

    @field_validator("phone")
    @classmethod
    def normalize_phone_number(cls, value: str | None) -> str | None:
        if value is None:
            return None
        normalized = normalize_phone(value)
        if normalized is None:
            raise ValueError("must be a valid phone number in E.164 format")
        return normalized

    @field_validator("address_line")
    @classmethod
    def normalize_address_line(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "address_line")

    @field_validator("landmark")
    @classmethod
    def normalize_landmark(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _trim_non_blank(value, "landmark")

    @model_validator(mode="after")
    def validate_patch(self) -> "BusinessUpdateRequest":
        if not self.model_fields_set:
            raise ValueError("at least one field is required")
        for required_field in ("name", "phone", "area_id"):
            if required_field in self.model_fields_set and getattr(self, required_field) is None:
                raise ValueError(f"{required_field} cannot be null")
        return self


class RepairCategoryIdsRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    repair_category_ids: list[UUID]


class ServiceAreaIdsRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    service_area_ids: list[UUID]


class ShopRequestResponse(BaseModel):
    """Eligible-shop view of an open request without customer identity."""

    id: UUID
    status: RepairRequestStatus
    device_model: DeviceModelSummary | None
    custom_device_label: str | None
    repair_category: RepairCategorySummary | None
    description: str | None
    area: AreaSummary | None
    images: list[RequestImageResponse]
    image_count: int
    submitted_at: datetime | None
    expires_at: datetime | None

    @classmethod
    def from_model(cls, request: RepairRequest) -> "ShopRequestResponse":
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
            submitted_at=request.submitted_at,
            expires_at=expires_at,
        )


class ShopRequestListResponse(BaseModel):
    items: list[ShopRequestResponse]
    total: int
    limit: int
    offset: int


class PublicBusinessResponse(BaseModel):
    """Public-safe shop profile for a customer with a quote relationship."""

    id: UUID
    name: str
    description: str | None
    phone: str
    primary_area: ShopAreaSummary | None
    service_areas: list[ShopAreaSummary]
    repair_categories: list[ShopCategorySummary]
    created_at: datetime

    @classmethod
    def from_model(cls, business: Business) -> "PublicBusinessResponse":
        primary_location: BusinessLocation | None = None
        for location in sorted(
            business.locations,
            key=lambda item: (not item.is_primary, item.created_at, item.id),
        ):
            if location.is_primary or primary_location is None:
                primary_location = location
                if location.is_primary:
                    break
        primary_area = None
        if primary_location is not None:
            primary_area = ShopAreaSummary(
                id=primary_location.area.id,
                district_id=primary_location.area.district_id,
                district_name=primary_location.area.district.name,
                name=primary_location.area.name,
            )
        service_areas = [
            ShopAreaSummary(
                id=row.area.id,
                district_id=row.area.district_id,
                district_name=row.area.district.name,
                name=row.area.name,
            )
            for row in business.service_areas
        ]
        service_areas.sort(key=lambda item: (item.district_name, item.name, str(item.id)))
        categories = [
            ShopCategorySummary(
                id=row.repair_category.id,
                name=row.repair_category.name,
                slug=row.repair_category.slug,
            )
            for row in business.repair_categories
        ]
        categories.sort(key=lambda item: (item.name, str(item.id)))
        return cls(
            id=business.id,
            name=business.name,
            description=business.description,
            phone=business.phone,
            primary_area=primary_area,
            service_areas=service_areas,
            repair_categories=categories,
            created_at=business.created_at,
        )
