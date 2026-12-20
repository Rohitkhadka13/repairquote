from fastapi import Depends
from sqlalchemy.orm import Session

from app.db.session import get_session
from app.modules.quotes.service import QuoteService


def get_quote_service(
    session: Session = Depends(get_session),
) -> QuoteService:
    return QuoteService(session=session)
