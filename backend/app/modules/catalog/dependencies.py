from fastapi import Depends
from sqlalchemy.orm import Session

from app.db.session import get_session
from app.modules.catalog.service import CatalogService


def get_catalog_service(session: Session = Depends(get_session)) -> CatalogService:
    return CatalogService(session)
