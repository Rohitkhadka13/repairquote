import logging
from datetime import datetime
from typing import Any, cast
from uuid import UUID

from sqlalchemy import func, select, update
from sqlalchemy.engine import CursorResult
from sqlalchemy.orm import Session

from app.core.clock import utc_now
from app.core.errors import AppError
from app.modules.businesses.models import BusinessMember, BusinessMemberStatus
from app.modules.notifications.models import Notification, NotificationType
from app.modules.users.models import User

logger = logging.getLogger(__name__)


def _not_found() -> AppError:
    return AppError(
        status_code=404,
        error_type="not-found",
        title="Not found",
        detail="The requested notification was not found.",
    )


def add_notification(
    session: Session,
    *,
    user_id: UUID,
    notification_type: NotificationType,
    title: str,
    body: str,
    data: dict[str, Any] | None = None,
) -> Notification:
    """Stages one notification in the caller's transaction."""

    notification = Notification(
        user_id=user_id,
        type=notification_type.value,
        title=title,
        body=body,
        data=data or {},
    )
    session.add(notification)
    return notification


def notify_business_members(
    session: Session,
    *,
    business_id: UUID,
    notification_type: NotificationType,
    title: str,
    body: str,
    data: dict[str, Any] | None = None,
) -> None:
    """Notifies every active member of a business inside the current transaction."""

    user_ids = session.scalars(
        select(BusinessMember.user_id).where(
            BusinessMember.business_id == business_id,
            BusinessMember.status == BusinessMemberStatus.active.value,
        )
    ).all()
    for user_id in set(user_ids):
        add_notification(
            session,
            user_id=user_id,
            notification_type=notification_type,
            title=title,
            body=body,
            data=data,
        )


class NotificationService:
    """Owner-scoped in-app notification operations."""

    def __init__(self, session: Session) -> None:
        self._session = session

    def list_owned(
        self,
        user: User,
        *,
        limit: int,
        offset: int,
    ) -> tuple[list[Notification], int]:
        filters = [Notification.user_id == user.id]
        total = int(
            self._session.scalar(select(func.count()).select_from(Notification).where(*filters))
            or 0
        )
        items = self._session.scalars(
            select(Notification)
            .where(*filters)
            .order_by(Notification.created_at.desc(), Notification.id)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def mark_read(self, user: User, notification_id: UUID) -> Notification:
        notification = self._session.scalar(
            select(Notification).where(
                Notification.id == notification_id,
                Notification.user_id == user.id,
            )
        )
        if notification is None:
            raise _not_found()
        if notification.read_at is None:
            notification.read_at = utc_now()
            self._session.commit()
        return notification

    def mark_all_read(self, user: User) -> int:
        result = cast(
            CursorResult[Any],
            self._session.execute(
                update(Notification)
                .where(
                    Notification.user_id == user.id,
                    Notification.read_at.is_(None),
                )
                .values(read_at=utc_now())
                .execution_options(synchronize_session=False)
            ),
        )
        self._session.commit()
        return int(result.rowcount or 0)

    def unread_count(self, user: User) -> int:
        return int(
            self._session.scalar(
                select(func.count())
                .select_from(Notification)
                .where(
                    Notification.user_id == user.id,
                    Notification.read_at.is_(None),
                )
            )
            or 0
        )


def notification_timestamp(notification: Notification) -> datetime:
    return notification.created_at
