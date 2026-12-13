from uuid import UUID

from pydantic import BaseModel, ConfigDict


class CatalogPage(BaseModel):
    total: int
    limit: int
    offset: int


class BrandResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str
    slug: str


class BrandListResponse(CatalogPage):
    items: list[BrandResponse]


class DeviceModelResponse(BaseModel):
    id: UUID
    brand_id: UUID
    brand_name: str
    name: str
    release_year: int | None


class DeviceModelListResponse(CatalogPage):
    items: list[DeviceModelResponse]


class RepairCategoryResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str
    slug: str
    description: str | None


class RepairCategoryListResponse(CatalogPage):
    items: list[RepairCategoryResponse]


class DistrictResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str


class DistrictListResponse(CatalogPage):
    items: list[DistrictResponse]


class AreaResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    district_id: UUID
    name: str


class AreaListResponse(CatalogPage):
    items: list[AreaResponse]
