"""Import surface for SQLAlchemy metadata used by Alembic."""

from app.db.base import Base
from app.modules.catalog.models import (
    Area,
    DeviceBrand,
    DeviceModel,
    District,
    RepairCategory,
)
from app.modules.repair_requests.models import (
    RepairRequest,
    RepairRequestImage,
    RepairRequestStatus,
)
from app.modules.users.models import RefreshToken, User

__all__ = [
    "Area",
    "Base",
    "DeviceBrand",
    "DeviceModel",
    "District",
    "RefreshToken",
    "RepairCategory",
    "RepairRequest",
    "RepairRequestImage",
    "RepairRequestStatus",
    "User",
]
