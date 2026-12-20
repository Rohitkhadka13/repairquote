from typing import Any
from uuid import uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.cli import manage_business
from app.modules.businesses.models import Business
from tests.integration.business_helpers import create_business, headers
from tests.integration.catalog_helpers import CatalogIds
from tests.integration.repair_request_helpers import API as REQUEST_API

SHOP_API = "/api/v1/shop"
QUOTES_API = "/api/v1/quotes"


def register_user(
    app: FastAPI,
    register: Any,
    *,
    email: str,
    full_name: str = "Sita Sharma",
    phone: str | None = "+9779812345678",
) -> dict[str, Any]:
    app.state.rate_limiter.clear()
    auth: dict[str, Any] = register(
        email=email,
        full_name=full_name,
        phone=phone,
    )
    return auth


def promote_operator(
    app: FastAPI,
    register: Any,
    *,
    email: str = "operator@example.com",
) -> dict[str, Any]:
    auth = register_user(app, register, email=email, phone=None)
    assert manage_business.main(["promote-admin", email]) == 0
    return auth


def approve_business(business_id: str, operator_email: str = "operator@example.com") -> None:
    assert (
        manage_business.main(
            [
                "approve",
                business_id,
                "--operator-email",
                operator_email,
            ]
        )
        == 0
    )


def set_business_status_cli(
    business_id: str,
    status: str,
    *,
    operator_email: str = "operator@example.com",
    reason: str | None = None,
) -> None:
    argv = [status, business_id, "--operator-email", operator_email]
    if reason is not None:
        argv.extend(["--reason", reason])
    assert manage_business.main(argv) == 0


def create_approved_shop(
    client: TestClient,
    app: FastAPI,
    register: Any,
    ids: CatalogIds,
    *,
    email: str,
    name: str = "Himalaya Repairs",
    service_area_ids: list[str] | None = None,
    repair_category_ids: list[str] | None = None,
    area_id: str | None = None,
    phone: str = "9812345678",
) -> tuple[dict[str, Any], dict[str, Any], dict[str, str]]:
    auth = register_user(app, register, email=email, full_name=f"{name} Owner")
    headers_ = headers(auth)
    business = create_business(
        client,
        headers_,
        ids,
        name=name,
        phone=phone,
        service_area_ids=service_area_ids,
        repair_category_ids=repair_category_ids,
        area_id=area_id,
    )
    approve_business(business["id"])
    return auth, business, headers_


def create_submitted_request(
    client: TestClient,
    app: FastAPI,
    consumer_headers: dict[str, str],
    ids: CatalogIds,
    *,
    area_id: str | None = None,
    category_id: str | None = None,
    description: str = "Cracked screen on the top-right corner.",
    image: bool = False,
) -> dict[str, Any]:
    from tests.integration.repair_request_helpers import image_bytes, upload_image

    response = client.post(
        REQUEST_API,
        json={
            "client_request_id": str(uuid4()),
            "device_model_id": str(ids.galaxy_a15_id),
            "repair_category_id": category_id or str(ids.screen_id),
            "description": description,
            "area_id": area_id or str(ids.thamel_id),
        },
        headers=consumer_headers,
    )
    assert response.status_code == 201, response.text
    draft = response.json()
    if image:
        uploaded = upload_image(client, consumer_headers, draft["id"], image_bytes())
        assert uploaded.status_code == 201, uploaded.text
    submitted = client.post(
        f"{REQUEST_API}/{draft['id']}/submit",
        headers=consumer_headers,
    )
    assert submitted.status_code == 200, submitted.text
    body: dict[str, Any] = submitted.json()
    return body


def quote_payload(**overrides: Any) -> dict[str, Any]:
    payload: dict[str, Any] = {
        "labour_cost_npr": 1500,
        "parts_cost_npr": 8000,
        "part_quality": "aftermarket",
        "estimated_days_min": 1,
        "estimated_days_max": 2,
        "expires_in_days": 7,
        "warranty_days": 30,
        "warranty_text": "Covers manufacturing defects only.",
        "notes": "Screen and digitizer replacement.",
        "conditions": "Final price may change after inspection.",
    }
    payload.update(overrides)
    return payload


def submit_quote(
    client: TestClient,
    shop_headers: dict[str, str],
    request_id: str,
    *,
    expected_status: int = 201,
    **overrides: Any,
) -> Any:
    return client.post(
        f"{SHOP_API}/repair-requests/{request_id}/quotes",
        json=quote_payload(**overrides),
        headers=shop_headers,
    )


def revise_quote(
    client: TestClient,
    shop_headers: dict[str, str],
    quote_id: str,
    *,
    reason: str = "Additional screen connector damage found during inspection.",
    expected_status: int = 201,
    **overrides: Any,
) -> Any:
    return client.post(
        f"{SHOP_API}/quotes/{quote_id}/revisions",
        json={**quote_payload(**overrides), "reason": reason},
        headers=shop_headers,
    )


def accept_quote(
    client: TestClient,
    consumer_headers: dict[str, str],
    quote_id: str,
    *,
    share_phone: bool = False,
    expected_status: int = 200,
) -> Any:
    return client.post(
        f"{QUOTES_API}/{quote_id}/accept",
        json={"share_phone": share_phone},
        headers=consumer_headers,
    )


def decline_quote(
    client: TestClient,
    consumer_headers: dict[str, str],
    quote_id: str,
    *,
    reason: str | None = None,
    expected_status: int = 200,
) -> Any:
    payload: dict[str, Any] = {}
    if reason is not None:
        payload["reason"] = reason
    return client.post(
        f"{QUOTES_API}/{quote_id}/decline",
        json=payload,
        headers=consumer_headers,
    )


def get_notifications(
    client: TestClient,
    auth_headers: dict[str, str],
    *,
    limit: int = 50,
    offset: int = 0,
) -> dict[str, Any]:
    response = client.get(
        f"/api/v1/notifications?limit={limit}&offset={offset}",
        headers=auth_headers,
    )
    assert response.status_code == 200, response.text
    body: dict[str, Any] = response.json()
    return body


def notification_types(client: TestClient, auth_headers: dict[str, str]) -> list[str]:
    return [item["type"] for item in get_notifications(client, auth_headers)["items"]]


def set_quote_expired(app: FastAPI, quote_id: str) -> None:
    from datetime import UTC, datetime, timedelta
    from uuid import UUID

    from app.modules.quotes.models import Quote

    with app.state.session_factory() as session:
        quote = session.get(Quote, UUID(quote_id))
        assert quote is not None
        quote.expires_at = datetime.now(UTC) - timedelta(minutes=5)
        session.commit()


def set_request_submitted_at(
    app: FastAPI,
    request_id: str,
    *,
    days_ago: int,
) -> None:
    from datetime import UTC, datetime, timedelta
    from uuid import UUID

    from app.modules.repair_requests.models import RepairRequest

    with app.state.session_factory() as session:
        request = session.get(RepairRequest, UUID(request_id))
        assert request is not None
        request.submitted_at = datetime.now(UTC) - timedelta(days=days_ago)
        session.commit()


def business_status(app: FastAPI, business_id: str) -> str:
    from uuid import UUID

    with app.state.session_factory() as session:
        business: Business | None = session.get(Business, UUID(business_id))
        assert business is not None
        return business.status
