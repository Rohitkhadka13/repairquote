from datetime import datetime
from enum import StrEnum
from uuid import UUID, uuid4

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    String,
    UniqueConstraint,
    Uuid,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.clock import utc_now
from app.db.base import Base
from app.modules.catalog.models import Area, RepairCategory
from app.modules.users.models import User


class BusinessStatus(StrEnum):
    pending = "pending"
    active = "active"
    suspended = "suspended"
    closed = "closed"


class BusinessMemberRole(StrEnum):
    owner = "owner"
    staff = "staff"


class BusinessMemberStatus(StrEnum):
    active = "active"
    inactive = "inactive"


class Business(Base):
    __tablename__ = "businesses"
    __table_args__ = (
        CheckConstraint("btrim(name) <> ''", name="name_not_blank"),
        CheckConstraint(
            "description IS NULL OR "
            "(btrim(description) <> '' AND char_length(description) <= 1000)",
            name="description_valid",
        ),
        CheckConstraint("btrim(phone) <> ''", name="phone_not_blank"),
        CheckConstraint(
            "status IN ('pending', 'active', 'suspended', 'closed')",
            name="status_valid",
        ),
        CheckConstraint(
            "status <> 'active' OR (approved_at IS NOT NULL AND approved_by_user_id IS NOT NULL)",
            name="active_requires_approval",
        ),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    name: Mapped[str] = mapped_column(String(120))
    description: Mapped[str | None] = mapped_column(String(1000))
    phone: Mapped[str] = mapped_column(String(20))
    status: Mapped[str] = mapped_column(
        String(16),
        default=BusinessStatus.pending.value,
        server_default=BusinessStatus.pending.value,
        index=True,
    )
    created_by_user_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
    )
    approved_by_user_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
    )
    approved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        onupdate=utc_now,
        server_default=text("now()"),
    )

    members: Mapped[list["BusinessMember"]] = relationship(
        back_populates="business",
        cascade="all, delete-orphan",
    )
    locations: Mapped[list["BusinessLocation"]] = relationship(
        back_populates="business",
        cascade="all, delete-orphan",
    )
    service_areas: Mapped[list["BusinessServiceArea"]] = relationship(
        back_populates="business",
        cascade="all, delete-orphan",
    )
    repair_categories: Mapped[list["BusinessRepairCategory"]] = relationship(
        back_populates="business",
        cascade="all, delete-orphan",
    )


class BusinessMember(Base):
    __tablename__ = "business_members"
    __table_args__ = (
        UniqueConstraint("business_id", "user_id"),
        CheckConstraint("role IN ('owner', 'staff')", name="role_valid"),
        CheckConstraint("status IN ('active', 'inactive')", name="status_valid"),
        Index(
            "ux_business_members_active_owner_business",
            "business_id",
            unique=True,
            postgresql_where=text("role = 'owner' AND status = 'active'"),
        ),
        Index(
            "ux_business_members_active_owner_user",
            "user_id",
            unique=True,
            postgresql_where=text("role = 'owner' AND status = 'active'"),
        ),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    business_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("businesses.id", ondelete="CASCADE"),
    )
    user_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
    )
    role: Mapped[str] = mapped_column(
        String(16),
        default=BusinessMemberRole.owner.value,
        server_default=BusinessMemberRole.owner.value,
    )
    status: Mapped[str] = mapped_column(
        String(16),
        default=BusinessMemberStatus.active.value,
        server_default=BusinessMemberStatus.active.value,
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        onupdate=utc_now,
        server_default=text("now()"),
    )

    business: Mapped[Business] = relationship(back_populates="members")
    user: Mapped[User] = relationship()


class BusinessLocation(Base):
    __tablename__ = "business_locations"
    __table_args__ = (
        CheckConstraint(
            "address_line IS NULL OR "
            "(btrim(address_line) <> '' AND char_length(address_line) <= 200)",
            name="address_line_valid",
        ),
        CheckConstraint(
            "landmark IS NULL OR (btrim(landmark) <> '' AND char_length(landmark) <= 120)",
            name="landmark_valid",
        ),
        Index(
            "ux_business_locations_primary",
            "business_id",
            unique=True,
            postgresql_where=text("is_primary"),
        ),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    business_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("businesses.id", ondelete="CASCADE"),
    )
    area_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("areas.id", ondelete="RESTRICT"),
    )
    address_line: Mapped[str | None] = mapped_column(String(200))
    landmark: Mapped[str | None] = mapped_column(String(120))
    is_primary: Mapped[bool] = mapped_column(
        Boolean,
        default=True,
        server_default=text("true"),
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        onupdate=utc_now,
        server_default=text("now()"),
    )

    business: Mapped[Business] = relationship(back_populates="locations")
    area: Mapped[Area] = relationship()


class BusinessServiceArea(Base):
    __tablename__ = "business_service_areas"

    business_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("businesses.id", ondelete="CASCADE"),
        primary_key=True,
    )
    area_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("areas.id", ondelete="RESTRICT"),
        primary_key=True,
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )

    business: Mapped[Business] = relationship(back_populates="service_areas")
    area: Mapped[Area] = relationship()


class BusinessRepairCategory(Base):
    __tablename__ = "business_repair_categories"

    business_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("businesses.id", ondelete="CASCADE"),
        primary_key=True,
    )
    repair_category_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("repair_categories.id", ondelete="RESTRICT"),
        primary_key=True,
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )

    business: Mapped[Business] = relationship(back_populates="repair_categories")
    repair_category: Mapped[RepairCategory] = relationship()
