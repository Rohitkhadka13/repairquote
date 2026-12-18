from typing import Any

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.modules.businesses.models import Business
from tests.integration.catalog_helpers import CatalogIds

BUSINESS_API = "/api/v1/businesses"
SHOP_API = "/api/v1/shop"


def headers(auth: dict[str, Any]) -> dict[str, str]:
    return {"Authorization": f"Bearer {auth['access_token']}"}


def create_business(
    client: TestClient,
    auth_headers: dict[str, str],
    ids: CatalogIds,
    *,
    name: str = "Himalaya Repairs",
    description: str | None = "Trusted neighbourhood phone repairs.",
    phone: str = "9812345678",
    area_id: str | None = None,
    address_line: str | None = "Near the main chowk",
    landmark: str | None = "Opposite the bank",
    service_area_ids: list[str] | None = None,
    repair_category_ids: list[str] | None = None,
    expected_status: int = 201,
) -> dict[str, Any]:
    payload: dict[str, object] = {
        "name": name,
        "phone": phone,
        "area_id": area_id or str(ids.thamel_id),
        "address_line": address_line,
        "landmark": landmark,
        "service_area_ids": (
            service_area_ids
            if service_area_ids is not None
            else [str(ids.thamel_id), str(ids.baneshwor_id)]
        ),
        "repair_category_ids": (
            repair_category_ids if repair_category_ids is not None else [str(ids.screen_id)]
        ),
    }
    if description is not None:
        payload["description"] = description
    response = client.post(BUSINESS_API, json=payload, headers=auth_headers)
    assert response.status_code == expected_status, response.text
    body: dict[str, Any] = response.json()
    return body


def set_business_status(
    app: FastAPI,
    business_id: str,
    status: str,
) -> None:
    with app.state.session_factory() as session:
        business = session.get(Business, business_id)
        assert business is not None
        business.status = status
        session.commit()
