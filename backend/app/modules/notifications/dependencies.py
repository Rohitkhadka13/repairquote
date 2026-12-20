from fastapi import Depends
from sqlalchemy.orm import Session

from app.db.session import get_session
from app.modules.notifications.service import NotificationService


def get_notification_service(
    session: Session = Depends(get_session),
) -> NotificationService:
    return NotificationService(session=session)
