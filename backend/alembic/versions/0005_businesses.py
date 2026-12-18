"""businesses, members, locations, service areas, and categories

Revision ID: 0005_businesses
Revises: 0004_repair_requests
Create Date: 2026-12-18 11:42:45.978214

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0005_businesses"
down_revision: str | None = "0004_repair_requests"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "businesses",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("name", sa.String(length=120), nullable=False),
        sa.Column("description", sa.String(length=1000), nullable=True),
        sa.Column("phone", sa.String(length=20), nullable=False),
        sa.Column("status", sa.String(length=16), server_default="pending", nullable=False),
        sa.Column("created_by_user_id", sa.Uuid(), nullable=False),
        sa.Column("approved_by_user_id", sa.Uuid(), nullable=True),
        sa.Column("approved_at", sa.DateTime(timezone=True), nullable=True),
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
        sa.CheckConstraint("btrim(name) <> ''", name=op.f("ck_businesses_name_not_blank")),
        sa.CheckConstraint("btrim(phone) <> ''", name=op.f("ck_businesses_phone_not_blank")),
        sa.CheckConstraint(
            "description IS NULL OR "
            "(btrim(description) <> '' AND char_length(description) <= 1000)",
            name=op.f("ck_businesses_description_valid"),
        ),
        sa.CheckConstraint(
            "status <> 'active' OR (approved_at IS NOT NULL AND approved_by_user_id IS NOT NULL)",
            name=op.f("ck_businesses_active_requires_approval"),
        ),
        sa.CheckConstraint(
            "status IN ('pending', 'active', 'suspended', 'closed')",
            name=op.f("ck_businesses_status_valid"),
        ),
        sa.ForeignKeyConstraint(
            ["approved_by_user_id"],
            ["users.id"],
            name=op.f("fk_businesses_approved_by_user_id_users"),
            ondelete="RESTRICT",
        ),
        sa.ForeignKeyConstraint(
            ["created_by_user_id"],
            ["users.id"],
            name=op.f("fk_businesses_created_by_user_id_users"),
            ondelete="RESTRICT",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_businesses")),
    )
    op.create_index("ix_businesses_status", "businesses", ["status"], unique=False)
    op.create_table(
        "business_locations",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("business_id", sa.Uuid(), nullable=False),
        sa.Column("area_id", sa.Uuid(), nullable=False),
        sa.Column("address_line", sa.String(length=200), nullable=True),
        sa.Column("landmark", sa.String(length=120), nullable=True),
        sa.Column("is_primary", sa.Boolean(), server_default=sa.text("true"), nullable=False),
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
            "address_line IS NULL OR "
            "(btrim(address_line) <> '' AND char_length(address_line) <= 200)",
            name=op.f("ck_business_locations_address_line_valid"),
        ),
        sa.CheckConstraint(
            "landmark IS NULL OR (btrim(landmark) <> '' AND char_length(landmark) <= 120)",
            name=op.f("ck_business_locations_landmark_valid"),
        ),
        sa.ForeignKeyConstraint(
            ["area_id"],
            ["areas.id"],
            name=op.f("fk_business_locations_area_id_areas"),
            ondelete="RESTRICT",
        ),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name=op.f("fk_business_locations_business_id_businesses"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_business_locations")),
    )
    op.create_index(
        "ux_business_locations_primary",
        "business_locations",
        ["business_id"],
        unique=True,
        postgresql_where=sa.text("is_primary"),
    )
    op.create_table(
        "business_members",
        sa.Column("id", sa.Uuid(), server_default=sa.text("gen_random_uuid()"), nullable=False),
        sa.Column("business_id", sa.Uuid(), nullable=False),
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column("role", sa.String(length=16), server_default="owner", nullable=False),
        sa.Column("status", sa.String(length=16), server_default="active", nullable=False),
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
            "role IN ('owner', 'staff')", name=op.f("ck_business_members_role_valid")
        ),
        sa.CheckConstraint(
            "status IN ('active', 'inactive')", name=op.f("ck_business_members_status_valid")
        ),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name=op.f("fk_business_members_business_id_businesses"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["user_id"],
            ["users.id"],
            name=op.f("fk_business_members_user_id_users"),
            ondelete="RESTRICT",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_business_members")),
        sa.UniqueConstraint("business_id", "user_id", name=op.f("uq_business_members_business_id")),
    )
    op.create_index(
        "ux_business_members_active_owner_business",
        "business_members",
        ["business_id"],
        unique=True,
        postgresql_where=sa.text("role = 'owner' AND status = 'active'"),
    )
    op.create_index(
        "ux_business_members_active_owner_user",
        "business_members",
        ["user_id"],
        unique=True,
        postgresql_where=sa.text("role = 'owner' AND status = 'active'"),
    )
    op.create_table(
        "business_repair_categories",
        sa.Column("business_id", sa.Uuid(), nullable=False),
        sa.Column("repair_category_id", sa.Uuid(), nullable=False),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name=op.f("fk_business_repair_categories_business_id_businesses"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["repair_category_id"],
            ["repair_categories.id"],
            name=op.f("fk_business_repair_categories_repair_category_id_repair_categories"),
            ondelete="RESTRICT",
        ),
        sa.PrimaryKeyConstraint(
            "business_id", "repair_category_id", name=op.f("pk_business_repair_categories")
        ),
    )
    op.create_table(
        "business_service_areas",
        sa.Column("business_id", sa.Uuid(), nullable=False),
        sa.Column("area_id", sa.Uuid(), nullable=False),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["area_id"],
            ["areas.id"],
            name=op.f("fk_business_service_areas_area_id_areas"),
            ondelete="RESTRICT",
        ),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name=op.f("fk_business_service_areas_business_id_businesses"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("business_id", "area_id", name=op.f("pk_business_service_areas")),
    )


def downgrade() -> None:
    op.drop_table("business_service_areas")
    op.drop_table("business_repair_categories")
    op.drop_table("business_members")
    op.drop_table("business_locations")
    op.drop_index("ix_businesses_status", table_name="businesses")
    op.drop_table("businesses")
