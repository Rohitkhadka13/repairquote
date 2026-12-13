from uuid import UUID

from sqlalchemy import ColumnElement, func, select
from sqlalchemy.orm import Session, contains_eager

from app.modules.catalog.models import (
    Area,
    DeviceBrand,
    DeviceModel,
    District,
    RepairCategory,
)


def _escape_like(value: str) -> str:
    return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")


class CatalogService:
    """Read-only queries for the public catalogue."""

    def __init__(self, session: Session) -> None:
        self._session = session

    def list_brands(self, *, limit: int, offset: int) -> tuple[list[DeviceBrand], int]:
        filters = [DeviceBrand.is_active.is_(True)]
        total = int(
            self._session.scalar(select(func.count()).select_from(DeviceBrand).where(*filters)) or 0
        )
        items = self._session.scalars(
            select(DeviceBrand)
            .where(*filters)
            .order_by(DeviceBrand.sort_order, DeviceBrand.name)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def search_models(
        self,
        *,
        brand_id: UUID | None,
        query: str | None,
        limit: int,
        offset: int,
    ) -> tuple[list[DeviceModel], int]:
        filters: list[ColumnElement[bool]] = [
            DeviceModel.is_active.is_(True),
            DeviceBrand.is_active.is_(True),
        ]
        if brand_id is not None:
            filters.append(DeviceModel.brand_id == brand_id)

        normalized_query = query.strip() if query is not None else ""
        if normalized_query:
            filters.append(
                DeviceModel.name.ilike(
                    f"%{_escape_like(normalized_query)}%",
                    escape="\\",
                )
            )

        total = int(
            self._session.scalar(
                select(func.count())
                .select_from(DeviceModel)
                .join(DeviceBrand, DeviceModel.brand_id == DeviceBrand.id)
                .where(*filters)
            )
            or 0
        )
        items = self._session.scalars(
            select(DeviceModel)
            .join(DeviceBrand, DeviceModel.brand_id == DeviceBrand.id)
            .options(contains_eager(DeviceModel.brand))
            .where(*filters)
            .order_by(
                DeviceBrand.sort_order,
                DeviceBrand.name,
                DeviceModel.sort_order,
                DeviceModel.name,
            )
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def list_repair_categories(
        self,
        *,
        limit: int,
        offset: int,
    ) -> tuple[list[RepairCategory], int]:
        filters = [RepairCategory.is_active.is_(True)]
        total = int(
            self._session.scalar(select(func.count()).select_from(RepairCategory).where(*filters))
            or 0
        )
        items = self._session.scalars(
            select(RepairCategory)
            .where(*filters)
            .order_by(RepairCategory.sort_order, RepairCategory.name)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def list_districts(self, *, limit: int, offset: int) -> tuple[list[District], int]:
        filters = [District.is_active.is_(True)]
        total = int(
            self._session.scalar(select(func.count()).select_from(District).where(*filters)) or 0
        )
        items = self._session.scalars(
            select(District)
            .where(*filters)
            .order_by(District.sort_order, District.name)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total

    def list_areas(
        self,
        *,
        district_id: UUID,
        limit: int,
        offset: int,
    ) -> tuple[list[Area], int]:
        filters = [
            Area.district_id == district_id,
            Area.is_active.is_(True),
            District.is_active.is_(True),
        ]
        total = int(
            self._session.scalar(
                select(func.count())
                .select_from(Area)
                .join(District, Area.district_id == District.id)
                .where(*filters)
            )
            or 0
        )
        items = self._session.scalars(
            select(Area)
            .join(District, Area.district_id == District.id)
            .where(*filters)
            .order_by(Area.sort_order, Area.name)
            .limit(limit)
            .offset(offset)
        ).all()
        return list(items), total
