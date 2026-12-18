from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query

from app.modules.auth.dependencies import get_current_user
from app.modules.businesses.dependencies import get_business_service
from app.modules.businesses.schemas import (
    BusinessResponse,
    BusinessUpdateRequest,
    RepairCategoryIdsRequest,
    ServiceAreaIdsRequest,
    ShopRequestListResponse,
    ShopRequestResponse,
)
from app.modules.businesses.service import BusinessService
from app.modules.users.models import User

router = APIRouter(prefix="/shop", tags=["shop"])

Limit = Annotated[int, Query(ge=1, le=50)]
Offset = Annotated[int, Query(ge=0)]


@router.get("/business", response_model=BusinessResponse)
def get_shop_business(
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> BusinessResponse:
    business = service.get_owned(user)
    return BusinessResponse.from_model(business)


@router.patch("/business", response_model=BusinessResponse)
def update_shop_business(
    data: BusinessUpdateRequest,
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> BusinessResponse:
    business = service.update(user, data)
    return BusinessResponse.from_model(business)


@router.put("/business/categories", response_model=BusinessResponse)
def replace_shop_categories(
    data: RepairCategoryIdsRequest,
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> BusinessResponse:
    business = service.replace_categories(user, data.repair_category_ids)
    return BusinessResponse.from_model(business)


@router.put("/business/service-areas", response_model=BusinessResponse)
def replace_shop_service_areas(
    data: ServiceAreaIdsRequest,
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> BusinessResponse:
    business = service.replace_service_areas(user, data.service_area_ids)
    return BusinessResponse.from_model(business)


@router.get("/repair-requests", response_model=ShopRequestListResponse)
def list_shop_repair_requests(
    limit: Limit = 20,
    offset: Offset = 0,
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> ShopRequestListResponse:
    items, total = service.list_inbox(user, limit=limit, offset=offset)
    return ShopRequestListResponse(
        items=[ShopRequestResponse.from_model(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/repair-requests/{request_id}", response_model=ShopRequestResponse)
def get_shop_repair_request(
    request_id: UUID,
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> ShopRequestResponse:
    request = service.get_inbox_request(user, request_id)
    return ShopRequestResponse.from_model(request)
