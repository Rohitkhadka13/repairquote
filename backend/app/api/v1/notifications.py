from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query

from app.modules.auth.dependencies import get_current_user
from app.modules.notifications.dependencies import get_notification_service
from app.modules.notifications.schemas import (
    MarkAllReadResponse,
    NotificationListResponse,
    NotificationResponse,
)
from app.modules.notifications.service import NotificationService
from app.modules.users.models import User

router = APIRouter(prefix="/notifications", tags=["notifications"])

Limit = Annotated[int, Query(ge=1, le=50)]
Offset = Annotated[int, Query(ge=0)]


@router.get("", response_model=NotificationListResponse)
def list_notifications(
    limit: Limit = 20,
    offset: Offset = 0,
    user: User = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
) -> NotificationListResponse:
    items, total = service.list_owned(user, limit=limit, offset=offset)
    return NotificationListResponse(
        items=[NotificationResponse.from_model(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
        unread_count=service.unread_count(user),
    )


@router.post("/read-all", response_model=MarkAllReadResponse)
def mark_all_notifications_read(
    user: User = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
) -> MarkAllReadResponse:
    return MarkAllReadResponse(marked_read=service.mark_all_read(user))


@router.post("/{notification_id}/read", response_model=NotificationResponse)
def mark_notification_read(
    notification_id: UUID,
    user: User = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
) -> NotificationResponse:
    notification = service.mark_read(user, notification_id)
    return NotificationResponse.from_model(notification)
