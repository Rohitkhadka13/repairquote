from datetime import datetime
from enum import StrEnum
from uuid import UUID, uuid4

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    Computed,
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
from app.modules.businesses.models import Business
from app.modules.repair_requests.models import RepairRequest
from app.modules.users.models import User

MAX_REVISION_CHAIN = 5
QUOTE_EXPIRY_MIN_DAYS = 1
QUOTE_EXPIRY_MAX_DAYS = 30


class QuoteStatus(StrEnum):
    submitted = "submitted"
    accepted = "accepted"
    declined = "declined"
    withdrawn = "withdrawn"
    expired = "expired"
    superseded = "superseded"
    closed = "closed"


class PartQuality(StrEnum):
    original_service_pack = "original_service_pack"
    refurbished = "refurbished"
    aftermarket = "aftermarket"
    compatible = "compatible"
    unspecified = "unspecified"


class Quote(Base):
    __tablename__ = "quotes"
    __table_args__ = (
        CheckConstraint(
            "status IN ('submitted', 'accepted', 'declined', 'withdrawn', "
            "'expired', 'superseded', 'closed')",
            name="status_valid",
        ),
        CheckConstraint(
            "part_quality IN ('original_service_pack', 'refurbished', 'aftermarket', "
            "'compatible', 'unspecified')",
            name="part_quality_valid",
        ),
        CheckConstraint("revision_no >= 1", name="revision_no_positive"),
        CheckConstraint("labour_cost_npr >= 0", name="labour_cost_non_negative"),
        CheckConstraint("parts_cost_npr >= 0", name="parts_cost_non_negative"),
        CheckConstraint("estimated_days_min >= 1", name="estimated_days_min_positive"),
        CheckConstraint(
            "estimated_days_max >= estimated_days_min",
            name="estimated_days_max_gte_min",
        ),
        CheckConstraint(
            "warranty_days IS NULL OR warranty_days >= 0",
            name="warranty_days_non_negative",
        ),
        CheckConstraint(
            "warranty_text IS NULL OR "
            "(btrim(warranty_text) <> '' AND char_length(warranty_text) <= 500)",
            name="warranty_text_valid",
        ),
        CheckConstraint(
            "notes IS NULL OR (btrim(notes) <> '' AND char_length(notes) <= 1000)",
            name="notes_valid",
        ),
        CheckConstraint(
            "conditions IS NULL OR (btrim(conditions) <> '' AND char_length(conditions) <= 1000)",
            name="conditions_valid",
        ),
        CheckConstraint(
            "supersedes_quote_id IS NULL OR supersedes_quote_id <> id",
            name="supersedes_not_self",
        ),
        CheckConstraint(
            "share_phone = false OR contact_share_consent_at IS NOT NULL",
            name="share_phone_requires_consent",
        ),
        UniqueConstraint(
            "repair_request_id",
            "business_id",
            "revision_no",
            name="uq_quotes_request_business_revision",
        ),
        Index(
            "ux_quotes_open_per_shop",
            "repair_request_id",
            "business_id",
            unique=True,
            postgresql_where=text("status = 'submitted'"),
        ),
        Index(
            "ux_quotes_accepted_per_request",
            "repair_request_id",
            unique=True,
            postgresql_where=text("status = 'accepted'"),
        ),
        Index(
            "ux_quotes_single_successor",
            "supersedes_quote_id",
            unique=True,
            postgresql_where=text("supersedes_quote_id IS NOT NULL AND status = 'submitted'"),
        ),
        Index("ix_quotes_business_created", "business_id", "created_at"),
        Index("ix_quotes_request_status", "repair_request_id", "status"),
        Index("ix_quotes_status_expires", "status", "expires_at"),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    repair_request_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("repair_requests.id", ondelete="RESTRICT"),
    )
    business_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("businesses.id", ondelete="RESTRICT"),
    )
    created_by_user_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
    )
    revision_no: Mapped[int] = mapped_column(Integer, default=1, server_default="1")
    supersedes_quote_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("quotes.id", ondelete="RESTRICT"),
    )
    status: Mapped[str] = mapped_column(
        String(16),
        default=QuoteStatus.submitted.value,
        server_default=QuoteStatus.submitted.value,
    )
    labour_cost_npr: Mapped[int] = mapped_column(Integer)
    parts_cost_npr: Mapped[int] = mapped_column(Integer)
    total_cost_npr: Mapped[int] = mapped_column(
        Integer,
        Computed("labour_cost_npr + parts_cost_npr", persisted=True),
    )
    part_quality: Mapped[str] = mapped_column(String(32))
    estimated_days_min: Mapped[int] = mapped_column(SmallInteger)
    estimated_days_max: Mapped[int] = mapped_column(SmallInteger)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    warranty_days: Mapped[int | None] = mapped_column(SmallInteger)
    warranty_text: Mapped[str | None] = mapped_column(String(500))
    notes: Mapped[str | None] = mapped_column(String(1000))
    conditions: Mapped[str | None] = mapped_column(String(1000))
    viewed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    accepted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    declined_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    withdrawn_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    share_phone: Mapped[bool] = mapped_column(
        Boolean,
        default=False,
        server_default=text("false"),
    )
    contact_share_consent_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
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

    repair_request: Mapped[RepairRequest] = relationship()
    business: Mapped[Business] = relationship()
    created_by: Mapped[User] = relationship(foreign_keys=[created_by_user_id])
    supersedes_quote: Mapped["Quote | None"] = relationship(
        remote_side="Quote.id",
        foreign_keys=[supersedes_quote_id],
    )
    status_history: Mapped[list["QuoteStatusHistory"]] = relationship(
        back_populates="quote",
        cascade="all, delete-orphan",
        order_by="QuoteStatusHistory.created_at",
    )


class QuoteStatusHistory(Base):
    __tablename__ = "quote_status_history"
    __table_args__ = (
        CheckConstraint(
            "from_status IS NULL OR from_status IN "
            "('submitted', 'accepted', 'declined', 'withdrawn', 'expired', "
            "'superseded', 'closed')",
            name="from_status_valid",
        ),
        CheckConstraint(
            "to_status IN "
            "('submitted', 'accepted', 'declined', 'withdrawn', 'expired', "
            "'superseded', 'closed')",
            name="to_status_valid",
        ),
        CheckConstraint(
            "reason IS NULL OR (btrim(reason) <> '' AND char_length(reason) <= 500)",
            name="reason_valid",
        ),
        Index("ix_quote_status_history_quote_created", "quote_id", "created_at"),
    )

    id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid4,
        server_default=text("gen_random_uuid()"),
    )
    quote_id: Mapped[UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("quotes.id", ondelete="CASCADE"),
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

    quote: Mapped[Quote] = relationship(back_populates="status_history")
    actor: Mapped[User | None] = relationship()
