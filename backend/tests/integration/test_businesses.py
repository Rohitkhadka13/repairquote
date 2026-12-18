import logging
from datetime import UTC, datetime, timedelta
from typing import Any
from uuid import uuid4

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import select

from app.cli import manage_business
from app.modules.businesses.models import (
    Business,
    BusinessLocation,
    BusinessMember,
    BusinessMemberRole,
    BusinessMemberStatus,
    BusinessRepairCategory,
    BusinessServiceArea,
)
from app.modules.repair_requests.models import RepairRequest
from tests.integration.business_helpers import (
    BUSINESS_API,
    SHOP_API,
    create_business,
)
from tests.integration.business_helpers import headers as auth_headers_for
from tests.integration.catalog_helpers import CatalogIds, seed_catalog
from tests.integration.repair_request_helpers import API as REQUEST_API
from tests.integration.repair_request_helpers import (
    image_bytes,
    upload_image,
)


def _seed(app: FastAPI) -> CatalogIds:
    with app.state.session_factory() as session:
        return seed_catalog(session)


def _register(
    app: FastAPI,
    register_user: Any,
    *,
    email: str,
    full_name: str = "Sita Sharma",
    phone: str | None = "+9779812345678",
) -> dict[str, Any]:
    app.state.rate_limiter.clear()
    auth: dict[str, Any] = register_user(
        email=email,
        full_name=full_name,
        phone=phone,
    )
    return auth


def _create_draft(
    client: TestClient,
    app: FastAPI,
    headers: dict[str, str],
    ids: CatalogIds,
    *,
    area_id: str,
    category_id: str,
    description: str = "Cracked screen on the top-right corner.",
) -> dict[str, Any]:
    app.state.rate_limiter.clear()
    response = client.post(
        REQUEST_API,
        json={
            "client_request_id": str(uuid4()),
            "device_model_id": str(ids.galaxy_a15_id),
            "repair_category_id": category_id,
            "description": description,
            "area_id": area_id,
        },
        headers=headers,
    )
    assert response.status_code == 201, response.text
    body: dict[str, Any] = response.json()
    return body


def _submit_request(
    client: TestClient,
    headers: dict[str, str],
    request_id: str,
) -> dict[str, Any]:
    submitted = client.post(
        f"{REQUEST_API}/{request_id}/submit",
        headers=headers,
    )
    assert submitted.status_code == 200, submitted.text
    body: dict[str, Any] = submitted.json()
    return body


def _submitted_request(
    client: TestClient,
    app: FastAPI,
    headers: dict[str, str],
    ids: CatalogIds,
    *,
    area_id: str,
    category_id: str,
    description: str = "Cracked screen on the top-right corner.",
) -> dict[str, Any]:
    draft = _create_draft(
        client,
        app,
        headers,
        ids,
        area_id=area_id,
        category_id=category_id,
        description=description,
    )
    return _submit_request(client, headers, draft["id"])


def _approve_via_cli(business_id: str, operator_email: str) -> None:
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


def test_create_business_starts_pending_with_owner_and_scope(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    response = client.post(
        BUSINESS_API,
        json={
            "name": "  Himalayan Phone Care  ",
            "description": "  Screen and battery repairs.  ",
            "phone": "9812345678",
            "area_id": str(ids.thamel_id),
            "address_line": "  Near the chowk  ",
            "landmark": "  Opposite the bank  ",
            "service_area_ids": [
                str(ids.baneshwor_id),
                str(ids.thamel_id),
                str(ids.baneshwor_id),
            ],
            "repair_category_ids": [
                str(ids.battery_id),
                str(ids.screen_id),
                str(ids.battery_id),
            ],
        },
        headers=auth_headers_for(owner),
    )
    assert response.status_code == 201, response.text
    body = response.json()
    assert body["name"] == "Himalayan Phone Care"
    assert body["description"] == "Screen and battery repairs."
    assert body["phone"] == "+9779812345678"
    assert body["status"] == "pending"
    assert body["approved_at"] is None
    assert body["location"]["is_primary"] is True
    assert body["location"]["area"] == {
        "id": str(ids.thamel_id),
        "district_id": str(ids.kathmandu_id),
        "district_name": "Kathmandu",
        "name": "Thamel",
    }
    assert body["location"]["address_line"] == "Near the chowk"
    assert body["location"]["landmark"] == "Opposite the bank"
    assert {item["id"] for item in body["service_areas"]} == {
        str(ids.thamel_id),
        str(ids.baneshwor_id),
    }
    assert {item["id"] for item in body["repair_categories"]} == {
        str(ids.battery_id),
        str(ids.screen_id),
    }
    assert "created_by_user_id" not in body
    assert "members" not in body

    with app.state.session_factory() as session:
        business = session.get(Business, body["id"])
        assert business is not None
        assert business.status == "pending"
        assert str(business.created_by_user_id) == owner["user"]["id"]
        members = session.scalars(
            select(BusinessMember).where(BusinessMember.business_id == business.id)
        ).all()
        assert len(members) == 1
        assert members[0].role == BusinessMemberRole.owner.value
        assert members[0].status == BusinessMemberStatus.active.value
        locations = session.scalars(
            select(BusinessLocation).where(BusinessLocation.business_id == business.id)
        ).all()
        assert len(locations) == 1
        assert locations[0].is_primary is True
        assert session.scalars(
            select(BusinessServiceArea).where(BusinessServiceArea.business_id == business.id)
        ).all()
        assert (
            len(
                session.scalars(
                    select(BusinessRepairCategory).where(
                        BusinessRepairCategory.business_id == business.id
                    )
                ).all()
            )
            == 2
        )

    fetched = client.get(f"{SHOP_API}/business", headers=auth_headers_for(owner))
    assert fetched.status_code == 200
    assert fetched.json()["id"] == body["id"]

    me = client.get("/api/v1/auth/me", headers=auth_headers_for(owner))
    assert me.status_code == 200
    assert me.json()["shop"] == {
        "id": body["id"],
        "name": "Himalayan Phone Care",
        "status": "pending",
    }

    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_me = client.get("/api/v1/auth/me", headers=auth_headers_for(consumer))
    assert consumer_me.status_code == 200
    assert consumer_me.json()["shop"] is None

    inbox = client.get(f"{SHOP_API}/repair-requests", headers=auth_headers_for(owner))
    assert inbox.status_code == 403
    assert inbox.json()["detail"] == "Your shop is awaiting approval."


def test_create_business_validation_and_duplicate_owner(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    headers = auth_headers_for(owner)
    base_payload: dict[str, object] = {
        "name": "Himalaya Repairs",
        "phone": "9812345678",
        "area_id": str(ids.thamel_id),
        "service_area_ids": [str(ids.baneshwor_id)],
        "repair_category_ids": [str(ids.screen_id)],
    }

    unauthenticated = client.post(BUSINESS_API, json=base_payload)
    assert unauthenticated.status_code == 401

    def post(overrides: dict[str, object]) -> Any:
        payload = {**base_payload, **overrides}
        return client.post(BUSINESS_API, json=payload, headers=headers)

    cases: list[tuple[dict[str, object], str]] = [
        ({"name": "   "}, "name"),
        ({"name": "x" * 121}, "name"),
        ({"description": "   "}, "description"),
        ({"phone": "not-a-phone"}, "phone"),
        ({"area_id": str(ids.inactive_area_id)}, "area_id"),
        ({"service_area_ids": [str(ids.inactive_area_id)]}, "service_area_ids"),
        ({"repair_category_ids": [str(ids.inactive_category_id)]}, "repair_category_ids"),
        ({"status": "active"}, "status"),
    ]
    for overrides, field in cases:
        response = post(overrides)
        assert response.status_code == 422, (overrides, response.text)
        assert response.json()["errors"][0]["field"] == field

    missing_area = client.post(
        BUSINESS_API,
        json={
            "name": "Himalaya Repairs",
            "phone": "9812345678",
        },
        headers=headers,
    )
    assert missing_area.status_code == 422

    created = post({})
    assert created.status_code == 201, created.text
    body = created.json()
    assert {item["id"] for item in body["service_areas"]} == {
        str(ids.thamel_id),
        str(ids.baneshwor_id),
    }

    duplicate = post({"name": "Second Shop"})
    assert duplicate.status_code == 409
    assert duplicate.json()["detail"] == "You already have a shop profile."

    other = _register(app, register_user, email="other@example.com")
    other_created = client.post(
        BUSINESS_API,
        json={**base_payload, "name": "Other Repairs"},
        headers=auth_headers_for(other),
    )
    assert other_created.status_code == 201


def test_shop_profile_updates_are_owner_scoped_and_status_is_immutable(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    headers = auth_headers_for(owner)
    create_business(client, headers, ids)
    other = _register(app, register_user, email="other@example.com")
    other_headers = auth_headers_for(other)
    other_business = create_business(
        client,
        other_headers,
        ids,
        name="Other Repairs",
    )

    patched = client.patch(
        f"{SHOP_API}/business",
        json={
            "name": "  Himalaya Mobile Care  ",
            "description": None,
            "phone": "9800000000",
            "area_id": str(ids.patan_id),
            "address_line": "  Patan Durbar Square  ",
            "landmark": None,
        },
        headers=headers,
    )
    assert patched.status_code == 200, patched.text
    body = patched.json()
    assert body["name"] == "Himalaya Mobile Care"
    assert body["description"] is None
    assert body["phone"] == "+9779800000000"
    assert body["status"] == "pending"
    assert body["location"]["area"]["id"] == str(ids.patan_id)
    assert body["location"]["address_line"] == "Patan Durbar Square"
    assert body["location"]["landmark"] is None
    assert {item["id"] for item in body["service_areas"]} == {
        str(ids.thamel_id),
        str(ids.baneshwor_id),
        str(ids.patan_id),
    }

    immutable_status = client.patch(
        f"{SHOP_API}/business",
        json={"status": "active"},
        headers=headers,
    )
    assert immutable_status.status_code == 422
    assert immutable_status.json()["errors"][0]["field"] == "status"

    empty_patch = client.patch(f"{SHOP_API}/business", json={}, headers=headers)
    assert empty_patch.status_code == 422
    null_name = client.patch(f"{SHOP_API}/business", json={"name": None}, headers=headers)
    assert null_name.status_code == 422

    categories = client.put(
        f"{SHOP_API}/business/categories",
        json={
            "repair_category_ids": [
                str(ids.battery_id),
                str(ids.screen_id),
                str(ids.battery_id),
            ]
        },
        headers=headers,
    )
    assert categories.status_code == 200, categories.text
    assert {item["id"] for item in categories.json()["repair_categories"]} == {
        str(ids.battery_id),
        str(ids.screen_id),
    }
    invalid_category = client.put(
        f"{SHOP_API}/business/categories",
        json={"repair_category_ids": [str(ids.inactive_category_id)]},
        headers=headers,
    )
    assert invalid_category.status_code == 422
    assert invalid_category.json()["errors"][0]["field"] == "repair_category_ids"

    areas = client.put(
        f"{SHOP_API}/business/service-areas",
        json={"service_area_ids": [str(ids.patan_id), str(ids.baneshwor_id)]},
        headers=headers,
    )
    assert areas.status_code == 200, areas.text
    assert {item["id"] for item in areas.json()["service_areas"]} == {
        str(ids.patan_id),
        str(ids.baneshwor_id),
    }
    missing_primary = client.put(
        f"{SHOP_API}/business/service-areas",
        json={"service_area_ids": [str(ids.baneshwor_id)]},
        headers=headers,
    )
    assert missing_primary.status_code == 422
    assert missing_primary.json()["errors"][0]["code"] == "primary-area-required"
    inactive_area = client.put(
        f"{SHOP_API}/business/service-areas",
        json={"service_area_ids": [str(ids.patan_id), str(ids.inactive_area_id)]},
        headers=headers,
    )
    assert inactive_area.status_code == 422
    assert inactive_area.json()["errors"][0]["field"] == "service_area_ids"

    other_fetched = client.get(f"{SHOP_API}/business", headers=other_headers)
    assert other_fetched.status_code == 200
    assert other_fetched.json()["id"] == other_business["id"]
    assert other_fetched.json()["name"] == "Other Repairs"
    assert other_fetched.json()["status"] == "pending"
    first_after = client.get(f"{SHOP_API}/business", headers=headers)
    assert first_after.json()["name"] == "Himalaya Mobile Care"

    consumer = _register(app, register_user, email="consumer@example.com")
    assert client.get(f"{SHOP_API}/business", headers=auth_headers_for(consumer)).status_code == 404
    assert (
        client.patch(
            f"{SHOP_API}/business",
            json={"name": "Nope"},
            headers=auth_headers_for(consumer),
        ).status_code
        == 404
    )


def test_cli_approval_and_suspension_control_inbox_access(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    caplog: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    headers = auth_headers_for(owner)
    business = create_business(client, headers, ids)
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = auth_headers_for(consumer)
    draft = _create_draft(
        client,
        app,
        consumer_headers,
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.screen_id),
    )
    image = upload_image(
        client,
        consumer_headers,
        draft["id"],
        image_bytes(),
    )
    assert image.status_code == 201, image.text
    image_url = image.json()["url"]
    request = _submit_request(client, consumer_headers, draft["id"])

    pending_detail = client.get(
        f"{SHOP_API}/repair-requests/{request['id']}",
        headers=headers,
    )
    assert pending_detail.status_code == 403
    pending_image = client.get(image_url, headers=headers)
    assert pending_image.status_code == 404

    operator = _register(app, register_user, email="operator@example.com")
    assert operator["user"]["email"] == "operator@example.com"
    assert manage_business.main(["promote-admin", "operator@example.com"]) == 0

    non_admin = _register(app, register_user, email="not-admin@example.com")
    assert non_admin["user"]["email"] == "not-admin@example.com"
    rejected = manage_business.main(
        [
            "approve",
            business["id"],
            "--operator-email",
            "not-admin@example.com",
        ]
    )
    assert rejected == 1
    still_pending = client.get(f"{SHOP_API}/business", headers=headers)
    assert still_pending.json()["status"] == "pending"

    with caplog.at_level(logging.INFO, logger="app.modules.businesses.service"):
        _approve_via_cli(business["id"], "operator@example.com")
    events = [
        record for record in caplog.records if record.getMessage() == "business_status_changed"
    ]
    assert len(events) == 1
    event = events[0]
    assert event.business_id == business["id"]
    assert event.user_id == operator["user"]["id"]
    assert event.previous_status == "pending"
    assert event.new_status == "active"

    active = client.get(f"{SHOP_API}/business", headers=headers)
    assert active.status_code == 200
    assert active.json()["status"] == "active"
    assert active.json()["approved_at"] is not None
    me = client.get("/api/v1/auth/me", headers=headers)
    assert me.json()["shop"]["status"] == "active"

    inbox = client.get(f"{SHOP_API}/repair-requests", headers=headers)
    assert inbox.status_code == 200
    assert inbox.json()["total"] == 1
    assert inbox.json()["items"][0]["id"] == request["id"]
    detail = client.get(f"{SHOP_API}/repair-requests/{request['id']}", headers=headers)
    assert detail.status_code == 200
    eligible_image = client.get(image_url, headers=headers)
    assert eligible_image.status_code == 200
    assert eligible_image.headers["content-type"] == "image/jpeg"
    assert eligible_image.headers["cache-control"] == "private, no-store"

    assert (
        manage_business.main(
            [
                "suspend",
                business["id"],
                "--operator-email",
                "operator@example.com",
                "--reason",
                "Pending document review",
            ]
        )
        == 0
    )
    assert client.get(f"{SHOP_API}/business", headers=headers).json()["status"] == "suspended"
    assert client.get(f"{SHOP_API}/repair-requests", headers=headers).status_code == 403
    assert (
        client.get(
            f"{SHOP_API}/repair-requests/{request['id']}",
            headers=headers,
        ).status_code
        == 403
    )
    assert client.get(image_url, headers=headers).status_code == 404
    assert client.get(image_url, headers=auth_headers_for(consumer)).status_code == 200

    assert (
        manage_business.main(
            [
                "close",
                business["id"],
                "--operator-email",
                "operator@example.com",
                "--reason",
                "Owner requested closure",
            ]
        )
        == 0
    )
    assert client.get(f"{SHOP_API}/business", headers=headers).json()["status"] == "closed"
    assert client.get(f"{SHOP_API}/repair-requests", headers=headers).status_code == 403
    closed_edit = client.patch(
        f"{SHOP_API}/business",
        json={"name": "Cannot edit"},
        headers=headers,
    )
    assert closed_edit.status_code == 409
    cannot_reapprove = manage_business.main(
        [
            "approve",
            business["id"],
            "--operator-email",
            "operator@example.com",
        ]
    )
    assert cannot_reapprove == 1


def test_inbox_and_detail_only_expose_eligible_open_requests(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    owner_headers = auth_headers_for(owner)
    business = create_business(client, owner_headers, ids)
    _register(app, register_user, email="operator@example.com")
    assert manage_business.main(["promote-admin", "operator@example.com"]) == 0
    _approve_via_cli(business["id"], "operator@example.com")

    eligible_consumer = _register(
        app,
        register_user,
        email="eligible@example.com",
        full_name="Asha Eligible",
        phone="+9779801111111",
    )
    eligible_headers = auth_headers_for(eligible_consumer)
    eligible_draft = _create_draft(
        client,
        app,
        eligible_headers,
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.screen_id),
        description="Phone screen cracked.",
    )
    image = upload_image(
        client,
        eligible_headers,
        eligible_draft["id"],
        image_bytes(),
    )
    assert image.status_code == 201, image.text
    eligible = _submit_request(client, eligible_headers, eligible_draft["id"])

    other_area_consumer = _register(app, register_user, email="other-area@example.com")
    other_category_consumer = _register(app, register_user, email="other-category@example.com")
    draft_consumer = _register(app, register_user, email="draft@example.com")
    cancelled_consumer = _register(app, register_user, email="cancelled@example.com")
    expired_consumer = _register(app, register_user, email="expired@example.com")

    other_area = _submitted_request(
        client,
        app,
        auth_headers_for(other_area_consumer),
        ids,
        area_id=str(ids.patan_id),
        category_id=str(ids.screen_id),
    )
    other_category = _submitted_request(
        client,
        app,
        auth_headers_for(other_category_consumer),
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.battery_id),
    )
    app.state.rate_limiter.clear()
    draft_response = client.post(
        REQUEST_API,
        json={
            "client_request_id": str(uuid4()),
            "device_model_id": str(ids.galaxy_a15_id),
            "repair_category_id": str(ids.screen_id),
            "description": "Still a draft.",
            "area_id": str(ids.thamel_id),
        },
        headers=auth_headers_for(draft_consumer),
    )
    assert draft_response.status_code == 201
    cancelled = _submitted_request(
        client,
        app,
        auth_headers_for(cancelled_consumer),
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.screen_id),
    )
    assert (
        client.post(
            f"{REQUEST_API}/{cancelled['id']}/cancel",
            headers=auth_headers_for(cancelled_consumer),
        ).status_code
        == 200
    )
    expired = _submitted_request(
        client,
        app,
        auth_headers_for(expired_consumer),
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.screen_id),
    )
    with app.state.session_factory() as session:
        expired_row = session.get(RepairRequest, expired["id"])
        assert expired_row is not None
        expired_row.submitted_at = datetime.now(UTC) - timedelta(days=15)
        session.commit()

    own_request = _submitted_request(
        client,
        app,
        owner_headers,
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.screen_id),
        description="Owner's own consumer request.",
    )

    other_area_eligible_consumer = _register(app, register_user, email="baneshwor@example.com")
    baneshwor = _submitted_request(
        client,
        app,
        auth_headers_for(other_area_eligible_consumer),
        ids,
        area_id=str(ids.baneshwor_id),
        category_id=str(ids.screen_id),
        description="Battery issue in Baneshwor.",
    )

    inbox = client.get(f"{SHOP_API}/repair-requests", headers=owner_headers)
    assert inbox.status_code == 200, inbox.text
    body = inbox.json()
    assert body["total"] == 2
    assert {item["id"] for item in body["items"]} == {eligible["id"], baneshwor["id"]}
    assert body["limit"] == 20
    assert body["offset"] == 0
    serialized = inbox.text
    for forbidden in (
        "eligible@example.com",
        "Asha Eligible",
        "+9779801111111",
        "consumer_user_id",
        "client_request_id",
        "consumer_user",
    ):
        assert forbidden not in serialized

    paginated = client.get(f"{SHOP_API}/repair-requests?limit=1&offset=1", headers=owner_headers)
    assert paginated.status_code == 200
    assert paginated.json()["total"] == 2
    assert len(paginated.json()["items"]) == 1

    detail = client.get(f"{SHOP_API}/repair-requests/{eligible['id']}", headers=owner_headers)
    assert detail.status_code == 200, detail.text
    detail_body = detail.json()
    assert detail_body["id"] == eligible["id"]
    assert detail_body["status"] == "submitted"
    assert detail_body["device_model"]["name"] == "Galaxy A15"
    assert detail_body["repair_category"]["name"] == "Screen replacement"
    assert detail_body["area"]["name"] == "Thamel"
    assert detail_body["description"] == "Phone screen cracked."
    assert detail_body["image_count"] == 1
    assert detail_body["images"][0]["url"] == image.json()["url"]
    assert detail_body["submitted_at"] is not None
    assert detail_body["expires_at"] is not None
    assert "eligible@example.com" not in detail.text
    assert "Asha Eligible" not in detail.text
    assert "consumer_user_id" not in detail.text
    assert "client_request_id" not in detail.text

    for unavailable in (
        other_area["id"],
        other_category["id"],
        draft_response.json()["id"],
        cancelled["id"],
        expired["id"],
        own_request["id"],
    ):
        hidden = client.get(
            f"{SHOP_API}/repair-requests/{unavailable}",
            headers=owner_headers,
        )
        assert hidden.status_code == 404, (unavailable, hidden.text)

    with app.state.session_factory() as session:
        expired_row = session.get(RepairRequest, expired["id"])
        assert expired_row is not None
        assert expired_row.status == "expired"
        assert expired_row.expired_at is not None

    owner_request = client.get(
        f"{REQUEST_API}/{own_request['id']}",
        headers=owner_headers,
    )
    assert owner_request.status_code == 200
    assert owner_request.json()["status"] == "submitted"


def test_ineligible_or_other_users_receive_not_found_for_shop_images(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    owner_headers = auth_headers_for(owner)
    business = create_business(client, owner_headers, ids)
    _register(app, register_user, email="operator@example.com")
    assert manage_business.main(["promote-admin", "operator@example.com"]) == 0
    _approve_via_cli(business["id"], "operator@example.com")

    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = auth_headers_for(consumer)
    draft = _create_draft(
        client,
        app,
        consumer_headers,
        ids,
        area_id=str(ids.thamel_id),
        category_id=str(ids.screen_id),
    )
    uploaded = upload_image(
        client,
        consumer_headers,
        draft["id"],
        image_bytes(),
    )
    assert uploaded.status_code == 201
    image_url = uploaded.json()["url"]
    request = _submit_request(client, consumer_headers, draft["id"])

    other_shop_owner = _register(app, register_user, email="other-shop@example.com")
    other_shop_headers = auth_headers_for(other_shop_owner)
    other_business = create_business(
        client,
        other_shop_headers,
        ids,
        name="Patan Repairs",
        service_area_ids=[str(ids.patan_id)],
        area_id=str(ids.patan_id),
        repair_category_ids=[str(ids.screen_id)],
    )
    _approve_via_cli(other_business["id"], "operator@example.com")

    assert client.get(image_url, headers=owner_headers).status_code == 200
    assert client.get(image_url, headers=other_shop_headers).status_code == 404
    assert (
        client.get(
            f"{SHOP_API}/repair-requests/{request['id']}",
            headers=other_shop_headers,
        ).status_code
        == 404
    )

    stranger = _register(app, register_user, email="stranger@example.com")
    assert client.get(image_url, headers=auth_headers_for(stranger)).status_code == 404
    assert client.get(image_url).status_code == 401


def test_cli_requires_reason_and_reports_list(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    capsys: Any,
) -> None:
    ids = _seed(app)
    owner = _register(app, register_user, email="shop@example.com")
    headers = auth_headers_for(owner)
    business = create_business(client, headers, ids)
    _register(app, register_user, email="operator@example.com")
    assert manage_business.main(["promote-admin", "operator@example.com"]) == 0
    capsys.readouterr()

    assert (
        manage_business.main(
            [
                "approve",
                business["id"],
                "--operator-email",
                "operator@example.com",
            ]
        )
        == 0
    )
    capsys.readouterr()
    assert manage_business.main(["list", "--status", "active"]) == 0
    listed = capsys.readouterr().out
    assert business["id"] in listed
    assert "active" in listed
    assert "Himalaya Repairs" in listed

    with pytest.raises(SystemExit) as missing_reason:
        manage_business.main(
            [
                "suspend",
                business["id"],
                "--operator-email",
                "operator@example.com",
            ]
        )
    assert missing_reason.value.code == 2
    assert "the following arguments are required: --reason" in capsys.readouterr().err
    empty_reason = manage_business.main(
        [
            "suspend",
            business["id"],
            "--operator-email",
            "operator@example.com",
            "--reason",
            "   ",
        ]
    )
    assert empty_reason == 1
    assert client.get(f"{SHOP_API}/business", headers=headers).json()["status"] == "active"

    unknown_operator = manage_business.main(
        [
            "approve",
            business["id"],
            "--operator-email",
            "missing@example.com",
        ]
    )
    assert unknown_operator == 2

    unknown_business = manage_business.main(
        [
            "approve",
            str(uuid4()),
            "--operator-email",
            "operator@example.com",
        ]
    )
    assert unknown_business == 1

    assert manage_business.main(["demote-admin", "operator@example.com"]) == 0
