from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query

from app.core.rate_limit import rate_limit
from app.modules.catalog.dependencies import get_catalog_service
from app.modules.catalog.models import DeviceModel
from app.modules.catalog.schemas import (
    AreaListResponse,
    AreaResponse,
    BrandListResponse,
    BrandResponse,
    DeviceModelListResponse,
    DeviceModelResponse,
    DistrictListResponse,
    DistrictResponse,
    RepairCategoryListResponse,
    RepairCategoryResponse,
)
from app.modules.catalog.service import CatalogService

router = APIRouter(
    prefix="/catalog",
    tags=["catalog"],
    dependencies=[Depends(rate_limit("catalog", limit=240, window_seconds=60))],
)

Limit = Annotated[int, Query(ge=1, le=50)]
Offset = Annotated[int, Query(ge=0)]
ModelSearch = Annotated[str | None, Query(max_length=80)]


def _model_response(model: DeviceModel) -> DeviceModelResponse:
    return DeviceModelResponse(
        id=model.id,
        brand_id=model.brand_id,
        brand_name=model.brand.name,
        name=model.name,
        release_year=model.release_year,
    )


@router.get("/brands", response_model=BrandListResponse)
def list_brands(
    limit: Limit = 20,
    offset: Offset = 0,
    service: CatalogService = Depends(get_catalog_service),
) -> BrandListResponse:
    items, total = service.list_brands(limit=limit, offset=offset)
    return BrandListResponse(
        items=[BrandResponse.model_validate(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/models", response_model=DeviceModelListResponse)
def search_models(
    brand_id: UUID | None = None,
    q: ModelSearch = None,
    limit: Limit = 20,
    offset: Offset = 0,
    service: CatalogService = Depends(get_catalog_service),
) -> DeviceModelListResponse:
    items, total = service.search_models(
        brand_id=brand_id,
        query=q,
        limit=limit,
        offset=offset,
    )
    return DeviceModelListResponse(
        items=[_model_response(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/repair-categories", response_model=RepairCategoryListResponse)
def list_repair_categories(
    limit: Limit = 20,
    offset: Offset = 0,
    service: CatalogService = Depends(get_catalog_service),
) -> RepairCategoryListResponse:
    items, total = service.list_repair_categories(limit=limit, offset=offset)
    return RepairCategoryListResponse(
        items=[RepairCategoryResponse.model_validate(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/districts", response_model=DistrictListResponse)
def list_districts(
    limit: Limit = 20,
    offset: Offset = 0,
    service: CatalogService = Depends(get_catalog_service),
) -> DistrictListResponse:
    items, total = service.list_districts(limit=limit, offset=offset)
    return DistrictListResponse(
        items=[DistrictResponse.model_validate(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/areas", response_model=AreaListResponse)
def list_areas(
    district_id: UUID,
    limit: Limit = 20,
    offset: Offset = 0,
    service: CatalogService = Depends(get_catalog_service),
) -> AreaListResponse:
    items, total = service.list_areas(
        district_id=district_id,
        limit=limit,
        offset=offset,
    )
    return AreaListResponse(
        items=[AreaResponse.model_validate(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )
