from datetime import UTC, datetime, timedelta
from typing import Any
from uuid import uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import func, select

from app.modules.repair_requests.models import RepairRequest
from tests.integration.catalog_helpers import CatalogIds, seed_catalog
from tests.integration.repair_request_helpers import (
    API,
    complete_draft,
    create_draft,
)


def _seed(app: FastAPI) -> CatalogIds:
    with app.state.session_factory() as session:
        return seed_catalog(session)


def _headers(auth: dict[str, Any]) -> dict[str, str]:
    return {"Authorization": f"Bearer {auth['access_token']}"}


def test_create_draft_persists_partial_wizard_state(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    draft = create_draft(client, auth_header(auth), ids)

    assert draft["status"] == "draft"
    assert draft["device_model"] == {
        "id": str(ids.galaxy_a15_id),
        "brand_id": str(ids.samsung_id),
        "brand_name": "Samsung",
        "name": "Galaxy A15",
        "release_year": 2023,
    }
    assert draft["custom_device_label"] is None
    assert draft["repair_category"] is None
    assert draft["description"] is None
    assert draft["area"] is None
    assert draft["images"] == []
    assert draft["image_count"] == 0
    assert draft["submitted_at"] is None
    assert draft["expires_at"] is None
    assert "consumer_user_id" not in draft
    assert "storage_key" not in str(draft)

    fetched = client.get(f"{API}/{draft['id']}", headers=auth_header(auth))
    assert fetched.status_code == 200
    assert fetched.json()["id"] == draft["id"]


def test_create_draft_is_idempotent_per_user_client_uuid(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    first_auth = register_user()
    second_auth = register_user(email="other@example.com")
    client_request_id = str(uuid4())

    first = create_draft(
        client,
        auth_header(first_auth),
        ids,
        client_request_id=client_request_id,
    )
    retry = client.post(
        API,
        json={
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
        },
        headers=auth_header(first_auth),
    )
    other_user = create_draft(
        client,
        auth_header(second_auth),
        ids,
        client_request_id=client_request_id,
    )

    assert retry.status_code == 200
    assert retry.json()["id"] == first["id"]
    assert other_user["id"] != first["id"]

    with app.state.session_factory() as session:
        count = session.scalar(select(func.count()).select_from(RepairRequest))
    assert count == 2


def test_unlisted_device_label_is_trimmed(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()

    draft = create_draft(
        client,
        auth_header(auth),
        ids,
        custom_device_label="  Nexus 5  ",
    )

    assert draft["device_model"] is None
    assert draft["custom_device_label"] == "Nexus 5"


def test_create_rejects_invalid_device_category_area_and_text(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    client_request_id = str(uuid4())

    def post(payload: dict[str, object]) -> Any:
        # Validation cases are not exercising the daily creation throttle.
        app.state.rate_limiter.clear()
        return client.post(API, json=payload, headers=headers)

    neither_device = post({"client_request_id": client_request_id})
    both_devices = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
            "custom_device_label": "Nexus 5",
        }
    )
    inactive_model = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.inactive_model_id),
        }
    )
    inactive_category = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
            "repair_category_id": str(ids.inactive_category_id),
        }
    )
    inactive_area = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
            "area_id": str(ids.inactive_area_id),
        }
    )
    blank_description = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
            "description": "   ",
        }
    )
    long_description = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
            "description": "x" * 2001,
        }
    )
    unknown_field = post(
        {
            "client_request_id": client_request_id,
            "device_model_id": str(ids.galaxy_a15_id),
            "status": "submitted",
        }
    )

    for response in (
        neither_device,
        both_devices,
        inactive_model,
        inactive_category,
        inactive_area,
        blank_description,
        long_description,
        unknown_field,
    ):
        assert response.status_code == 422, response.text

    assert inactive_model.json()["errors"][0]["field"] == "device_model_id"
    assert inactive_category.json()["errors"][0]["field"] == "repair_category_id"
    assert inactive_area.json()["errors"][0]["field"] == "area_id"
    assert unknown_field.json()["errors"][0]["field"] == "status"


def test_repair_requests_require_authentication(client: TestClient) -> None:
    for method, path in (
        ("post", API),
        ("get", API),
        ("get", f"{API}/{uuid4()}"),
    ):
        response = getattr(client, method)(path)
        assert response.status_code == 401


def test_list_is_owner_scoped_filterable_and_paginated(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    owner = register_user()
    other = register_user(email="other@example.com")
    owner_headers = auth_header(owner)

    first = create_draft(client, owner_headers, ids)
    second = create_draft(client, owner_headers, ids)
    submitted = complete_draft(client, owner_headers, ids)
    submit_response = client.post(f"{API}/{submitted['id']}/submit", headers=owner_headers)
    assert submit_response.status_code == 200
    create_draft(client, auth_header(other), ids)

    everything = client.get(API, headers=owner_headers)
    drafts = client.get(API, params={"status": "draft"}, headers=owner_headers)
    only_submitted = client.get(API, params={"status": "submitted"}, headers=owner_headers)
    page = client.get(API, params={"limit": 1, "offset": 1}, headers=owner_headers)
    invalid_status = client.get(API, params={"status": "deleted"}, headers=owner_headers)
    invalid_limit = client.get(API, params={"limit": 51}, headers=owner_headers)

    assert everything.status_code == 200
    body = everything.json()
    assert body["total"] == 3
    assert {item["id"] for item in body["items"]} == {
        first["id"],
        second["id"],
        submitted["id"],
    }
    assert drafts.json()["total"] == 2
    assert {item["id"] for item in drafts.json()["items"]} == {first["id"], second["id"]}
    assert only_submitted.json()["total"] == 1
    assert only_submitted.json()["items"][0]["id"] == submitted["id"]
    assert page.json()["total"] == 3
    assert len(page.json()["items"]) == 1
    assert invalid_status.status_code == 422
    assert invalid_limit.status_code == 422

    other_list = client.get(API, headers=auth_header(other))
    assert other_list.status_code == 200
    assert other_list.json()["total"] == 1


def test_another_user_cannot_read_or_change_a_request(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    owner = register_user()
    other = register_user(email="other@example.com")
    owner_headers = auth_header(owner)
    other_headers = auth_header(other)
    draft = create_draft(
        client,
        owner_headers,
        ids,
        category=True,
        description=True,
        area=True,
    )

    get_response = client.get(f"{API}/{draft['id']}", headers=other_headers)
    patch_response = client.patch(
        f"{API}/{draft['id']}",
        json={"description": "Hijacked"},
        headers=other_headers,
    )
    submit_response = client.post(f"{API}/{draft['id']}/submit", headers=other_headers)
    cancel_response = client.post(f"{API}/{draft['id']}/cancel", headers=other_headers)

    for response in (get_response, patch_response, submit_response, cancel_response):
        assert response.status_code == 404
        assert "Cracked screen" not in response.text

    owner_view = client.get(f"{API}/{draft['id']}", headers=owner_headers)
    assert owner_view.status_code == 200
    assert owner_view.json()["description"].startswith("Cracked screen")


def test_patch_advances_the_wizard_and_switches_device_choice(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)

    category = client.patch(
        f"{API}/{draft['id']}",
        json={"repair_category_id": str(ids.battery_id)},
        headers=headers,
    )
    assert category.status_code == 200
    assert category.json()["repair_category"]["name"] == "Battery replacement"

    details = client.patch(
        f"{API}/{draft['id']}",
        json={
            "description": "  Battery drains within two hours.  ",
            "area_id": str(ids.patan_id),
        },
        headers=headers,
    )
    assert details.status_code == 200
    assert details.json()["description"] == "Battery drains within two hours."
    assert details.json()["area"] == {
        "id": str(ids.patan_id),
        "district_id": str(ids.lalitpur_id),
        "district_name": "Lalitpur",
        "name": "Patan",
    }

    unlisted = client.patch(
        f"{API}/{draft['id']}",
        json={"custom_device_label": "  Pixel 9 Pro  "},
        headers=headers,
    )
    assert unlisted.status_code == 200
    assert unlisted.json()["device_model"] is None
    assert unlisted.json()["custom_device_label"] == "Pixel 9 Pro"

    listed = client.patch(
        f"{API}/{draft['id']}",
        json={"device_model_id": str(ids.galaxy_s24_id)},
        headers=headers,
    )
    assert listed.status_code == 200
    assert listed.json()["custom_device_label"] is None
    assert listed.json()["device_model"]["name"] == "Galaxy S24"

    empty = client.patch(f"{API}/{draft['id']}", json={}, headers=headers)
    both_devices = client.patch(
        f"{API}/{draft['id']}",
        json={
            "device_model_id": str(ids.galaxy_a15_id),
            "custom_device_label": "Pixel",
        },
        headers=headers,
    )
    clear_device = client.patch(
        f"{API}/{draft['id']}",
        json={"device_model_id": None},
        headers=headers,
    )
    unknown_field = client.patch(
        f"{API}/{draft['id']}",
        json={"client_request_id": str(uuid4())},
        headers=headers,
    )

    for response in (empty, both_devices, clear_device, unknown_field):
        assert response.status_code == 422, response.text
    assert unknown_field.json()["errors"][0]["field"] == "client_request_id"


def test_patch_can_clear_optional_draft_fields(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = complete_draft(client, headers, ids)

    cleared = client.patch(
        f"{API}/{draft['id']}",
        json={
            "repair_category_id": None,
            "description": None,
            "area_id": None,
        },
        headers=headers,
    )

    assert cleared.status_code == 200
    body = cleared.json()
    assert body["repair_category"] is None
    assert body["description"] is None
    assert body["area"] is None


def test_submit_validates_completeness_and_is_idempotent(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    incomplete = create_draft(client, headers, ids)

    rejected = client.post(f"{API}/{incomplete['id']}/submit", headers=headers)
    assert rejected.status_code == 422
    assert rejected.json()["errors"][0]["field"] == "repair_category_id"

    complete = create_draft(client, headers, ids, category=True, description=True, area=True)
    first = client.post(f"{API}/{complete['id']}/submit", headers=headers)
    second = client.post(f"{API}/{complete['id']}/submit", headers=headers)

    assert first.status_code == 200
    body = first.json()
    assert body["status"] == "submitted"
    assert body["submitted_at"] is not None
    assert second.status_code == 200
    assert datetime.fromisoformat(second.json()["submitted_at"]) == datetime.fromisoformat(
        body["submitted_at"]
    )

    submitted_at = datetime.fromisoformat(body["submitted_at"])
    expires_at = datetime.fromisoformat(body["expires_at"])
    assert expires_at - submitted_at == timedelta(days=14)

    edits = client.patch(
        f"{API}/{complete['id']}",
        json={"description": "Changed later"},
        headers=headers,
    )
    assert edits.status_code == 409


def test_cancel_is_idempotent_and_blocked_after_acceptance_or_expiry(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)

    draft = create_draft(client, headers, ids)
    cancelled = client.post(f"{API}/{draft['id']}/cancel", headers=headers)
    repeated = client.post(f"{API}/{draft['id']}/cancel", headers=headers)

    assert cancelled.status_code == 200
    assert cancelled.json()["status"] == "cancelled"
    assert cancelled.json()["cancelled_at"] is not None
    assert repeated.status_code == 200
    assert datetime.fromisoformat(repeated.json()["cancelled_at"]) == datetime.fromisoformat(
        cancelled.json()["cancelled_at"]
    )

    submitted = complete_draft(client, headers, ids)
    assert client.post(f"{API}/{submitted['id']}/submit", headers=headers).status_code == 200
    submitted_cancel = client.post(f"{API}/{submitted['id']}/cancel", headers=headers)
    assert submitted_cancel.status_code == 200
    assert submitted_cancel.json()["status"] == "cancelled"

    accepted = complete_draft(client, headers, ids)
    assert client.post(f"{API}/{accepted['id']}/submit", headers=headers).status_code == 200
    with app.state.session_factory() as session:
        row = session.get(RepairRequest, accepted["id"])
        assert row is not None
        row.status = "accepted"
        session.commit()

    accepted_cancel = client.post(f"{API}/{accepted['id']}/cancel", headers=headers)
    assert accepted_cancel.status_code == 409

    expired = complete_draft(client, headers, ids)
    assert client.post(f"{API}/{expired['id']}/submit", headers=headers).status_code == 200
    with app.state.session_factory() as session:
        row = session.get(RepairRequest, expired["id"])
        assert row is not None
        row.submitted_at = datetime.now(UTC) - timedelta(days=15)
        session.commit()

    expired_cancel = client.post(f"{API}/{expired['id']}/cancel", headers=headers)
    assert expired_cancel.status_code == 409
    fetched = client.get(f"{API}/{expired['id']}", headers=headers)
    assert fetched.json()["status"] == "expired"
    assert fetched.json()["expired_at"] is not None


def test_submitted_requests_expire_after_fourteen_days(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    request = complete_draft(client, headers, ids)
    assert client.post(f"{API}/{request['id']}/submit", headers=headers).status_code == 200

    with app.state.session_factory() as session:
        row = session.get(RepairRequest, request["id"])
        assert row is not None
        row.submitted_at = datetime.now(UTC) - timedelta(days=14, seconds=1)
        session.commit()

    fetched = client.get(f"{API}/{request['id']}", headers=headers)
    assert fetched.status_code == 200
    body = fetched.json()
    assert body["status"] == "expired"
    assert body["expired_at"] is not None

    resubmit = client.post(f"{API}/{request['id']}/submit", headers=headers)
    assert resubmit.status_code == 409


def test_request_creation_is_limited_per_user(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)

    for _ in range(5):
        create_draft(client, headers, ids)
    limited = client.post(
        API,
        json={
            "client_request_id": str(uuid4()),
            "device_model_id": str(ids.galaxy_a15_id),
        },
        headers=headers,
    )

    assert limited.status_code == 429
    assert int(limited.headers["Retry-After"]) > 0
    assert limited.json()["type"].endswith("rate-limited")
