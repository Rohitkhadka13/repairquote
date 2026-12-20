"""Persists overdue quote and repair-request expiry.

The job is idempotent and safe to run from cron or manually. It expires
submitted quotes at their own deadline, and submitted requests 14 days after
submission; open quotes on an expired request are closed and notifications are
written in the same transaction.

Usage:
    uv run python -m app.cli.expire_quotes
"""

import sys
from collections.abc import Sequence

from sqlalchemy.exc import SQLAlchemyError

from app.core.config import get_settings
from app.core.logging import configure_logging
from app.db.session import create_database_engine, create_session_factory
from app.modules.quotes.lifecycle import run_expiry_job


def main(argv: Sequence[str] | None = None) -> int:
    _ = argv
    settings = get_settings()
    engine = create_database_engine(settings)
    session_factory = create_session_factory(engine)
    try:
        with session_factory() as session:
            try:
                requests, quotes = run_expiry_job(session)
            except SQLAlchemyError:
                session.rollback()
                print("Expiry processing failed and was rolled back.", file=sys.stderr)
                return 1
            print(f"Expired {requests} repair requests and {quotes} estimates.")
            return 0
    finally:
        engine.dispose()


if __name__ == "__main__":
    configure_logging(get_settings().log_level)
    raise SystemExit(main())
