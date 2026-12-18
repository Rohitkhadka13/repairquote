"""Operator CLI for approving, suspending, and closing businesses.

Business status cannot be changed over HTTP. Approvals, suspensions, closures,
and platform-admin promotions are logged as structured events.

Usage:
    uv run python -m app.cli.manage_business list
    uv run python -m app.cli.manage_business approve BUSINESS_ID --operator-email ops@example.com
    uv run python -m app.cli.manage_business suspend BUSINESS_ID \
        --operator-email ops@example.com --reason "Review"
    uv run python -m app.cli.manage_business close BUSINESS_ID \
        --operator-email ops@example.com --reason "Closed by owner request"
    uv run python -m app.cli.manage_business promote-admin ops@example.com
    uv run python -m app.cli.manage_business demote-admin ops@example.com
"""

import argparse
import sys
from collections.abc import Sequence
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.errors import AppError
from app.core.logging import configure_logging
from app.db.session import create_database_engine, create_session_factory
from app.modules.businesses.models import Business, BusinessStatus
from app.modules.businesses.service import BusinessAdministrationService
from app.modules.users.models import User

_COMMANDS = ("list", "approve", "suspend", "close", "promote-admin", "demote-admin")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Review businesses and manage shop approval status.",
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    list_parser = subparsers.add_parser("list", help="List businesses and statuses.")
    list_parser.add_argument(
        "--status",
        choices=[status.value for status in BusinessStatus],
        default=None,
    )
    list_parser.add_argument("--limit", type=int, default=50)
    list_parser.add_argument("--offset", type=int, default=0)

    for command in ("approve", "suspend", "close"):
        command_parser = subparsers.add_parser(
            command,
            help=f"{command.capitalize()} a business.",
        )
        command_parser.add_argument("business_id", type=UUID)
        command_parser.add_argument("--operator-email", required=True)
        command_parser.add_argument(
            "--reason",
            required=command in {"suspend", "close"},
            default=None,
        )

    for command in ("promote-admin", "demote-admin"):
        command_parser = subparsers.add_parser(
            command,
            help=f"{command.replace('-', ' ').capitalize()}.",
        )
        command_parser.add_argument("email")
    return parser


def _print_business(business: Business) -> None:
    print(
        f"{business.id}  {business.status:<9}  "
        f"{business.name}  created={business.created_at.isoformat()}"
    )


def _load_operator(session: Session, email: str) -> User | None:
    return session.scalar(select(User).where(User.email == email.strip().lower()))


def _run_status_command(
    service: BusinessAdministrationService,
    session: Session,
    args: argparse.Namespace,
) -> int:
    operator = _load_operator(session, args.operator_email)
    if operator is None:
        print(
            f"No operator account found for {args.operator_email}.",
            file=sys.stderr,
        )
        return 2
    try:
        if args.command == "approve":
            business = service.approve(operator, args.business_id, reason=args.reason)
        elif args.command == "suspend":
            business = service.suspend(operator, args.business_id, reason=args.reason)
        else:
            business = service.close(operator, args.business_id, reason=args.reason)
    except AppError as exc:
        print(f"Could not {args.command} business: {exc.detail}", file=sys.stderr)
        return 1
    _print_business(business)
    return 0


def main(argv: Sequence[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    settings = get_settings()
    engine = create_database_engine(settings)
    session_factory = create_session_factory(engine)
    try:
        with session_factory() as session:
            service = BusinessAdministrationService(session)
            try:
                if args.command == "list":
                    items, total = service.list_businesses(
                        status=BusinessStatus(args.status) if args.status else None,
                        limit=max(1, min(args.limit, 200)),
                        offset=max(0, args.offset),
                    )
                    for business in items:
                        _print_business(business)
                    print(f"{len(items)} of {total} businesses")
                    return 0
                if args.command in {"approve", "suspend", "close"}:
                    return _run_status_command(service, session, args)
                if args.command == "promote-admin":
                    user = service.promote_admin(args.email)
                    print(f"{user.id}  platform_admin={user.is_platform_admin}")
                    return 0
                user = service.demote_admin(args.email)
                print(f"{user.id}  platform_admin={user.is_platform_admin}")
                return 0
            except AppError as exc:
                print(f"Error: {exc.detail}", file=sys.stderr)
                return 1
            except SQLAlchemyError:
                session.rollback()
                print("Operation failed and was rolled back.", file=sys.stderr)
                return 1
    finally:
        engine.dispose()


if __name__ == "__main__":
    configure_logging(get_settings().log_level)
    raise SystemExit(main())
