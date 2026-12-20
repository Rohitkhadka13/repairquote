from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query

from app.modules.auth.dependencies import get_current_user
from app.modules.quotes.dependencies import get_quote_service
from app.modules.quotes.schemas import (
    CustomerQuoteResponse,
    QuoteAcceptRequest,
    QuoteDeclineRequest,
    QuoteHistoryListResponse,
    QuoteStatusHistoryResponse,
    ShopQuoteResponse,
)
from app.modules.quotes.service import QuoteService
from app.modules.users.models import User

router = APIRouter(prefix="/quotes", tags=["quotes"])

Limit = Annotated[int, Query(ge=1, le=50)]
Offset = Annotated[int, Query(ge=0)]


@router.get("/{quote_id}", response_model=CustomerQuoteResponse | ShopQuoteResponse)
def get_quote(
    quote_id: UUID,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> CustomerQuoteResponse | ShopQuoteResponse:
    role, quote = service.get_quote(user, quote_id)
    if role == "customer":
        return CustomerQuoteResponse.from_model(quote)
    return ShopQuoteResponse.from_model(quote)


@router.post("/{quote_id}/accept", response_model=CustomerQuoteResponse)
def accept_quote(
    quote_id: UUID,
    data: QuoteAcceptRequest,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> CustomerQuoteResponse:
    quote = service.accept(user, quote_id, data)
    return CustomerQuoteResponse.from_model(quote)


@router.post("/{quote_id}/decline", response_model=CustomerQuoteResponse)
def decline_quote(
    quote_id: UUID,
    data: QuoteDeclineRequest,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> CustomerQuoteResponse:
    quote = service.decline(user, quote_id, data)
    return CustomerQuoteResponse.from_model(quote)


@router.get("/{quote_id}/history", response_model=QuoteHistoryListResponse)
def get_quote_history(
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
