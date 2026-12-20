"""quotes, status history, and in-app notifications

Revision ID: 0006_quotes
Revises: 0005_businesses
Create Date: 2026-12-18 15:10:00.000000

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "0006_quotes"
down_revision: str | None = "0005_businesses"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "quotes",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("repair_request_id", sa.Uuid(), nullable=False),
        sa.Column("business_id", sa.Uuid(), nullable=False),
        sa.Column("created_by_user_id", sa.Uuid(), nullable=False),
        sa.Column("revision_no", sa.Integer(), server_default="1", nullable=False),
        sa.Column("supersedes_quote_id", sa.Uuid(), nullable=True),
        sa.Column("status", sa.String(length=16), server_default="submitted", nullable=False),
        sa.Column("labour_cost_npr", sa.Integer(), nullable=False),
        sa.Column("parts_cost_npr", sa.Integer(), nullable=False),
        sa.Column(
            "total_cost_npr",
            sa.Integer(),
            sa.Computed("labour_cost_npr + parts_cost_npr", persisted=True),
            nullable=False,
        ),
        sa.Column("part_quality", sa.String(length=32), nullable=False),
        sa.Column("estimated_days_min", sa.SmallInteger(), nullable=False),
        sa.Column("estimated_days_max", sa.SmallInteger(), nullable=False),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("warranty_days", sa.SmallInteger(), nullable=True),
        sa.Column("warranty_text", sa.String(length=500), nullable=True),
        sa.Column("notes", sa.String(length=1000), nullable=True),
        sa.Column("conditions", sa.String(length=1000), nullable=True),
        sa.Column("viewed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("accepted_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("declined_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("withdrawn_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("share_phone", sa.Boolean(), server_default=sa.text("false"), nullable=False),
        sa.Column("contact_share_consent_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint(
            "status IN ('submitted', 'accepted', 'declined', 'withdrawn', "
            "'expired', 'superseded', 'closed')",
            name=op.f("ck_quotes_status_valid"),
        ),
        sa.CheckConstraint(
            "part_quality IN ('original_service_pack', 'refurbished', 'aftermarket', "
            "'compatible', 'unspecified')",
            name=op.f("ck_quotes_part_quality_valid"),
        ),
        sa.CheckConstraint("revision_no >= 1", name=op.f("ck_quotes_revision_no_positive")),
        sa.CheckConstraint("labour_cost_npr >= 0", name=op.f("ck_quotes_labour_cost_non_negative")),
        sa.CheckConstraint("parts_cost_npr >= 0", name=op.f("ck_quotes_parts_cost_non_negative")),
        sa.CheckConstraint(
            "estimated_days_min >= 1",
            name=op.f("ck_quotes_estimated_days_min_positive"),
        ),
        sa.CheckConstraint(
            "estimated_days_max >= estimated_days_min",
            name=op.f("ck_quotes_estimated_days_max_gte_min"),
        ),
        sa.CheckConstraint(
            "warranty_days IS NULL OR warranty_days >= 0",
            name=op.f("ck_quotes_warranty_days_non_negative"),
        ),
        sa.CheckConstraint(
            "warranty_text IS NULL OR "
            "(btrim(warranty_text) <> '' AND char_length(warranty_text) <= 500)",
            name=op.f("ck_quotes_warranty_text_valid"),
        ),
        sa.CheckConstraint(
            "notes IS NULL OR (btrim(notes) <> '' AND char_length(notes) <= 1000)",
            name=op.f("ck_quotes_notes_valid"),
        ),
        sa.CheckConstraint(
            "conditions IS NULL OR (btrim(conditions) <> '' AND char_length(conditions) <= 1000)",
            name=op.f("ck_quotes_conditions_valid"),
        ),
        sa.CheckConstraint(
            "supersedes_quote_id IS NULL OR supersedes_quote_id <> id",
            name=op.f("ck_quotes_supersedes_not_self"),
        ),
        sa.CheckConstraint(
            "share_phone = false OR contact_share_consent_at IS NOT NULL",
            name=op.f("ck_quotes_share_phone_requires_consent"),
        ),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name=op.f("fk_quotes_business_id_businesses"),
            ondelete="RESTRICT",
        ),
        sa.ForeignKeyConstraint(
            ["created_by_user_id"],
            ["users.id"],
            name=op.f("fk_quotes_created_by_user_id_users"),
            ondelete="RESTRICT",
        ),
        sa.ForeignKeyConstraint(
            ["repair_request_id"],
            ["repair_requests.id"],
            name=op.f("fk_quotes_repair_request_id_repair_requests"),
            ondelete="RESTRICT",
        ),
        sa.ForeignKeyConstraint(
            ["supersedes_quote_id"],
            ["quotes.id"],
            name=op.f("fk_quotes_supersedes_quote_id_quotes"),
            ondelete="RESTRICT",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_quotes")),
        sa.UniqueConstraint(
            "repair_request_id",
            "business_id",
            "revision_no",
            name=op.f("uq_quotes_request_business_revision"),
        ),
    )
    op.create_index("ix_quotes_business_created", "quotes", ["business_id", "created_at"])
    op.create_index("ix_quotes_request_status", "quotes", ["repair_request_id", "status"])
    op.create_index("ix_quotes_status_expires", "quotes", ["status", "expires_at"])
    op.create_index(
        "ux_quotes_open_per_shop",
        "quotes",
        ["repair_request_id", "business_id"],
        unique=True,
        postgresql_where=sa.text("status = 'submitted'"),
    )
    op.create_index(
        "ux_quotes_accepted_per_request",
        "quotes",
        ["repair_request_id"],
        unique=True,
        postgresql_where=sa.text("status = 'accepted'"),
    )
    op.create_index(
        "ux_quotes_single_successor",
        "quotes",
        ["supersedes_quote_id"],
        unique=True,
        postgresql_where=sa.text("supersedes_quote_id IS NOT NULL AND status = 'submitted'"),
    )

    op.create_table(
        "quote_status_history",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("quote_id", sa.Uuid(), nullable=False),
        sa.Column("from_status", sa.String(length=16), nullable=True),
        sa.Column("to_status", sa.String(length=16), nullable=False),
        sa.Column("actor_user_id", sa.Uuid(), nullable=True),
        sa.Column("reason", sa.String(length=500), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint(
            "from_status IS NULL OR from_status IN "
            "('submitted', 'accepted', 'declined', 'withdrawn', 'expired', "
            "'superseded', 'closed')",
            name=op.f("ck_quote_status_history_from_status_valid"),
        ),
        sa.CheckConstraint(
            "to_status IN "
            "('submitted', 'accepted', 'declined', 'withdrawn', 'expired', "
            "'superseded', 'closed')",
            name=op.f("ck_quote_status_history_to_status_valid"),
        ),
        sa.CheckConstraint(
            "reason IS NULL OR (btrim(reason) <> '' AND char_length(reason) <= 500)",
            name=op.f("ck_quote_status_history_reason_valid"),
        ),
        sa.ForeignKeyConstraint(
            ["actor_user_id"],
            ["users.id"],
            name=op.f("fk_quote_status_history_actor_user_id_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["quote_id"],
            ["quotes.id"],
            name=op.f("fk_quote_status_history_quote_id_quotes"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_quote_status_history")),
    )
    op.create_index(
        "ix_quote_status_history_quote_created",
        "quote_status_history",
        ["quote_id", "created_at"],
    )

    op.create_table(
        "repair_request_status_history",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("request_id", sa.Uuid(), nullable=False),
        sa.Column("from_status", sa.String(length=16), nullable=True),
        sa.Column("to_status", sa.String(length=16), nullable=False),
        sa.Column("actor_user_id", sa.Uuid(), nullable=True),
        sa.Column("reason", sa.String(length=500), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint(
            "from_status IS NULL OR from_status IN "
            "('draft', 'submitted', 'accepted', 'cancelled', 'expired')",
            name=op.f("ck_repair_request_status_history_from_status_valid"),
        ),
        sa.CheckConstraint(
            "to_status IN ('draft', 'submitted', 'accepted', 'cancelled', 'expired')",
            name=op.f("ck_repair_request_status_history_to_status_valid"),
        ),
        sa.CheckConstraint(
            "reason IS NULL OR (btrim(reason) <> '' AND char_length(reason) <= 500)",
            name=op.f("ck_repair_request_status_history_reason_valid"),
        ),
        sa.ForeignKeyConstraint(
            ["actor_user_id"],
            ["users.id"],
            name=op.f("fk_repair_request_status_history_actor_user_id_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["request_id"],
            ["repair_requests.id"],
            name=op.f("fk_repair_request_status_history_request_id_repair_requests"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_repair_request_status_history")),
    )
    op.create_index(
        "ix_request_status_history_request_created",
        "repair_request_status_history",
        ["request_id", "created_at"],
    )

    op.create_table(
        "notifications",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column("type", sa.String(length=32), nullable=False),
        sa.Column("title", sa.String(length=120), nullable=False),
        sa.Column("body", sa.String(length=500), nullable=False),
        sa.Column(
            "data",
            postgresql.JSONB(astext_type=sa.Text()),
            server_default=sa.text("'{}'::jsonb"),
            nullable=False,
        ),
        sa.Column("read_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint(
            "type IN ('quote_submitted', 'quote_accepted', 'quote_declined', "
            "'quote_revised', 'quote_withdrawn', 'request_cancelled', 'request_expired')",
            name=op.f("ck_notifications_type_valid"),
        ),
        sa.CheckConstraint("btrim(title) <> ''", name=op.f("ck_notifications_title_not_blank")),
        sa.CheckConstraint("btrim(body) <> ''", name=op.f("ck_notifications_body_not_blank")),
        sa.ForeignKeyConstraint(
            ["user_id"],
            ["users.id"],
            name=op.f("fk_notifications_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_notifications")),
    )
    op.create_index("ix_notifications_user_created", "notifications", ["user_id", "created_at"])
    op.create_index(
        "ix_notifications_user_unread",
        "notifications",
        ["user_id"],
        postgresql_where=sa.text("read_at IS NULL"),
    )

    # The bootstrap role grants full DML by default. Status histories are the
    # business audit trail, so the runtime role may only append and read them.
    op.execute(
        """
        DO $$
        BEGIN
            IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'repairquote_app') THEN
                REVOKE UPDATE, DELETE, TRUNCATE
                    ON quote_status_history, repair_request_status_history
                    FROM repairquote_app;
                GRANT SELECT, INSERT
                    ON quote_status_history, repair_request_status_history
                    TO repairquote_app;
            END IF;
        END
        $$;
        """
    )


def downgrade() -> None:
    op.drop_index("ix_notifications_user_unread", table_name="notifications")
    op.drop_index("ix_notifications_user_created", table_name="notifications")
    op.drop_table("notifications")
    op.drop_index(
        "ix_request_status_history_request_created",
        table_name="repair_request_status_history",
    )
    op.drop_table("repair_request_status_history")
    op.drop_index(
        "ix_quote_status_history_quote_created",
        table_name="quote_status_history",
    )
    op.drop_table("quote_status_history")
    op.drop_index("ux_quotes_single_successor", table_name="quotes")
    op.drop_index("ux_quotes_accepted_per_request", table_name="quotes")
    op.drop_index("ux_quotes_open_per_shop", table_name="quotes")
    op.drop_index("ix_quotes_status_expires", table_name="quotes")
    op.drop_index("ix_quotes_request_status", table_name="quotes")
    op.drop_index("ix_quotes_business_created", table_name="quotes")
    op.drop_table("quotes")
