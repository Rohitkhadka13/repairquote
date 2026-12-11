"""Establish the empty schema baseline.

Revision ID: 0001_baseline
Revises:
Create Date: 2026-12-11

The baseline is intentionally empty. Database roles, extensions, and grants are
bootstrapped outside application migrations; domain tables arrive with their
features.
"""

from collections.abc import Sequence

revision: str = "0001_baseline"
down_revision: str | None = None
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    pass


def downgrade() -> None:
    pass
