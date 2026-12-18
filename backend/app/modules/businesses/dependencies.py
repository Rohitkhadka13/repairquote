from fastapi import Depends
from sqlalchemy.orm import Session

from app.db.session import get_session
from app.modules.businesses.service import BusinessService


def get_business_service(
    session: Session = Depends(get_session),
) -> BusinessService:
    return BusinessService(session=session)
