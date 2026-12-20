from datetime import datetime, timedelta
from enum import StrEnum
from uuid import UUID, uuid4

from sqlalchemy import (
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    SmallInteger,
    String,
    UniqueConstraint,
    Uuid,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.clock import utc_now
from app.db.base import Base
from app.modules.catalog.models import Area, DeviceModel, RepairCategory
from app.modules.users.models import User

REQUEST_EXPIRY = timedelta(days=14)
MAX_IMAGES_PER_REQUEST = 3


class RepairRequestStatus(StrEnum):
    draft = "draft"
    submitted = "submitted"
    accepted = "accepted"
    cancelled = "cancelled"
    expired = "expired"


class RepairRequest(Base):
    __tablename__ = "repair_requests"
    __table_args__ = (
        CheckConstraint(
            "num_nonnulls(device_model_id, custom_device_label) = 1",
            name="device_exactly_one",
        ),
        CheckConstraint(
            "custom_device_label IS NULL OR "
            "(btrim(custom_device_label) <> '' AND char_length(custom_device_label) <= 120)",
            name="custom_device_label_valid",
        ),
        CheckConstraint(
            "description IS NULL OR "
            "(btrim(description) <> '' AND char_length(description) <= 2000)",
            name="description_valid",
        ),
        CheckConstraint(
            "status IN ('draft', 'submitted', 'accepted', 'cancelled', 'expired')",
            name="status_valid",
        ),
        CheckConstraint(
            "status NOT IN ('submitted', 'accepted', 'expired') OR "
            "(repair_category_id IS NOT NULL AND description IS NOT NULL AND area_id IS NOT NULL)",
            name="active_requires_complete",
        ),
        CheckConstraint(
            "status <> 'submitted' OR submitted_at IS NOT NULL",
            name="submitted_at_required",
        ),
        UniqueConstraint("consumer_user_id", "client_request_id"),
        Index("ix_repair_requests_consumer_created", "consumer_user_id", "created_at"),
        Index("ix_repair_requests_status_submitted", "status", "submitted_at"),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    consumer_user_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
    )
    client_request_id: Mapped[UUID] = mapped_column(Uuid(as_uuid=True))
    device_model_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("device_models.id", ondelete="RESTRICT"),
    )
    custom_device_label: Mapped[str | None] = mapped_column(String(120))
    repair_category_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("repair_categories.id", ondelete="RESTRICT"),
    )
    description: Mapped[str | None] = mapped_column(String(2000))
    area_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("areas.id", ondelete="RESTRICT"),
    )
    status: Mapped[str] = mapped_column(
        String(16),
        default=RepairRequestStatus.draft.value,
        server_default=RepairRequestStatus.draft.value,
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
    submitted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    cancelled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    expired_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    consumer: Mapped[User] = relationship()
    device_model: Mapped[DeviceModel | None] = relationship()
    repair_category: Mapped[RepairCategory | None] = relationship()
    area: Mapped[Area | None] = relationship()
    images: Mapped[list["RepairRequestImage"]] = relationship(
        back_populates="request",
        cascade="all, delete-orphan",
        order_by="RepairRequestImage.position",
    )
    status_history: Mapped[list["RepairRequestStatusHistory"]] = relationship(
        back_populates="request",
        cascade="all, delete-orphan",
        order_by="RepairRequestStatusHistory.created_at",
    )


class RepairRequestStatusHistory(Base):
    __tablename__ = "repair_request_status_history"
    __table_args__ = (
        CheckConstraint(
            "from_status IS NULL OR from_status IN "
            "('draft', 'submitted', 'accepted', 'cancelled', 'expired')",
            name="from_status_valid",
        ),
        CheckConstraint(
            "to_status IN ('draft', 'submitted', 'accepted', 'cancelled', 'expired')",
            name="to_status_valid",
        ),
        CheckConstraint(
            "reason IS NULL OR (btrim(reason) <> '' AND char_length(reason) <= 500)",
            name="reason_valid",
        ),
        Index("ix_request_status_history_request_created", "request_id", "created_at"),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    request_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("repair_requests.id", ondelete="CASCADE"),
    )
    from_status: Mapped[str | None] = mapped_column(String(16))
    to_status: Mapped[str] = mapped_column(String(16))
    actor_user_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="SET NULL"),
    )
    reason: Mapped[str | None] = mapped_column(String(500))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )

    request: Mapped[RepairRequest] = relationship(back_populates="status_history")
    actor: Mapped[User | None] = relationship()


class RepairRequestImage(Base):
    __tablename__ = "repair_request_images"
    __table_args__ = (
        CheckConstraint("position BETWEEN 1 AND 3", name="position_valid"),
        CheckConstraint("byte_size > 0", name="byte_size_positive"),
        CheckConstraint("width > 0", name="width_positive"),
        CheckConstraint("height > 0", name="height_positive"),
        CheckConstraint("char_length(sha256) = 64", name="sha256_valid"),
        CheckConstraint("content_type = 'image/jpeg'", name="content_type_valid"),
        UniqueConstraint("request_id", "position"),
        Index("ix_repair_request_images_request", "request_id"),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    request_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("repair_requests.id", ondelete="CASCADE"),
    )
    storage_key: Mapped[str] = mapped_column(String(255), unique=True)
    content_type: Mapped[str] = mapped_column(
        String(32),
        default="image/jpeg",
        server_default="image/jpeg",
    )
    byte_size: Mapped[int] = mapped_column(Integer)
    width: Mapped[int] = mapped_column(SmallInteger)
    height: Mapped[int] = mapped_column(SmallInteger)
    sha256: Mapped[str] = mapped_column(String(64))
    position: Mapped[int] = mapped_column(SmallInteger)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        server_default=text("now()"),
    )

    request: Mapped[RepairRequest] = relationship(back_populates="images")
