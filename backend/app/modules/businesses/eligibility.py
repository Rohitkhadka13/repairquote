from datetime import datetime
from uuid import UUID

from sqlalchemy import ColumnElement, Select, select
from sqlalchemy.orm import Session, selectinload

from app.core.clock import utc_now
from app.modules.businesses.models import (
    Business,
    BusinessLocation,
    BusinessMember,
    BusinessMemberRole,
    BusinessMemberStatus,
    BusinessRepairCategory,
    BusinessServiceArea,
    BusinessStatus,
)
from app.modules.catalog.models import Area
from app.modules.quotes.models import Quote, QuoteStatus
from app.modules.repair_requests.models import (
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestStatus,
)

BUSINESS_LOAD_OPTIONS = (
    selectinload(Business.locations).joinedload(BusinessLocation.area).joinedload(Area.district),
    selectinload(Business.service_areas)
    .joinedload(BusinessServiceArea.area)
    .joinedload(Area.district),
    selectinload(Business.repair_categories).joinedload(BusinessRepairCategory.repair_category),
)


def owned_business_statement(user_id: UUID) -> Select[Business]:
    """Selects the business the user actively owns (any business status)."""

    return (
        select(Business)
        .join(BusinessMember, BusinessMember.business_id == Business.id)
        .where(
            BusinessMember.user_id == user_id,
            BusinessMember.role == BusinessMemberRole.owner.value,
            BusinessMember.status == BusinessMemberStatus.active.value,
        )
        .order_by(Business.created_at, Business.id)
        .limit(1)
    )


def owned_business_for_user(
    session: Session,
    user_id: UUID,
    *,
    for_update: bool = False,
    populate_existing: bool = False,
) -> Business | None:
    statement = owned_business_statement(user_id).options(*BUSINESS_LOAD_OPTIONS)
    if populate_existing:
        statement = statement.execution_options(populate_existing=True)
    if for_update:
        statement = statement.with_for_update(of=Business)
    return session.scalar(statement)


def active_business_for_user(session: Session, user_id: UUID) -> Business | None:
    return session.scalar(
        owned_business_statement(user_id).where(Business.status == BusinessStatus.active.value)
    )


def eligible_request_filters(
    business: Business,
    *,
    now: datetime | None = None,
) -> list[ColumnElement[bool]]:
    """Filters open requests the business may see, excluding own members."""

    reference_time = now or utc_now()
    cutoff = reference_time - REQUEST_EXPIRY
    service_area_ids = select(BusinessServiceArea.area_id).where(
        BusinessServiceArea.business_id == business.id
    )
    category_ids = select(BusinessRepairCategory.repair_category_id).where(
        BusinessRepairCategory.business_id == business.id
    )
    member_user_ids = select(BusinessMember.user_id).where(
        BusinessMember.business_id == business.id
    )
    return [
        RepairRequest.status == RepairRequestStatus.submitted.value,
        RepairRequest.submitted_at.is_not(None),
        RepairRequest.submitted_at > cutoff,
        RepairRequest.area_id.in_(service_area_ids),
        RepairRequest.repair_category_id.in_(category_ids),
        RepairRequest.consumer_user_id.not_in(member_user_ids),
    ]


def is_eligible_for_shop(session: Session, user_id: UUID, request_id: UUID) -> bool:
    """Returns whether the user's active business may view the open request."""

    business = active_business_for_user(session, user_id)
    if business is None:
        return False
    found = session.scalar(
        select(RepairRequest.id).where(
            RepairRequest.id == request_id,
            *eligible_request_filters(business),
        )
    )
    return found is not None


def is_accepted_shop_for_request(session: Session, user_id: UUID, request_id: UUID) -> bool:
    """Returns whether the user's active business owns the accepted quote."""

    business = active_business_for_user(session, user_id)
    if business is None:
        return False
    found = session.scalar(
        select(Quote.id)
        .join(RepairRequest, RepairRequest.id == Quote.repair_request_id)
        .where(
            Quote.repair_request_id == request_id,
            Quote.business_id == business.id,
            Quote.status == QuoteStatus.accepted.value,
            RepairRequest.status == RepairRequestStatus.accepted.value,
        )
    )
    return found is not None


def accepted_quote_business_id(session: Session, request_id: UUID) -> UUID | None:
    return session.scalar(
        select(Quote.business_id).where(
            Quote.repair_request_id == request_id,
            Quote.status == QuoteStatus.accepted.value,
        )
    )
