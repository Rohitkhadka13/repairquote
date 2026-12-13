from fastapi import FastAPI
from fastapi.testclient import TestClient

from tests.integration.catalog_helpers import CatalogIds, seed_catalog

API = "/api/v1/catalog"


def _seed(app: FastAPI) -> CatalogIds:
    with app.state.session_factory() as session:
        return seed_catalog(session)


def test_brands_are_public_sorted_and_hide_inactive(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    response = client.get(f"{API}/brands")

    assert response.status_code == 200
    body = response.json()
    assert [item["name"] for item in body["items"]] == ["Samsung", "Xiaomi"]
    assert body["total"] == 2
    assert body["limit"] == 20
    assert body["offset"] == 0
    assert "is_active" not in response.text


def test_brand_pagination_uses_the_total_before_limits(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    response = client.get(f"{API}/brands", params={"limit": 1, "offset": 1})

    assert response.status_code == 200
    body = response.json()
    assert [item["name"] for item in body["items"]] == ["Xiaomi"]
    assert body["total"] == 2


def test_models_filter_by_brand_text_and_active_parents(
    client: TestClient,
    app: FastAPI,
) -> None:
    ids = _seed(app)

    by_brand = client.get(
        f"{API}/models",
        params={"brand_id": str(ids.samsung_id)},
    )
    assert by_brand.status_code == 200
    body = by_brand.json()
    assert [item["name"] for item in body["items"]] == [
        "Galaxy A15",
        "Galaxy S24",
    ]
    assert all(item["brand_name"] == "Samsung" for item in body["items"])

    by_text = client.get(f"{API}/models", params={"q": "note"})
    assert by_text.status_code == 200
    assert [item["name"] for item in by_text.json()["items"]] == ["Redmi Note 13"]

    inactive_brand = client.get(
        f"{API}/models",
        params={"brand_id": str(ids.inactive_brand_id)},
    )
    assert inactive_brand.status_code == 200
    assert inactive_brand.json()["items"] == []


def test_model_search_treats_like_wildcards_literally(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    response = client.get(f"{API}/models", params={"q": "%"})

    assert response.status_code == 200
    assert response.json()["items"] == []


def test_models_are_sorted_by_brand_then_model_order(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    response = client.get(f"{API}/models")

    assert response.status_code == 200
    assert [(item["brand_name"], item["name"]) for item in response.json()["items"]] == [
        ("Samsung", "Galaxy A15"),
        ("Samsung", "Galaxy S24"),
        ("Xiaomi", "Redmi Note 13"),
    ]


def test_model_search_validates_limits_and_query_length(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    too_small = client.get(f"{API}/models", params={"limit": 0})
    too_large = client.get(f"{API}/models", params={"limit": 51})
    long_query = client.get(f"{API}/models", params={"q": "x" * 81})
    bad_brand = client.get(f"{API}/models", params={"brand_id": "not-a-uuid"})

    for response in (too_small, too_large, long_query, bad_brand):
        assert response.status_code == 422
    assert too_small.json()["errors"][0]["field"] == "limit"
    assert long_query.json()["errors"][0]["field"] == "q"


def test_categories_and_districts_hide_inactive_rows(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    categories = client.get(f"{API}/repair-categories")
    districts = client.get(f"{API}/districts")

    assert categories.status_code == 200
    assert [item["name"] for item in categories.json()["items"]] == [
        "Screen replacement",
        "Battery replacement",
    ]
    assert districts.status_code == 200
    assert [item["name"] for item in districts.json()["items"]] == [
        "Kathmandu",
        "Lalitpur",
    ]


def test_areas_require_a_district_and_hide_inactive_rows(
    client: TestClient,
    app: FastAPI,
) -> None:
    ids = _seed(app)

    missing = client.get(f"{API}/areas")
    assert missing.status_code == 422
    assert missing.json()["errors"][0]["field"] == "district_id"

    kathmandu = client.get(
        f"{API}/areas",
        params={"district_id": str(ids.kathmandu_id)},
    )
    assert kathmandu.status_code == 200
    body = kathmandu.json()
    assert [item["name"] for item in body["items"]] == [
        "Thamel",
        "New Baneshwor",
    ]
    assert all(item["district_id"] == str(ids.kathmandu_id) for item in body["items"])

    inactive_district = client.get(
        f"{API}/areas",
        params={"district_id": str(ids.inactive_district_id)},
    )
    assert inactive_district.status_code == 200
    assert inactive_district.json()["items"] == []

    unknown = client.get(
        f"{API}/areas",
        params={"district_id": "00000000-0000-0000-0000-000000000099"},
    )
    assert unknown.status_code == 200
    assert unknown.json()["items"] == []


def test_catalogue_reads_do_not_require_authentication(
    client: TestClient,
    app: FastAPI,
) -> None:
    _seed(app)

    for path, params in (
        ("brands", None),
        ("models", None),
        ("repair-categories", None),
        ("districts", None),
        ("areas", {"district_id": "00000000-0000-0000-0000-000000000099"}),
    ):
        response = client.get(f"{API}/{path}", params=params)
        assert response.status_code == 200
