from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query, Response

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
from app.modules.quotes.dependencies import get_quote_service
from app.modules.quotes.schemas import (
    QuoteCreateRequest,
    QuoteHistoryListResponse,
    QuoteRevisionRequest,
    QuoteStatusHistoryResponse,
    ShopQuoteListResponse,
    ShopQuoteResponse,
)
from app.modules.quotes.service import QuoteService
from app.modules.repair_requests.dependencies import user_rate_limit
from app.modules.users.models import User

router = APIRouter(prefix="/shop", tags=["shop"])

Limit = Annotated[int, Query(ge=1, le=50)]
Offset = Annotated[int, Query(ge=0)]

_quote_limit = user_rate_limit("quote-mutation", limit=10, window_seconds=86_400)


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


@router.post(
    "/repair-requests/{request_id}/quotes",
    response_model=ShopQuoteResponse,
    status_code=201,
)
def submit_shop_quote(
    request_id: UUID,
    data: QuoteCreateRequest,
    response: Response,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
    _: None = Depends(_quote_limit),
) -> ShopQuoteResponse:
    quote = service.submit(user, request_id, data)
    response.headers["Location"] = f"/api/v1/shop/quotes/{quote.id}"
    return ShopQuoteResponse.from_model(quote)


@router.get("/quotes", response_model=ShopQuoteListResponse)
def list_shop_quotes(
    limit: Limit = 20,
    offset: Offset = 0,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> ShopQuoteListResponse:
    items, total = service.list_shop_quotes(user, limit=limit, offset=offset)
    return ShopQuoteListResponse(
        items=[ShopQuoteResponse.from_model(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/quotes/{quote_id}", response_model=ShopQuoteResponse)
def get_shop_quote(
    quote_id: UUID,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> ShopQuoteResponse:
    quote = service.get_shop_quote(user, quote_id)
    return ShopQuoteResponse.from_model(quote)


@router.post("/quotes/{quote_id}/withdraw", response_model=ShopQuoteResponse)
def withdraw_shop_quote(
    quote_id: UUID,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> ShopQuoteResponse:
    quote = service.withdraw(user, quote_id)
    return ShopQuoteResponse.from_model(quote)


@router.post(
    "/quotes/{quote_id}/revisions",
    response_model=ShopQuoteResponse,
    status_code=201,
)
def revise_shop_quote(
    quote_id: UUID,
    data: QuoteRevisionRequest,
    response: Response,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
    _: None = Depends(_quote_limit),
) -> ShopQuoteResponse:
    quote = service.revise(user, quote_id, data)
    response.headers["Location"] = f"/api/v1/shop/quotes/{quote.id}"
    return ShopQuoteResponse.from_model(quote)


@router.get("/quotes/{quote_id}/history", response_model=QuoteHistoryListResponse)
def get_shop_quote_history(
    quote_id: UUID,
    limit: Limit = 20,
    offset: Offset = 0,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> QuoteHistoryListResponse:
    items, total, consumer_user_id = service.history(
        user,
        quote_id,
        limit=limit,
        offset=offset,
    )
    return QuoteHistoryListResponse(
        items=[
            QuoteStatusHistoryResponse.from_model(
                item,
                consumer_user_id=consumer_user_id,
            )
            for item in items
        ],
        total=total,
        limit=limit,
        offset=offset,
    )
