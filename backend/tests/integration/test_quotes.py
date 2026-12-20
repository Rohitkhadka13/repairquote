from datetime import UTC, datetime, timedelta
from typing import Any
from uuid import UUID

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError

from app.cli import expire_quotes
from app.modules.notifications.models import Notification
from app.modules.quotes.models import Quote, QuoteStatusHistory
from app.modules.repair_requests.models import (
    RepairRequest,
    RepairRequestStatusHistory,
)
from tests.integration.business_helpers import SHOP_API
from tests.integration.catalog_helpers import CatalogIds, seed_catalog
from tests.integration.quote_helpers import (
    QUOTES_API,
    accept_quote,
    create_approved_shop,
    create_submitted_request,
    decline_quote,
    get_notifications,
    notification_types,
    promote_operator,
    quote_payload,
    revise_quote,
    set_business_status_cli,
    set_quote_expired,
    set_request_submitted_at,
    submit_quote,
)
from tests.integration.repair_request_helpers import API as REQUEST_API


def _seed(app: FastAPI) -> CatalogIds:
    with app.state.session_factory() as session:
        return seed_catalog(session)


def _register(
    app: FastAPI,
    register: Any,
    *,
    email: str,
    full_name: str = "Sita Sharma",
    phone: str | None = "+9779812345678",
) -> dict[str, Any]:
    app.state.rate_limiter.clear()
    result: dict[str, Any] = register(email=email, full_name=full_name, phone=phone)
    return result


def _headers(auth: dict[str, Any]) -> dict[str, str]:
    return {"Authorization": f"Bearer {auth['access_token']}"}


def test_quote_submission_validation_privacy_and_notifications(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, business, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(
        app,
        register_user,
        email="consumer@example.com",
        full_name="Asha Consumer",
        phone="+9779811112222",
    )
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)

    response = submit_quote(client, shop_headers, request["id"])
    assert response.status_code == 201, response.text
    assert response.headers["Location"] == f"/api/v1/shop/quotes/{response.json()['id']}"
    body = response.json()
    quote_id = body["id"]
    assert body["repair_request_id"] == request["id"]
    assert body["status"] == "submitted"
    assert body["revision_no"] == 1
    assert body["supersedes_quote"] is None
    assert body["revision_reason"] is None
    assert body["labour_cost_npr"] == 1500
    assert body["parts_cost_npr"] == 8000
    assert body["total_cost_npr"] == 9500
    assert body["part_quality"] == "aftermarket"
    assert body["estimated_days_min"] == 1
    assert body["estimated_days_max"] == 2
    assert body["warranty_days"] == 30
    assert body["customer_contact"] is None
    assert body["request"]["id"] == request["id"]
    assert body["request"]["status"] == "submitted"
    assert body["request"]["area"]["name"] == "Thamel"
    assert "description" not in body["request"]
    assert "images" not in body["request"]
    serialized = response.text
    for forbidden in (
        "consumer@example.com",
        "Asha Consumer",
        "+9779811112222",
        "Cracked screen on the top-right corner",
        "consumer_user_id",
        "client_request_id",
    ):
        assert forbidden not in serialized

    duplicate = submit_quote(client, shop_headers, request["id"])
    assert duplicate.status_code == 409
    assert duplicate.json()["type"].endswith(":conflict")

    customer_list = client.get(
        f"{REQUEST_API}/{request['id']}/quotes",
        headers=consumer_headers,
    )
    assert customer_list.status_code == 200, customer_list.text
    listed = customer_list.json()
    assert listed["total"] == 1
    item = listed["items"][0]
    assert item["id"] == quote_id
    assert item["request_status"] == "submitted"
    assert item["business"] == {
        "id": business["id"],
        "name": "Himalaya Repairs",
        "phone": "+9779812345678",
        "primary_area": {
            "id": str(ids.thamel_id),
            "district_id": str(ids.kathmandu_id),
            "district_name": "Kathmandu",
            "name": "Thamel",
        },
    }
    assert item["viewed_at"] is None
    assert "customer_contact" not in item
    assert "request" not in item

    history = client.get(
        f"{SHOP_API}/quotes/{quote_id}/history",
        headers=shop_headers,
    )
    assert history.status_code == 200, history.text
    entries = history.json()["items"]
    assert len(entries) == 1
    assert entries[0]["from_status"] is None
    assert entries[0]["to_status"] == "submitted"
    assert entries[0]["actor"] == "shop"
    assert entries[0]["reason"] is None
    assert "actor_user_id" not in entries[0]

    notifications = get_notifications(client, consumer_headers)
    assert notifications["total"] == 1
    assert notifications["unread_count"] == 1
    notification = notifications["items"][0]
    assert notification["type"] == "quote_submitted"
    assert notification["data"] == {
        "request_id": request["id"],
        "quote_id": quote_id,
        "total_cost_npr": 9500,
    }
    assert notification["read_at"] is None
    assert "Asha Consumer" not in str(notification)
    assert "consumer@example.com" not in str(notification)

    shop_notifications = get_notifications(client, shop_headers)
    assert shop_notifications["total"] == 0

    # Schema validation rejects client totals, bad durations/expiry, and extras.
    app.state.rate_limiter.clear()
    invalid_payloads: list[dict[str, Any]] = [
        {**quote_payload(), "total_cost_npr": 1},
        quote_payload(estimated_days_min=3, estimated_days_max=2),
        quote_payload(estimated_days_min=0),
        quote_payload(expires_in_days=31),
        quote_payload(part_quality="premium"),
        quote_payload(labour_cost_npr=-1),
        quote_payload(warranty_days=-1),
        quote_payload(warranty_text="   "),
        quote_payload(conditions="   "),
        {**quote_payload(), "status": "accepted"},
    ]
    for payload in invalid_payloads:
        app.state.rate_limiter.clear()
        invalid = client.post(
            f"{SHOP_API}/repair-requests/{request['id']}/quotes",
            json=payload,
            headers=shop_headers,
        )
        assert invalid.status_code == 422, (payload, invalid.text)
        assert invalid.headers["content-type"].startswith("application/problem+json")

    # Ineligible area shop receives 404 and cannot see the request.
    _, _, other_shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="patan-shop@example.com",
        name="Patan Repairs",
        area_id=str(ids.patan_id),
        service_area_ids=[str(ids.patan_id)],
        repair_category_ids=[str(ids.screen_id)],
    )
    assert submit_quote(client, other_shop_headers, request["id"]).status_code == 404
    assert (
        client.get(
            f"{SHOP_API}/repair-requests/{request['id']}",
            headers=other_shop_headers,
        ).status_code
        == 404
    )

    # A business member's own request is excluded from its quoting eligibility.
    app.state.rate_limiter.clear()
    own_shop_auth, _, own_shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="owner-shop-user@example.com",
        name="Owner Shop",
    )
    own_request = create_submitted_request(client, app, _headers(own_shop_auth), ids)
    assert submit_quote(client, own_shop_headers, own_request["id"]).status_code == 404
    assert submit_quote(client, other_shop_headers, own_request["id"]).status_code == 404


def test_quote_detail_viewed_timestamp_roles_and_public_business_profile(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, business, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(
        app,
        register_user,
        email="consumer@example.com",
        full_name="Asha Consumer",
        phone="+9779811112222",
    )
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)
    quote = submit_quote(client, shop_headers, request["id"]).json()
    quote_id = quote["id"]

    # Shop reads do not set viewed_at (customer views do).
    shop_view = client.get(f"{QUOTES_API}/{quote_id}", headers=shop_headers)
    assert shop_view.status_code == 200, shop_view.text
    shop_body = shop_view.json()
    assert shop_body["status"] == "submitted"
    assert shop_body["viewed_at"] is None
    assert "business" not in shop_body
    assert "request_status" not in shop_body
    assert shop_body["request"]["id"] == request["id"]
    assert "description" not in shop_body["request"]

    # Customer listing keeps viewed_at null until quote detail is opened.
    listed = client.get(
        f"{REQUEST_API}/{request['id']}/quotes",
        headers=consumer_headers,
    )
    assert listed.status_code == 200
    assert listed.json()["items"][0]["viewed_at"] is None

    customer_view = client.get(f"{QUOTES_API}/{quote_id}", headers=consumer_headers)
    assert customer_view.status_code == 200, customer_view.text
    customer_body = customer_view.json()
    assert customer_body["viewed_at"] is not None
    assert customer_body["request_status"] == "submitted"
    assert customer_body["business"]["name"] == "Himalaya Repairs"
    assert "request" not in customer_body
    assert "customer_contact" not in customer_body

    second_view = client.get(f"{QUOTES_API}/{quote_id}", headers=consumer_headers)
    assert second_view.json()["viewed_at"] == customer_body["viewed_at"]

    other_consumer = _register(
        app,
        register_user,
        email="other@example.com",
    )
    other_headers = _headers(other_consumer)
    other_shop_auth, other_business, other_shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="other-shop@example.com",
        name="Other Repairs",
    )

    for headers in (other_headers, other_shop_headers):
        assert client.get(f"{QUOTES_API}/{quote_id}", headers=headers).status_code == 404
        assert client.get(f"{QUOTES_API}/{quote_id}/history", headers=headers).status_code == 404
        assert (
            client.get(f"/api/v1/businesses/{business['id']}", headers=headers).status_code == 404
        )
    assert (
        client.get(
            f"{SHOP_API}/quotes/{quote_id}",
            headers=other_shop_headers,
        ).status_code
        == 404
    )
    assert (
        client.post(
            f"{SHOP_API}/quotes/{quote_id}/withdraw",
            headers=other_shop_headers,
        ).status_code
        == 404
    )
    assert (
        client.post(
            f"{QUOTES_API}/{quote_id}/accept",
            json={"share_phone": False},
            headers=other_headers,
        ).status_code
        == 404
    )
    assert (
        client.post(
            f"{SHOP_API}/quotes/{quote_id}/withdraw",
            headers=other_shop_headers,
        ).status_code
        == 404
    )

    # Owning shop cannot exercise customer-only accept/decline capability.
    assert (
        client.post(
            f"{QUOTES_API}/{quote_id}/accept",
            json={"share_phone": False},
            headers=shop_headers,
        ).status_code
        == 403
    )
    assert (
        client.post(
            f"{QUOTES_API}/{quote_id}/decline",
            json={},
            headers=shop_headers,
        ).status_code
        == 403
    )

    customer_history = client.get(
        f"{QUOTES_API}/{quote_id}/history",
        headers=consumer_headers,
    )
    assert customer_history.status_code == 200
    assert customer_history.json()["items"][0]["actor"] == "shop"

    # Public-safe business profile requires a quote relationship.
    profile = client.get(
        f"/api/v1/businesses/{business['id']}",
        headers=consumer_headers,
    )
    assert profile.status_code == 200, profile.text
    profile_body = profile.json()
    assert profile_body["id"] == business["id"]
    assert profile_body["name"] == "Himalaya Repairs"
    assert profile_body["phone"] == "+9779812345678"
    assert profile_body["primary_area"]["name"] == "Thamel"
    assert {row["id"] for row in profile_body["service_areas"]} == {
        str(ids.thamel_id),
        str(ids.baneshwor_id),
    }
    assert {row["id"] for row in profile_body["repair_categories"]} == {str(ids.screen_id)}
    assert profile_body["created_at"] is not None
    for forbidden in (
        "status",
        "address_line",
        "landmark",
        "approved_at",
        "approved_by_user_id",
        "created_by_user_id",
        "members",
        "location",
    ):
        assert forbidden not in profile_body

    # Suspended shop loses access to shop views and history capability.
    set_business_status_cli(
        business["id"],
        "suspend",
        reason="Reviewing documents",
    )
    assert client.get(f"{SHOP_API}/quotes/{quote_id}", headers=shop_headers).status_code == 403
    assert (
        client.get(f"{SHOP_API}/quotes/{quote_id}/history", headers=shop_headers).status_code == 403
    )
    assert client.get(f"{QUOTES_API}/{quote_id}/history", headers=shop_headers).status_code == 403
    assert client.get(f"{QUOTES_API}/{quote_id}", headers=shop_headers).status_code == 404
    assert client.get(f"{QUOTES_API}/{quote_id}", headers=consumer_headers).status_code == 200


def test_acceptance_closes_other_quotes_and_revokes_access(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_a_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop-a@example.com",
        name="Shop A",
    )
    _, _, shop_b_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop-b@example.com",
        name="Shop B",
    )
    consumer = _register(
        app,
        register_user,
        email="consumer@example.com",
        full_name="Asha Consumer",
        phone="+9779811112222",
    )
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids, image=True)
    image_url = client.get(
        f"{REQUEST_API}/{request['id']}",
        headers=consumer_headers,
    ).json()["images"][0]["url"]

    quote_a = submit_quote(client, shop_a_headers, request["id"]).json()
    quote_b = submit_quote(
        client,
        shop_b_headers,
        request["id"],
        labour_cost_npr=1700,
        parts_cost_npr=8300,
    ).json()
    assert quote_a["id"] != quote_b["id"]

    accepted = accept_quote(client, consumer_headers, quote_a["id"], share_phone=False)
    assert accepted.status_code == 200, accepted.text
    accepted_body = accepted.json()
    assert accepted_body["status"] == "accepted"
    assert accepted_body["request_status"] == "accepted"
    assert accepted_body["share_phone"] is False
    assert accepted_body["contact_share_consent_at"] is None
    assert accepted_body["accepted_at"] is not None

    # Repeated accept by the owner is idempotent and does not change consent.
    repeated = accept_quote(client, consumer_headers, quote_a["id"], share_phone=True)
    assert repeated.status_code == 200, repeated.text
    assert repeated.json()["status"] == "accepted"
    assert repeated.json()["share_phone"] is False
    assert repeated.json()["contact_share_consent_at"] is None

    request_detail = client.get(f"{REQUEST_API}/{request['id']}", headers=consumer_headers)
    assert request_detail.status_code == 200
    assert request_detail.json()["status"] == "accepted"

    shop_a_quote = client.get(f"{QUOTES_API}/{quote_a['id']}", headers=shop_a_headers)
    assert shop_a_quote.status_code == 200
    shop_a_body = shop_a_quote.json()
    assert shop_a_body["status"] == "accepted"
    assert shop_a_body["customer_contact"] is None
    for forbidden in (
        "Asha Consumer",
        "consumer@example.com",
        "+9779811112222",
        "consumer_user_id",
    ):
        assert forbidden not in shop_a_quote.text

    # Selected shop retains request, detail, and image access after closure.
    selected_detail = client.get(
        f"{SHOP_API}/repair-requests/{request['id']}",
        headers=shop_a_headers,
    )
    assert selected_detail.status_code == 200, selected_detail.text
    assert selected_detail.json()["status"] == "accepted"
    assert "Asha Consumer" not in selected_detail.text
    assert client.get(image_url, headers=shop_a_headers).status_code == 200
    assert client.get(image_url, headers=consumer_headers).status_code == 200

    # Non-selected shop loses request/detail/image access and gets a safe close notice.
    assert (
        client.get(
            f"{SHOP_API}/repair-requests/{request['id']}",
            headers=shop_b_headers,
        ).status_code
        == 404
    )
    assert client.get(image_url, headers=shop_b_headers).status_code == 404
    shop_b_quote = client.get(f"{SHOP_API}/quotes/{quote_b['id']}", headers=shop_b_headers)
    assert shop_b_quote.status_code == 200
    assert shop_b_quote.json()["status"] == "closed"
    assert shop_b_quote.json()["customer_contact"] is None
    shop_b_history = client.get(
        f"{SHOP_API}/quotes/{quote_b['id']}/history",
        headers=shop_b_headers,
    )
    assert shop_b_history.status_code == 200
    entries = shop_b_history.json()["items"]
    assert entries[-1]["from_status"] == "submitted"
    assert entries[-1]["to_status"] == "closed"
    assert entries[-1]["actor"] == "system"

    type_counts = notification_types(client, shop_b_headers)
    assert type_counts == ["quote_declined"]
    b_notice = get_notifications(client, shop_b_headers)["items"][0]
    assert b_notice["title"] == "Estimate not selected"
    assert b_notice["data"] == {
        "request_id": request["id"],
        "quote_id": quote_b["id"],
    }
    assert quote_a["id"] not in str(b_notice)
    assert "Shop A" not in str(b_notice)

    assert notification_types(client, shop_a_headers) == ["quote_accepted"]
    a_notice = get_notifications(client, shop_a_headers)["items"][0]
    assert a_notice["data"]["quote_id"] == quote_a["id"]
    assert a_notice["data"]["total_cost_npr"] == 9500
    assert "Asha Consumer" not in str(a_notice)

    shop_a_history = client.get(
        f"{QUOTES_API}/{quote_a['id']}/history",
        headers=shop_a_headers,
    )
    assert shop_a_history.status_code == 200
    a_entries = shop_a_history.json()["items"]
    assert a_entries[-1]["from_status"] == "submitted"
    assert a_entries[-1]["to_status"] == "accepted"
    assert a_entries[-1]["actor"] == "customer"

    # Conflicting or post-acceptance actions return stable conflicts.
    conflict = accept_quote(client, consumer_headers, quote_b["id"])
    assert conflict.status_code == 409
    assert conflict.json()["type"] == "urn:repairquote:error:quote-not-acceptable"
    declined_after = decline_quote(client, consumer_headers, quote_a["id"])
    assert declined_after.status_code == 409
    assert declined_after.json()["type"] == "urn:repairquote:error:quote-not-acceptable"
    assert accept_quote(client, consumer_headers, quote_a["id"]).status_code == 200

    stranger = _register(
        app,
        register_user,
        email="stranger@example.com",
    )
    stranger_headers = _headers(stranger)
    assert accept_quote(client, stranger_headers, quote_a["id"]).status_code == 404
    assert decline_quote(client, stranger_headers, quote_a["id"]).status_code == 404
    assert client.get(image_url, headers=stranger_headers).status_code == 404
    assert (
        client.post(
            f"{SHOP_API}/quotes/{quote_b['id']}/withdraw",
            headers=shop_b_headers,
        ).status_code
        == 409
    )


def test_acceptance_requires_phone_for_consent_and_shares_contact_when_opted_in(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, business, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )

    # Without a phone number, sharing cannot be consented to.
    no_phone_consumer = _register(
        app,
        register_user,
        email="no-phone@example.com",
        full_name="No Phone",
        phone=None,
    )
    no_phone_headers = _headers(no_phone_consumer)
    request_without = create_submitted_request(client, app, no_phone_headers, ids)
    quote_without = submit_quote(client, shop_headers, request_without["id"]).json()
    rejected = accept_quote(
        client,
        no_phone_headers,
        quote_without["id"],
        share_phone=True,
    )
    assert rejected.status_code == 422, rejected.text
    assert rejected.json()["errors"][0]["field"] == "phone"
    assert rejected.json()["errors"][0]["code"] == "required_for_consent"
    assert (
        client.get(f"{REQUEST_API}/{request_without['id']}", headers=no_phone_headers).json()[
            "status"
        ]
        == "submitted"
    )
    accepted_without = accept_quote(
        client,
        no_phone_headers,
        quote_without["id"],
        share_phone=False,
    )
    assert accepted_without.status_code == 200
    assert (
        client.get(f"{QUOTES_API}/{quote_without['id']}", headers=shop_headers).json()[
            "customer_contact"
        ]
        is None
    )

    # With a phone number and explicit consent, the selected shop sees contact.
    app.state.rate_limiter.clear()
    consumer = _register(
        app,
        register_user,
        email="consenting@example.com",
        full_name="Asha Consenting",
        phone="+9779811112222",
    )
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)
    quote = submit_quote(client, shop_headers, request["id"]).json()
    accepted = accept_quote(
        client,
        consumer_headers,
        quote["id"],
        share_phone=True,
    )
    assert accepted.status_code == 200, accepted.text
    accepted_body = accepted.json()
    assert accepted_body["share_phone"] is True
    assert accepted_body["contact_share_consent_at"] is not None
    assert accepted_body["accepted_at"] is not None

    shop_quote = client.get(f"{QUOTES_API}/{quote['id']}", headers=shop_headers)
    assert shop_quote.status_code == 200
    shop_body = shop_quote.json()
    assert shop_body["customer_contact"] == {
        "full_name": "Asha Consenting",
        "phone": "+9779811112222",
    }
    assert shop_body["share_phone"] is True
    assert shop_body["contact_share_consent_at"] is not None

    notice = get_notifications(client, shop_headers)["items"][0]
    assert notice["type"] == "quote_accepted"
    assert "Asha Consenting" not in str(notice)
    assert "+9779811112222" not in str(notice)

    # Customer response never embeds customer contact fields.
    customer_quote = client.get(f"{QUOTES_API}/{quote['id']}", headers=consumer_headers)
    assert customer_quote.status_code == 200
    assert "customer_contact" not in customer_quote.text
    assert "Asha Consenting" not in customer_quote.text
    assert f"/api/v1/businesses/{business['id']}" not in customer_quote.text


def test_revision_of_submitted_quote_supersedes_and_enforces_chain_limit(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)

    initial = submit_quote(client, shop_headers, request["id"]).json()
    missing_reason = client.post(
        f"{SHOP_API}/quotes/{initial['id']}/revisions",
        json=quote_payload(parts_cost_npr=9000),
        headers=shop_headers,
    )
    assert missing_reason.status_code == 422
    blank_reason = revise_quote(
        client,
        shop_headers,
        initial["id"],
        reason="   ",
    )
    assert blank_reason.status_code == 422

    revised = revise_quote(
        client,
        shop_headers,
        initial["id"],
        parts_cost_npr=9000,
        reason="Screen connector damage found.",
    )
    assert revised.status_code == 201, revised.text
    assert revised.headers["Location"] == f"/api/v1/shop/quotes/{revised.json()['id']}"
    revised_body = revised.json()
    assert revised_body["id"] != initial["id"]
    assert revised_body["revision_no"] == 2
    assert revised_body["status"] == "submitted"
    assert revised_body["total_cost_npr"] == 10500
    assert revised_body["revision_reason"] == "Screen connector damage found."
    assert revised_body["supersedes_quote"] == {
        "id": initial["id"],
        "revision_no": 1,
        "status": "superseded",
        "total_cost_npr": 9500,
    }

    initial_detail = client.get(f"{SHOP_API}/quotes/{initial['id']}", headers=shop_headers)
    assert initial_detail.status_code == 200
    assert initial_detail.json()["status"] == "superseded"
    initial_history = client.get(
        f"{SHOP_API}/quotes/{initial['id']}/history",
        headers=shop_headers,
    ).json()["items"]
    assert [(row["from_status"], row["to_status"]) for row in initial_history] == [
        (None, "submitted"),
        ("submitted", "superseded"),
    ]
    assert initial_history[-1]["actor"] == "shop"
    assert initial_history[-1]["reason"] == "Screen connector damage found."

    revised_history = client.get(
        f"{SHOP_API}/quotes/{revised_body['id']}/history",
        headers=shop_headers,
    ).json()["items"]
    assert revised_history[0]["from_status"] is None
    assert revised_history[0]["to_status"] == "submitted"
    assert revised_history[0]["reason"] == "Screen connector damage found."

    customer_list = client.get(
        f"{REQUEST_API}/{request['id']}/quotes",
        headers=consumer_headers,
    )
    assert customer_list.status_code == 200
    items = customer_list.json()["items"]
    assert [item["id"] for item in items] == [revised_body["id"]]
    assert items[0]["revision_no"] == 2
    assert items[0]["revision_reason"] == "Screen connector damage found."
    assert items[0]["supersedes_quote"]["total_cost_npr"] == 9500

    notices = get_notifications(client, consumer_headers)["items"]
    assert [notice["type"] for notice in notices] == ["quote_revised", "quote_submitted"]
    assert notices[0]["data"]["total_cost_npr"] == 10500

    # The superseded quote can no longer be accepted or revised.
    assert accept_quote(client, consumer_headers, initial["id"]).status_code == 409
    assert revise_quote(client, shop_headers, initial["id"]).status_code == 409

    # Chain length: initial + four revisions = five rows allowed; the next fails.
    newest = revised_body
    for step in range(3, 6):
        next_revision = revise_quote(
            client,
            shop_headers,
            newest["id"],
            parts_cost_npr=9000 + step,
            reason=f"Revision {step}",
        )
        assert next_revision.status_code == 201, next_revision.text
        newest = next_revision.json()
        assert newest["revision_no"] == step

    capped = revise_quote(
        client,
        shop_headers,
        newest["id"],
        reason="One revision too many.",
    )
    assert capped.status_code == 409
    assert capped.json()["type"].endswith(":conflict")

    # Revision endpoint is shop-only; the customer lacks the shop capability.
    assert (
        client.post(
            f"{SHOP_API}/quotes/{newest['id']}/revisions",
            json={**quote_payload(), "reason": "Customer attempt"},
            headers=consumer_headers,
        ).status_code
        == 403
    )


def test_withdrawal_allows_fresh_quote_and_blocks_acceptance(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)
    quote = submit_quote(client, shop_headers, request["id"]).json()

    withdrawn = client.post(
        f"{SHOP_API}/quotes/{quote['id']}/withdraw",
        headers=shop_headers,
    )
    assert withdrawn.status_code == 200, withdrawn.text
    assert withdrawn.json()["status"] == "withdrawn"
    assert withdrawn.json()["withdrawn_at"] is not None

    repeated = client.post(
        f"{SHOP_API}/quotes/{quote['id']}/withdraw",
        headers=shop_headers,
    )
    assert repeated.status_code == 200
    assert repeated.json()["status"] == "withdrawn"

    assert accept_quote(client, consumer_headers, quote["id"]).status_code == 409
    assert revise_quote(client, shop_headers, quote["id"]).status_code == 409
    customer_list = client.get(
        f"{REQUEST_API}/{request['id']}/quotes",
        headers=consumer_headers,
    )
    assert customer_list.json()["total"] == 0
    assert notification_types(client, consumer_headers) == [
        "quote_withdrawn",
        "quote_submitted",
    ]

    # After withdrawal, the shop can submit a fresh quote with the next number.
    fresh = submit_quote(client, shop_headers, request["id"])
    assert fresh.status_code == 201, fresh.text
    fresh_body = fresh.json()
    assert fresh_body["revision_no"] == 2
    assert fresh_body["supersedes_quote"] is None
    assert fresh_body["revision_reason"] is None

    # Fresh quote starts a new revision lineage (chain cap applies to lineage).
    newest = fresh_body
    for step in range(2, 6):
        next_revision = revise_quote(
            client,
            shop_headers,
            newest["id"],
            reason=f"Fresh chain revision {step}",
        )
        assert next_revision.status_code == 201, next_revision.text
        newest = next_revision.json()
    capped = revise_quote(client, shop_headers, newest["id"], reason="Too deep")
    assert capped.status_code == 409
    client.post(f"{SHOP_API}/quotes/{newest['id']}/withdraw", headers=shop_headers)
    app.state.rate_limiter.clear()
    re_quoted = submit_quote(client, shop_headers, request["id"])
    assert re_quoted.status_code == 201, re_quoted.text
    assert re_quoted.json()["supersedes_quote"] is None
    assert re_quoted.json()["revision_no"] == 7


def test_revision_of_accepted_quote_approval_and_decline(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(
        app,
        register_user,
        email="consumer@example.com",
        full_name="Asha Consenting",
        phone="+9779811112222",
    )
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)
    initial = submit_quote(client, shop_headers, request["id"]).json()
    accepted_initial = accept_quote(
        client,
        consumer_headers,
        initial["id"],
        share_phone=True,
    )
    assert accepted_initial.status_code == 200, accepted_initial.text
    consent_at = accepted_initial.json()["contact_share_consent_at"]

    revision = revise_quote(
        client,
        shop_headers,
        initial["id"],
        parts_cost_npr=12000,
        reason="Screen connector damage found during inspection.",
    )
    assert revision.status_code == 201, revision.text
    revision_body = revision.json()
    assert revision_body["status"] == "submitted"
    assert revision_body["revision_no"] == 2
    assert revision_body["revision_reason"] == ("Screen connector damage found during inspection.")
    assert revision_body["customer_contact"] is None

    # Original accepted quote stays active until approval.
    old_accepted = client.get(f"{QUOTES_API}/{initial['id']}", headers=consumer_headers)
    assert old_accepted.status_code == 200
    assert old_accepted.json()["status"] == "accepted"
    request_detail = client.get(f"{REQUEST_API}/{request['id']}", headers=consumer_headers)
    assert request_detail.status_code == 200
    assert request_detail.json()["status"] == "accepted"

    customer_list = client.get(
        f"{REQUEST_API}/{request['id']}/quotes",
        headers=consumer_headers,
    )
    assert customer_list.status_code == 200
    quoted_items = customer_list.json()["items"]
    assert [item["id"] for item in quoted_items] == [revision_body["id"], initial["id"]]
    assert [item["status"] for item in quoted_items] == ["submitted", "accepted"]

    shop_old = client.get(f"{QUOTES_API}/{initial['id']}", headers=shop_headers)
    assert shop_old.json()["customer_contact"] == {
        "full_name": "Asha Consenting",
        "phone": "+9779811112222",
    }
    shop_new = client.get(f"{QUOTES_API}/{revision_body['id']}", headers=shop_headers)
    assert shop_new.json()["customer_contact"] is None

    # Customer can decline a pending revision; original quote remains active.
    declined = decline_quote(
        client,
        consumer_headers,
        revision_body["id"],
        reason="Too expensive right now.",
    )
    assert declined.status_code == 200, declined.text
    assert declined.json()["status"] == "declined"
    assert declined.json()["declined_at"] is not None
    old_after_decline = client.get(
        f"{QUOTES_API}/{initial['id']}",
        headers=consumer_headers,
    )
    assert old_after_decline.json()["status"] == "accepted"
    request_after_decline = client.get(
        f"{REQUEST_API}/{request['id']}",
        headers=consumer_headers,
    )
    assert request_after_decline.json()["status"] == "accepted"
    declined_history = client.get(
        f"{QUOTES_API}/{revision_body['id']}/history",
        headers=consumer_headers,
    ).json()["items"]
    assert declined_history[-1]["to_status"] == "declined"
    assert declined_history[-1]["actor"] == "customer"
    assert declined_history[-1]["reason"] == "Too expensive right now."

    shop_notices = get_notifications(client, shop_headers)["items"]
    declined_notices = [item for item in shop_notices if item["type"] == "quote_declined"]
    assert len(declined_notices) == 1
    assert declined_notices[0]["title"] == "Revision declined"

    # Declined revision is terminal; customer can still accept a new revision.
    assert accept_quote(client, consumer_headers, revision_body["id"]).status_code == 409
    assert revise_quote(client, shop_headers, revision_body["id"]).status_code == 409

    second_revision = revise_quote(
        client,
        shop_headers,
        initial["id"],
        parts_cost_npr=11500,
        reason="Better rate for the same connector repair.",
    )
    assert second_revision.status_code == 201, second_revision.text
    second_body = second_revision.json()
    assert second_body["revision_no"] == 3
    assert second_body["supersedes_quote"]["id"] == initial["id"]

    # Owning shop cannot approve its own revision.
    assert (
        client.post(
            f"{QUOTES_API}/{second_body['id']}/accept",
            json={"share_phone": False},
            headers=shop_headers,
        ).status_code
        == 403
    )

    approved = accept_quote(client, consumer_headers, second_body["id"])
    assert approved.status_code == 200, approved.text
    approved_body = approved.json()
    assert approved_body["status"] == "accepted"
    assert approved_body["accepted_at"] is not None

    old_final = client.get(f"{QUOTES_API}/{initial['id']}", headers=consumer_headers)
    assert old_final.json()["status"] == "superseded"
    shop_old_final = client.get(f"{QUOTES_API}/{initial['id']}", headers=shop_headers)
    assert shop_old_final.json()["customer_contact"] is None

    # Consent and timestamp carry over to the approved revision.
    shop_approved = client.get(
        f"{QUOTES_API}/{second_body['id']}",
        headers=shop_headers,
    )
    assert shop_approved.status_code == 200
    approved_json = shop_approved.json()
    assert approved_json["share_phone"] is True
    assert approved_json["contact_share_consent_at"] == consent_at
    assert approved_json["customer_contact"] == {
        "full_name": "Asha Consenting",
        "phone": "+9779811112222",
    }

    old_history = client.get(
        f"{QUOTES_API}/{initial['id']}/history",
        headers=consumer_headers,
    ).json()["items"]
    assert (old_history[-1]["from_status"], old_history[-1]["to_status"]) == (
        "accepted",
        "superseded",
    )
    assert old_history[-1]["actor"] == "customer"

    request_final = client.get(f"{REQUEST_API}/{request['id']}", headers=consumer_headers)
    assert request_final.json()["status"] == "accepted"
    assert (
        client.get(f"{REQUEST_API}/{request['id']}/quotes", headers=consumer_headers).json()[
            "total"
        ]
        == 1
    )
    assert notification_types(client, shop_headers).count("quote_accepted") == 2


def test_quote_and_request_expiry_lazy_and_cli(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    capsys: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_a_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop-a@example.com",
        name="Shop A",
    )
    _, _, shop_b_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop-b@example.com",
        name="Shop B",
    )
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids, image=True)
    image_url = client.get(
        f"{REQUEST_API}/{request['id']}",
        headers=consumer_headers,
    ).json()["images"][0]["url"]

    quote_a = submit_quote(client, shop_a_headers, request["id"]).json()
    quote_b = submit_quote(client, shop_b_headers, request["id"]).json()

    # Expired quote cannot be accepted and is persisted on read.
    set_quote_expired(app, quote_a["id"])
    shop_view = client.get(f"{QUOTES_API}/{quote_a['id']}", headers=shop_a_headers)
    assert shop_view.status_code == 200
    assert shop_view.json()["status"] == "expired"
    expired_accept = accept_quote(client, consumer_headers, quote_a["id"])
    assert expired_accept.status_code == 409
    assert expired_accept.json()["type"] == "urn:repairquote:error:quote-not-acceptable"
    history = client.get(
        f"{QUOTES_API}/{quote_a['id']}/history",
        headers=consumer_headers,
    ).json()["items"]
    assert history[-1]["to_status"] == "expired"
    assert history[-1]["actor"] == "system"
    assert notification_types(client, consumer_headers).count("request_expired") == 0
    assert (
        client.post(
            f"{SHOP_API}/quotes/{quote_a['id']}/withdraw",
            headers=shop_a_headers,
        ).status_code
        == 409
    )
    assert revise_quote(client, shop_a_headers, quote_a["id"]).status_code == 409

    # Request expiry closes remaining open quotes in place and notifies.
    shop_b_detail_before = client.get(
        f"{SHOP_API}/repair-requests/{request['id']}",
        headers=shop_b_headers,
    )
    assert shop_b_detail_before.status_code == 200
    assert client.get(image_url, headers=shop_b_headers).status_code == 200
    set_request_submitted_at(app, request["id"], days_ago=15)

    owner_read = client.get(f"{REQUEST_API}/{request['id']}", headers=consumer_headers)
    assert owner_read.status_code == 200, owner_read.text
    assert owner_read.json()["status"] == "expired"
    assert owner_read.json()["expired_at"] is not None

    closed_quote = client.get(
        f"{QUOTES_API}/{quote_b['id']}",
        headers=shop_b_headers,
    )
    assert closed_quote.status_code == 200
    assert closed_quote.json()["status"] == "closed"
    b_history = client.get(
        f"{QUOTES_API}/{quote_b['id']}/history",
        headers=shop_b_headers,
    ).json()["items"]
    assert b_history[-1]["to_status"] == "closed"
    assert b_history[-1]["actor"] == "system"

    assert (
        client.get(
            f"{SHOP_API}/repair-requests/{request['id']}",
            headers=shop_b_headers,
        ).status_code
        == 404
    )
    assert client.get(image_url, headers=shop_b_headers).status_code == 404
    assert client.get(image_url, headers=consumer_headers).status_code == 200
    assert "request_expired" in notification_types(client, consumer_headers)
    assert notification_types(client, shop_b_headers).count("request_expired") == 1

    with app.state.session_factory() as session:
        request_id = UUID(request["id"])
        request_history = list(
            session.scalars(
                select(RepairRequestStatusHistory)
                .where(RepairRequestStatusHistory.request_id == request_id)
                .order_by(RepairRequestStatusHistory.created_at)
            ).all()
        )
        assert [(row.from_status, row.to_status) for row in request_history] == [
            (None, "draft"),
            ("draft", "submitted"),
            ("submitted", "expired"),
        ]
        assert request_history[-1].actor_user_id is None

    # CLI expiry is idempotent and handles overdue rows not yet read.
    app.state.rate_limiter.clear()
    consumer_two = _register(
        app,
        register_user,
        email="cli-consumer@example.com",
    )
    consumer_two_headers = _headers(consumer_two)
    request_two = create_submitted_request(client, app, consumer_two_headers, ids)
    quote_two = submit_quote(client, shop_a_headers, request_two["id"]).json()
    set_request_submitted_at(app, request_two["id"], days_ago=15)
    set_quote_expired(app, quote_two["id"])

    assert expire_quotes.main([]) == 0
    output = capsys.readouterr().out
    assert "Expired 1 repair requests" in output
    with app.state.session_factory() as session:
        request_row = session.get(RepairRequest, UUID(request_two["id"]))
        assert request_row is not None
        assert request_row.status == "expired"
        quote_row = session.get(Quote, UUID(quote_two["id"]))
        assert quote_row is not None
        assert quote_row.status == "closed"
    assert expire_quotes.main([]) == 0
    assert "Expired 0 repair requests and 0 estimates." in capsys.readouterr().out

    # Accepted requests never expire.
    app.state.rate_limiter.clear()
    consumer_three = _register(
        app,
        register_user,
        email="accepted-consumer@example.com",
    )
    consumer_three_headers = _headers(consumer_three)
    request_three = create_submitted_request(client, app, consumer_three_headers, ids)
    quote_three = submit_quote(client, shop_a_headers, request_three["id"]).json()
    assert accept_quote(client, consumer_three_headers, quote_three["id"]).status_code == 200
    set_request_submitted_at(app, request_three["id"], days_ago=30)
    read_three = client.get(
        f"{REQUEST_API}/{request_three['id']}",
        headers=consumer_three_headers,
    )
    assert read_three.status_code == 200
    assert read_three.json()["status"] == "accepted"
    assert (
        client.get(f"{QUOTES_API}/{quote_three['id']}", headers=shop_a_headers).json()["status"]
        == "accepted"
    )


def test_request_cancellation_closes_quotes_and_writes_history(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_a_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop-a@example.com",
        name="Shop A",
    )
    _, _, shop_b_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop-b@example.com",
        name="Shop B",
    )
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids, image=True)
    image_url = client.get(
        f"{REQUEST_API}/{request['id']}",
        headers=consumer_headers,
    ).json()["images"][0]["url"]
    quote_a = submit_quote(client, shop_a_headers, request["id"]).json()
    quote_b = submit_quote(client, shop_b_headers, request["id"]).json()

    # Draft cancellation is recorded too.
    app.state.rate_limiter.clear()
    draft = client.post(
        REQUEST_API,
        json={
            "client_request_id": "9e5511e2-6c1d-4f0f-8a6e-1c1f8f0c5a11",
            "device_model_id": str(ids.galaxy_a15_id),
        },
        headers=consumer_headers,
    )
    assert draft.status_code == 201, draft.text
    cancelled_draft = client.post(
        f"{REQUEST_API}/{draft.json()['id']}/cancel",
        headers=consumer_headers,
    )
    assert cancelled_draft.status_code == 200
    assert cancelled_draft.json()["status"] == "cancelled"

    cancelled = client.post(
        f"{REQUEST_API}/{request['id']}/cancel",
        headers=consumer_headers,
    )
    assert cancelled.status_code == 200, cancelled.text
    assert cancelled.json()["status"] == "cancelled"
    assert cancelled.json()["cancelled_at"] is not None

    for quote_id, shop_headers in (
        (quote_a["id"], shop_a_headers),
        (quote_b["id"], shop_b_headers),
    ):
        detail = client.get(f"{SHOP_API}/quotes/{quote_id}", headers=shop_headers)
        assert detail.status_code == 200
        assert detail.json()["status"] == "closed"
        history = client.get(
            f"{SHOP_API}/quotes/{quote_id}/history",
            headers=shop_headers,
        ).json()["items"]
        assert history[-1]["from_status"] == "submitted"
        assert history[-1]["to_status"] == "closed"
        assert history[-1]["actor"] == "system"
        assert (
            client.get(
                f"{SHOP_API}/repair-requests/{request['id']}",
                headers=shop_headers,
            ).status_code
            == 404
        )
        assert client.get(image_url, headers=shop_headers).status_code == 404
        notices = get_notifications(client, shop_headers)["items"]
        assert any(item["type"] == "request_cancelled" for item in notices)

    assert client.get(image_url, headers=consumer_headers).status_code == 200
    assert accept_quote(client, consumer_headers, quote_a["id"]).status_code == 409
    assert decline_quote(client, consumer_headers, quote_b["id"]).status_code == 409

    with app.state.session_factory() as session:
        rows = list(
            session.scalars(
                select(RepairRequestStatusHistory)
                .where(RepairRequestStatusHistory.request_id == UUID(request["id"]))
                .order_by(RepairRequestStatusHistory.created_at, RepairRequestStatusHistory.id)
            ).all()
        )
        assert [(row.from_status, row.to_status) for row in rows] == [
            (None, "draft"),
            ("draft", "submitted"),
            ("submitted", "cancelled"),
        ]
        assert rows[-1].actor_user_id == UUID(consumer["user"]["id"])
        draft_rows = list(
            session.scalars(
                select(RepairRequestStatusHistory)
                .where(RepairRequestStatusHistory.request_id == UUID(draft.json()["id"]))
                .order_by(RepairRequestStatusHistory.created_at)
            ).all()
        )
        assert [(row.from_status, row.to_status) for row in draft_rows] == [
            (None, "draft"),
            ("draft", "cancelled"),
        ]


def test_notifications_are_owner_scoped_and_read_state(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    shop_auth, _, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)
    quote = submit_quote(client, shop_headers, request["id"]).json()
    assert accept_quote(client, consumer_headers, quote["id"]).status_code == 200

    consumer_notices = get_notifications(client, consumer_headers)
    assert consumer_notices["total"] == 1
    assert consumer_notices["unread_count"] == 1
    notice_id = consumer_notices["items"][0]["id"]

    stranger = _register(app, register_user, email="stranger@example.com")
    stranger_headers = _headers(stranger)
    assert (
        client.post(
            f"/api/v1/notifications/{notice_id}/read",
            headers=stranger_headers,
        ).status_code
        == 404
    )
    assert get_notifications(client, stranger_headers)["total"] == 0
    assert (
        client.post(
            f"/api/v1/notifications/{notice_id}/read",
            headers=consumer_headers,
        ).status_code
        == 200
    )
    marked = get_notifications(client, consumer_headers)
    assert marked["unread_count"] == 0
    assert marked["items"][0]["read_at"] is not None
    repeated = client.post(
        f"/api/v1/notifications/{notice_id}/read",
        headers=consumer_headers,
    )
    assert repeated.status_code == 200
    assert repeated.json()["read_at"] == marked["items"][0]["read_at"]

    shop_notices = get_notifications(client, shop_headers)
    assert shop_notices["total"] == 1
    assert shop_notices["unread_count"] == 1
    assert shop_notices["items"][0]["type"] == "quote_accepted"

    # Mark-all only affects the caller.
    updated = client.post("/api/v1/notifications/read-all", headers=consumer_headers)
    assert updated.status_code == 200
    assert updated.json()["marked_read"] == 0
    shop_updated = client.post("/api/v1/notifications/read-all", headers=shop_headers)
    assert shop_updated.status_code == 200
    assert shop_updated.json()["marked_read"] == 1
    assert get_notifications(client, shop_headers)["unread_count"] == 0

    pagination = client.get("/api/v1/notifications?limit=1&offset=0", headers=consumer_headers)
    assert pagination.status_code == 200
    assert pagination.json()["limit"] == 1
    assert client.get("/api/v1/notifications?limit=51", headers=consumer_headers).status_code == 422
    assert (
        client.get("/api/v1/notifications?offset=-1", headers=consumer_headers).status_code == 422
    )
    assert client.get("/api/v1/notifications").status_code == 401

    with app.state.session_factory() as session:
        rows = list(
            session.scalars(
                select(Notification).where(
                    Notification.id == UUID(notice_id),
                )
            ).all()
        )
        assert len(rows) == 1
        assert rows[0].read_at is not None


def test_quote_mutation_rate_limit_is_shared(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    _, _, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    requests: list[dict[str, Any]] = []
    for index in range(10):
        consumer = _register(
            app,
            register_user,
            email=f"consumer-{index}@example.com",
        )
        requests.append(create_submitted_request(client, app, _headers(consumer), ids))

    app.state.rate_limiter.clear()
    quote_ids: list[str] = []
    for index in range(9):
        response = submit_quote(client, shop_headers, requests[index]["id"])
        assert response.status_code == 201, response.text
        quote_ids.append(response.json()["id"])

    # The tenth mutation may be a revision (shared per-shop bucket).
    revision = revise_quote(
        client,
        shop_headers,
        quote_ids[0],
        reason="Shared quote mutation budget test.",
    )
    assert revision.status_code == 201, revision.text

    blocked_submit = submit_quote(client, shop_headers, requests[9]["id"])
    assert blocked_submit.status_code == 429, blocked_submit.text
    assert blocked_submit.headers["Retry-After"].isdigit()
    blocked_revision = revise_quote(
        client,
        shop_headers,
        revision.json()["id"],
        reason="Over budget",
    )
    assert blocked_revision.status_code == 429
    assert blocked_revision.headers["Retry-After"].isdigit()

    # Another shop has its own budget.
    _, _, other_shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="other-shop@example.com",
        name="Other Shop",
    )
    assert submit_quote(client, other_shop_headers, requests[9]["id"]).status_code == 201


def test_database_prevents_multiple_open_and_accepted_quotes(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
) -> None:
    ids = _seed(app)
    promote_operator(app, register_user)
    shop_auth, business, shop_headers = create_approved_shop(
        client,
        app,
        register_user,
        ids,
        email="shop@example.com",
    )
    consumer = _register(app, register_user, email="consumer@example.com")
    consumer_headers = _headers(consumer)
    request = create_submitted_request(client, app, consumer_headers, ids)
    quote = submit_quote(client, shop_headers, request["id"]).json()

    with app.state.session_factory() as session:
        duplicate = Quote(
            repair_request_id=UUID(request["id"]),
            business_id=UUID(business["id"]),
            created_by_user_id=UUID(shop_auth["user"]["id"]),
            revision_no=99,
            status="submitted",
            labour_cost_npr=100,
            parts_cost_npr=200,
            part_quality="unspecified",
            estimated_days_min=1,
            estimated_days_max=1,
            expires_at=datetime.now(UTC) + timedelta(days=3),
        )
        session.add(duplicate)
        with pytest.raises(IntegrityError):
            session.flush()
        session.rollback()

    # Accepting the quote and then trying to force another accepted row at the
    # database level is blocked by the partial unique index.
    assert accept_quote(client, consumer_headers, quote["id"]).status_code == 200
    with app.state.session_factory() as session:
        second_accepted = Quote(
            repair_request_id=UUID(request["id"]),
            business_id=UUID(business["id"]),
            created_by_user_id=UUID(shop_auth["user"]["id"]),
            revision_no=100,
            status="accepted",
            labour_cost_npr=100,
            parts_cost_npr=200,
            part_quality="unspecified",
            estimated_days_min=1,
            estimated_days_max=1,
            expires_at=datetime.now(UTC) + timedelta(days=3),
        )
        session.add(second_accepted)
        with pytest.raises(IntegrityError):
            session.flush()
        session.rollback()

    with app.state.session_factory() as session:
        history_count = len(
            session.scalars(
                select(QuoteStatusHistory).where(QuoteStatusHistory.quote_id == UUID(quote["id"]))
            ).all()
        )
        assert history_count == 2
