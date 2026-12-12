from datetime import UTC, datetime


def utc_now() -> datetime:
    """Returns the current UTC time with timezone information."""

    return datetime.now(UTC)
