from pathlib import Path

import pytest
from pydantic import ValidationError

from app.modules.catalog.seed import CatalogFixture, load_fixture

SEED_PATH = Path(__file__).resolve().parents[2] / "seeds" / "catalog" / "v1.json"


def _payload(
    *,
    version: str = "test-1",
    brands: list[dict[str, object]] | None = None,
    repair_categories: list[dict[str, object]] | None = None,
    districts: list[dict[str, object]] | None = None,
) -> dict[str, object]:
    return {
        "version": version,
        "brands": brands
        or [
            {
                "name": "Samsung",
                "slug": "samsung",
                "models": [{"name": "Galaxy A15", "release_year": 2023}],
            }
        ],
        "repair_categories": repair_categories
        or [{"name": "Screen replacement", "slug": "screen-replacement"}],
        "districts": districts or [{"name": "Kathmandu", "areas": [{"name": "Thamel"}]}],
    }


def test_versioned_fixture_is_valid_and_curated() -> None:
    fixture = load_fixture(SEED_PATH)

    assert fixture.version == "1.0.0"
    assert len(fixture.brands) >= 10
    assert len(fixture.repair_categories) >= 5
    assert {district.name for district in fixture.districts} == {
        "Kathmandu",
        "Lalitpur",
        "Bhaktapur",
    }
    assert all(brand.models for brand in fixture.brands)
    assert all(district.areas for district in fixture.districts)


def test_duplicate_brand_slug_is_rejected() -> None:
    payload = _payload(
        brands=[
            {
                "name": "Samsung",
                "slug": "samsung",
                "models": [{"name": "Galaxy A15"}],
            },
            {
                "name": "Another Brand",
                "slug": "samsung",
                "models": [{"name": "Model One"}],
            },
        ]
    )

    with pytest.raises(ValidationError, match="brand slugs must be unique"):
        CatalogFixture.model_validate(payload)


def test_duplicate_model_names_are_rejected_case_insensitively() -> None:
    payload = _payload(
        brands=[
            {
                "name": "Samsung",
                "slug": "samsung",
                "models": [{"name": "Galaxy A15"}, {"name": "galaxy a15"}],
            }
        ]
    )

    with pytest.raises(
        ValidationError,
        match="model names must be unique within a brand",
    ):
        CatalogFixture.model_validate(payload)


def test_duplicate_area_names_are_rejected() -> None:
    payload = _payload(
        districts=[
            {
                "name": "Kathmandu",
                "areas": [{"name": "Thamel"}, {"name": "thamel"}],
            }
        ]
    )

    with pytest.raises(
        ValidationError,
        match="area names must be unique within a district",
    ):
        CatalogFixture.model_validate(payload)


def test_slugs_reject_unsafe_characters() -> None:
    payload = _payload(
        brands=[
            {
                "name": "Samsung",
                "slug": "Samsung Electronics",
                "models": [{"name": "Galaxy A15"}],
            }
        ]
    )

    with pytest.raises(ValidationError, match="must use lowercase letters"):
        CatalogFixture.model_validate(payload)


def test_blank_names_are_rejected() -> None:
    payload = _payload(
        brands=[
            {
                "name": "   ",
                "slug": "samsung",
                "models": [{"name": "Galaxy A15"}],
            }
        ]
    )

    with pytest.raises(ValidationError, match="must not be blank"):
        CatalogFixture.model_validate(payload)


def test_release_years_are_bounded() -> None:
    payload = _payload(
        brands=[
            {
                "name": "Samsung",
                "slug": "samsung",
                "models": [{"name": "Galaxy A15", "release_year": 1980}],
            }
        ]
    )

    with pytest.raises(ValidationError):
        CatalogFixture.model_validate(payload)


def test_unknown_fixture_fields_are_rejected() -> None:
    payload = _payload()
    payload["is_active"] = False

    with pytest.raises(ValidationError, match="Extra inputs are not permitted"):
        CatalogFixture.model_validate(payload)
