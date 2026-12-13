"""Imports the versioned catalogue seed into PostgreSQL.

The command is idempotent: stable natural keys are created or updated, and rows
missing from the fixture are deactivated rather than deleted.

Usage:
    uv run python -m app.cli.import_catalog --dry-run
    uv run python -m app.cli.import_catalog
"""

import argparse
import sys
from collections.abc import Sequence
from pathlib import Path

from pydantic import ValidationError
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import get_settings
from app.db.session import create_database_engine, create_session_factory
from app.modules.catalog.importer import import_catalog
from app.modules.catalog.seed import load_fixture

_DEFAULT_FIXTURE = Path(__file__).resolve().parents[2] / "seeds" / "catalog" / "v1.json"


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Create, update, and deactivate catalogue rows from a seed fixture.",
    )
    parser.add_argument(
        "--fixture",
        type=Path,
        default=_DEFAULT_FIXTURE,
        help=f"Seed JSON file (default: {_DEFAULT_FIXTURE})",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate and apply in a transaction, then roll back.",
    )
    return parser


def _print_validation_error(exc: ValidationError) -> None:
    print("Catalogue fixture is invalid:", file=sys.stderr)
    for error in exc.errors(include_url=False):
        location = ".".join(str(part) for part in error["loc"])
        print(f"  {location}: {error['msg']}", file=sys.stderr)


def main(argv: Sequence[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    try:
        fixture = load_fixture(args.fixture)
    except OSError as exc:
        print(f"Could not read catalogue fixture: {exc}", file=sys.stderr)
        return 2
    except ValidationError as exc:
        _print_validation_error(exc)
        return 2

    settings = get_settings()
    engine = create_database_engine(settings)
    session_factory = create_session_factory(engine)

    try:
        with session_factory() as session:
            try:
                summary = import_catalog(session, fixture)
                if args.dry_run:
                    session.rollback()
                else:
                    session.commit()
            except SQLAlchemyError:
                session.rollback()
                print(
                    "Catalogue import failed and was rolled back.",
                    file=sys.stderr,
                )
                return 1
    finally:
        engine.dispose()

    if args.dry_run:
        print("Dry run: no changes were committed.")
    print(summary.describe())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
