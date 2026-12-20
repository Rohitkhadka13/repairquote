from datetime import datetime
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.clock import utc_now
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import add_notification, notify_business_members
from app.modules.quotes.models import Quote, QuoteStatus, QuoteStatusHistory
from app.modules.repair_requests.models import (
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestStatus,
    RepairRequestStatusHistory,
)


def record_quote_status(
    session: Session,
    quote: Quote,
    *,
    from_status: str | None,
    to_status: str,
    actor_user_id: UUID | None = None,
    reason: str | None = None,
    created_at: datetime | None = None,
) -> QuoteStatusHistory:
    history = QuoteStatusHistory(
        quote_id=quote.id,
        from_status=from_status,
        to_status=to_status,
        actor_user_id=actor_user_id,
        reason=reason,
        created_at=created_at or utc_now(),
    )
    session.add(history)
    return history


def record_request_status(
    session: Session,
    request: RepairRequest,
    *,
    from_status: str | None,
    to_status: str,
    actor_user_id: UUID | None = None,
    reason: str | None = None,
    created_at: datetime | None = None,
) -> RepairRequestStatusHistory:
    history = RepairRequestStatusHistory(
        request_id=request.id,
        from_status=from_status,
        to_status=to_status,
        actor_user_id=actor_user_id,
        reason=reason,
        created_at=created_at or utc_now(),
    )
    session.add(history)
    return history


def _submitted_quotes_for_request(
    session: Session,
    request_id: UUID,
    *,
    exclude_quote_id: UUID | None = None,
) -> list[Quote]:
    statement = (
        select(Quote)
        .where(
            Quote.repair_request_id == request_id,
            Quote.status == QuoteStatus.submitted.value,
        )
        .with_for_update()
    )
    if exclude_quote_id is not None:
        statement = statement.where(Quote.id != exclude_quote_id)
    return list(session.scalars(statement).all())


def close_submitted_quotes(
    session: Session,
    request_id: UUID,
    *,
    reason: str,
    exclude_quote_id: UUID | None = None,
    notify_type: NotificationType | None = None,
    notification_title: str | None = None,
    notification_body: str | None = None,
) -> list[Quote]:
    """Closes open quotes in the caller's transaction, with history/notifications."""

    now = utc_now()
    quotes = _submitted_quotes_for_request(
        session,
        request_id,
        exclude_quote_id=exclude_quote_id,
    )
    for quote in quotes:
        quote.status = QuoteStatus.closed.value
        quote.updated_at = now
        record_quote_status(
            session,
            quote,
            from_status=QuoteStatus.submitted.value,
            to_status=QuoteStatus.closed.value,
            reason=reason,
        )
        if notify_type is not None:
            notify_business_members(
                session,
                business_id=quote.business_id,
                notification_type=notify_type,
                title=notification_title or "Estimate closed",
                body=notification_body or "A repair request you quoted is no longer open.",
                data={
                    "request_id": str(request_id),
                    "quote_id": str(quote.id),
                },
            )
    return quotes


def expire_request(
    session: Session,
    request: RepairRequest,
    *,
    now: datetime | None = None,
) -> None:
    """Transitions one submitted request to expired inside the caller's transaction."""

    timestamp = now or utc_now()
    request.status = RepairRequestStatus.expired.value
    request.expired_at = timestamp
    request.updated_at = timestamp
    record_request_status(
        session,
        request,
        from_status=RepairRequestStatus.submitted.value,
        to_status=RepairRequestStatus.expired.value,
        reason="The request expired without an accepted estimate.",
        created_at=timestamp,
    )
    close_submitted_quotes(
        session,
        request.id,
        reason="The repair request expired.",
        notify_type=NotificationType.request_expired,
        notification_title="Request expired",
        notification_body="A repair request you quoted expired.",
    )
    add_notification(
        session,
        user_id=request.consumer_user_id,
        notification_type=NotificationType.request_expired,
        title="Request expired",
        body="Your repair request expired without an accepted estimate.",
        data={"request_id": str(request.id)},
    )


def expire_overdue_requests(
    session: Session,
    *,
    consumer_user_id: UUID | None = None,
    request_id: UUID | None = None,
    now: datetime | None = None,
) -> int:
    """Lazily expires submitted requests older than 14 days.

    Row locks make concurrent lazy expiry and the CLI job idempotent.
    """

    timestamp = now or utc_now()
    cutoff = timestamp - REQUEST_EXPIRY
    filters = [
        RepairRequest.status == RepairRequestStatus.submitted.value,
        RepairRequest.submitted_at.is_not(None),
        RepairRequest.submitted_at <= cutoff,
    ]
    if consumer_user_id is not None:
        filters.append(RepairRequest.consumer_user_id == consumer_user_id)
    if request_id is not None:
        filters.append(RepairRequest.id == request_id)
    requests = list(session.scalars(select(RepairRequest).where(*filters).with_for_update()).all())
    for request in requests:
        expire_request(session, request, now=timestamp)
    if requests:
        session.commit()
    return len(requests)


def expire_overdue_quotes(
    session: Session,
    *,
    request_id: UUID | None = None,
    quote_id: UUID | None = None,
    business_id: UUID | None = None,
    now: datetime | None = None,
) -> int:
    """Persists submitted-quote expiry. Expired quotes do not notify."""

    timestamp = now or utc_now()
    filters = [
        Quote.status == QuoteStatus.submitted.value,
        Quote.expires_at <= timestamp,
    ]
    if request_id is not None:
        filters.append(Quote.repair_request_id == request_id)
    if quote_id is not None:
        filters.append(Quote.id == quote_id)
    if business_id is not None:
        filters.append(Quote.business_id == business_id)
    quotes = list(session.scalars(select(Quote).where(*filters).with_for_update()).all())
    for quote in quotes:
        quote.status = QuoteStatus.expired.value
        quote.updated_at = timestamp
        record_quote_status(
            session,
            quote,
            from_status=QuoteStatus.submitted.value,
            to_status=QuoteStatus.expired.value,
            reason="The estimate expired.",
            created_at=timestamp,
        )
    if quotes:
        session.commit()
    return len(quotes)


def run_expiry_job(
    session: Session,
    *,
    now: datetime | None = None,
) -> tuple[int, int]:
    """Expires all overdue requests and quotes; safe to run repeatedly."""

    timestamp = now or utc_now()
    requests = expire_overdue_requests(session, now=timestamp)
    quotes = expire_overdue_quotes(session, now=timestamp)
    return requests, quotes
