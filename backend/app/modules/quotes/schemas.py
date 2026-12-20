from datetime import datetime
from enum import StrEnum
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.modules.businesses.models import Business, BusinessLocation
from app.modules.businesses.schemas import ShopAreaSummary
from app.modules.quotes.models import (
    QUOTE_EXPIRY_MAX_DAYS,
    QUOTE_EXPIRY_MIN_DAYS,
    PartQuality,
    Quote,
    QuoteStatus,
    QuoteStatusHistory,
)
from app.modules.repair_requests.models import (
    REQUEST_EXPIRY,
    RepairRequest,
    RepairRequestStatus,
)
from app.modules.repair_requests.schemas import (
    AreaSummary,
    DeviceModelSummary,
    RepairCategorySummary,
)

_INT_MAX = 2_147_483_647


class QuoteHistoryActor(StrEnum):
    customer = "customer"
    shop = "shop"
    system = "system"


def _trim_optional(value: str | None, field: str) -> str | None:
    if value is None:
        return None
    normalized = value.strip()
    if not normalized:
        raise ValueError(f"{field} must not be blank")
    return normalized


def _trim_required(value: str, field: str) -> str:
    normalized = value.strip()
    if not normalized:
        raise ValueError(f"{field} must not be blank")
    return normalized


class QuoteCreateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    labour_cost_npr: int = Field(ge=0, le=1_000_000_000)
    parts_cost_npr: int = Field(ge=0, le=1_000_000_000)
    part_quality: PartQuality
    estimated_days_min: int = Field(ge=1, le=365)
    estimated_days_max: int = Field(ge=1, le=365)
    expires_in_days: int = Field(ge=QUOTE_EXPIRY_MIN_DAYS, le=QUOTE_EXPIRY_MAX_DAYS)
    warranty_days: int | None = Field(default=None, ge=0, le=3650)
    warranty_text: str | None = Field(default=None, max_length=500)
    notes: str | None = Field(default=None, max_length=1000)
    conditions: str | None = Field(default=None, max_length=1000)

    @field_validator("warranty_text", "notes", "conditions")
    @classmethod
    def normalize_optional_text(cls, value: str | None, info: object) -> str | None:
        field = getattr(info, "field_name", "text")
        return _trim_optional(value, field)

    @model_validator(mode="after")
    def validate_duration_and_total(self) -> "QuoteCreateRequest":
        if self.estimated_days_max < self.estimated_days_min:
            raise ValueError(
                "estimated_days_max must be greater than or equal to estimated_days_min"
            )
        if self.labour_cost_npr + self.parts_cost_npr > _INT_MAX:
            raise ValueError("the total estimate is too large")
        return self


class QuoteRevisionRequest(QuoteCreateRequest):
    reason: str = Field(min_length=1, max_length=500)

    @field_validator("reason")
    @classmethod
    def normalize_reason(cls, value: str) -> str:
        return _trim_required(value, "reason")


class QuoteAcceptRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    share_phone: bool = False


class QuoteDeclineRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    reason: str | None = Field(default=None, max_length=500)

    @field_validator("reason")
    @classmethod
    def normalize_reason(cls, value: str | None) -> str | None:
        return _trim_optional(value, "reason")


class QuoteBusinessSummary(BaseModel):
    id: UUID
    name: str
    phone: str
    primary_area: ShopAreaSummary | None

    @classmethod
    def from_model(cls, business: Business) -> "QuoteBusinessSummary":
        primary: BusinessLocation | None = None
        for location in sorted(
            business.locations,
            key=lambda item: (not item.is_primary, item.created_at, item.id),
        ):
            if location.is_primary or primary is None:
                primary = location
                if location.is_primary:
                    break
        primary_area = None
        if primary is not None:
            primary_area = ShopAreaSummary(
                id=primary.area.id,
                district_id=primary.area.district_id,
                district_name=primary.area.district.name,
                name=primary.area.name,
            )
        return cls(
            id=business.id,
            name=business.name,
            phone=business.phone,
            primary_area=primary_area,
        )


class QuoteSupersedesSummary(BaseModel):
    id: UUID
    revision_no: int
    status: QuoteStatus
    total_cost_npr: int

    @classmethod
    def from_model(cls, quote: Quote) -> "QuoteSupersedesSummary":
        return cls(
            id=quote.id,
            revision_no=quote.revision_no,
            status=QuoteStatus(quote.status),
            total_cost_npr=quote.total_cost_npr,
        )


class QuoteStatusHistoryResponse(BaseModel):
    id: UUID
    from_status: str | None
    to_status: str
    actor: QuoteHistoryActor
    reason: str | None
    created_at: datetime

    @classmethod
    def from_model(
        cls,
        history: QuoteStatusHistory,
        *,
        consumer_user_id: UUID,
    ) -> "QuoteStatusHistoryResponse":
        if history.actor_user_id is None:
            actor = QuoteHistoryActor.system
        elif history.actor_user_id == consumer_user_id:
            actor = QuoteHistoryActor.customer
        else:
            actor = QuoteHistoryActor.shop
        return cls(
            id=history.id,
            from_status=history.from_status,
            to_status=history.to_status,
            actor=actor,
            reason=history.reason,
            created_at=history.created_at,
        )


def _revision_reason(quote: Quote) -> str | None:
    for history in quote.status_history:
        if (
            history.from_status is None
            and history.to_status == QuoteStatus.submitted.value
            and history.reason is not None
        ):
            return history.reason
    return None


class CustomerQuoteResponse(BaseModel):
    id: UUID
    repair_request_id: UUID
    request_status: RepairRequestStatus
    status: QuoteStatus
    revision_no: int
    supersedes_quote: QuoteSupersedesSummary | None
    revision_reason: str | None
    business: QuoteBusinessSummary
    labour_cost_npr: int
    parts_cost_npr: int
    total_cost_npr: int
    part_quality: PartQuality
    estimated_days_min: int
    estimated_days_max: int
    expires_at: datetime
    warranty_days: int | None
    warranty_text: str | None
    notes: str | None
    conditions: str | None
    viewed_at: datetime | None
    accepted_at: datetime | None
    declined_at: datetime | None
    withdrawn_at: datetime | None
    share_phone: bool
    contact_share_consent_at: datetime | None
    created_at: datetime
    updated_at: datetime

    @classmethod
    def from_model(cls, quote: Quote) -> "CustomerQuoteResponse":
        return cls(
            id=quote.id,
            repair_request_id=quote.repair_request_id,
            request_status=RepairRequestStatus(quote.repair_request.status),
            status=QuoteStatus(quote.status),
            revision_no=quote.revision_no,
            supersedes_quote=(
                QuoteSupersedesSummary.from_model(quote.supersedes_quote)
                if quote.supersedes_quote is not None
                else None
            ),
            revision_reason=_revision_reason(quote),
            business=QuoteBusinessSummary.from_model(quote.business),
            labour_cost_npr=quote.labour_cost_npr,
            parts_cost_npr=quote.parts_cost_npr,
            total_cost_npr=quote.total_cost_npr,
            part_quality=PartQuality(quote.part_quality),
            estimated_days_min=quote.estimated_days_min,
            estimated_days_max=quote.estimated_days_max,
            expires_at=quote.expires_at,
            warranty_days=quote.warranty_days,
            warranty_text=quote.warranty_text,
            notes=quote.notes,
            conditions=quote.conditions,
            viewed_at=quote.viewed_at,
            accepted_at=quote.accepted_at,
            declined_at=quote.declined_at,
            withdrawn_at=quote.withdrawn_at,
            share_phone=quote.share_phone,
            contact_share_consent_at=quote.contact_share_consent_at,
            created_at=quote.created_at,
            updated_at=quote.updated_at,
        )


class ShopQuoteRequestSummary(BaseModel):
    """Privacy-safe request summary embedded in a shop quote view."""

    id: UUID
    status: RepairRequestStatus
    device_model: DeviceModelSummary | None
    custom_device_label: str | None
    repair_category: RepairCategorySummary | None
    area: AreaSummary | None
    submitted_at: datetime | None
    expires_at: datetime | None

    @classmethod
    def from_model(cls, request: RepairRequest) -> "ShopQuoteRequestSummary":
        device = None
        if request.device_model is not None:
            device = DeviceModelSummary(
                id=request.device_model.id,
                brand_id=request.device_model.brand_id,
                brand_name=request.device_model.brand.name,
                name=request.device_model.name,
                release_year=request.device_model.release_year,
            )
        category = None
        if request.repair_category is not None:
            category = RepairCategorySummary(
                id=request.repair_category.id,
                name=request.repair_category.name,
                slug=request.repair_category.slug,
            )
        area = None
        if request.area is not None:
            area = AreaSummary(
                id=request.area.id,
                district_id=request.area.district_id,
                district_name=request.area.district.name,
                name=request.area.name,
            )
        expires_at = None
        if request.submitted_at is not None:
            expires_at = request.submitted_at + REQUEST_EXPIRY
        return cls(
            id=request.id,
            status=RepairRequestStatus(request.status),
            device_model=device,
            custom_device_label=request.custom_device_label,
            repair_category=category,
            area=area,
            submitted_at=request.submitted_at,
            expires_at=expires_at,
        )


class CustomerContact(BaseModel):
    full_name: str
    phone: str


class ShopQuoteResponse(BaseModel):
    id: UUID
    repair_request_id: UUID
    request: ShopQuoteRequestSummary
    status: QuoteStatus
    revision_no: int
    supersedes_quote: QuoteSupersedesSummary | None
    revision_reason: str | None
    labour_cost_npr: int
    parts_cost_npr: int
    total_cost_npr: int
    part_quality: PartQuality
    estimated_days_min: int
    estimated_days_max: int
    expires_at: datetime
    warranty_days: int | None
    warranty_text: str | None
    notes: str | None
    conditions: str | None
    viewed_at: datetime | None
    accepted_at: datetime | None
    declined_at: datetime | None
    withdrawn_at: datetime | None
    share_phone: bool
    contact_share_consent_at: datetime | None
    created_at: datetime
    updated_at: datetime
    customer_contact: CustomerContact | None

    @classmethod
    def from_model(cls, quote: Quote) -> "ShopQuoteResponse":
        customer_contact = None
        consumer = quote.repair_request.consumer
        if (
            quote.status == QuoteStatus.accepted.value
            and quote.share_phone
            and quote.contact_share_consent_at is not None
            and consumer.phone
        ):
            customer_contact = CustomerContact(
                full_name=consumer.full_name,
                phone=consumer.phone,
            )
        return cls(
            id=quote.id,
            repair_request_id=quote.repair_request_id,
            request=ShopQuoteRequestSummary.from_model(quote.repair_request),
            status=QuoteStatus(quote.status),
            revision_no=quote.revision_no,
            supersedes_quote=(
                QuoteSupersedesSummary.from_model(quote.supersedes_quote)
                if quote.supersedes_quote is not None
                else None
            ),
            revision_reason=_revision_reason(quote),
            labour_cost_npr=quote.labour_cost_npr,
            parts_cost_npr=quote.parts_cost_npr,
            total_cost_npr=quote.total_cost_npr,
            part_quality=PartQuality(quote.part_quality),
            estimated_days_min=quote.estimated_days_min,
            estimated_days_max=quote.estimated_days_max,
            expires_at=quote.expires_at,
            warranty_days=quote.warranty_days,
            warranty_text=quote.warranty_text,
            notes=quote.notes,
            conditions=quote.conditions,
            viewed_at=quote.viewed_at,
            accepted_at=quote.accepted_at,
            declined_at=quote.declined_at,
            withdrawn_at=quote.withdrawn_at,
            share_phone=quote.share_phone,
            contact_share_consent_at=quote.contact_share_consent_at,
            created_at=quote.created_at,
            updated_at=quote.updated_at,
            customer_contact=customer_contact,
        )


class CustomerQuoteListResponse(BaseModel):
    items: list[CustomerQuoteResponse]
    total: int
    limit: int
    offset: int


class ShopQuoteListResponse(BaseModel):
    items: list[ShopQuoteResponse]
    total: int
    limit: int
    offset: int


class QuoteHistoryListResponse(BaseModel):
    items: list[QuoteStatusHistoryResponse]
    total: int
    limit: int
    offset: int
