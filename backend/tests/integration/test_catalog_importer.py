from pathlib import Path

from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import func, select

from app.modules.catalog.importer import import_catalog
from app.modules.catalog.models import (
    Area,
    DeviceBrand,
    DeviceModel,
    District,
    RepairCategory,
)
from app.modules.catalog.seed import CatalogFixture, load_fixture

SEED_PATH = Path(__file__).resolve().parents[2] / "seeds" / "catalog" / "v1.json"


def _fixture(
    *,
    version: str = "test-1",
    brands: list[dict[str, object]] | None = None,
    repair_categories: list[dict[str, object]] | None = None,
    districts: list[dict[str, object]] | None = None,
) -> CatalogFixture:
    return CatalogFixture.model_validate(
        {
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
            or [
                {
                    "name": "Screen replacement",
                    "slug": "screen-replacement",
                    "description": "Cracked glass.",
                }
            ],
            "districts": districts
            or [
                {
                    "name": "Kathmandu",
                    "areas": [{"name": "Thamel"}],
                }
            ],
        }
    )


def _import(app: FastAPI, fixture: CatalogFixture):
    with app.state.session_factory() as session:
        summary = import_catalog(session, fixture)
        session.commit()
        return summary


def test_import_is_idempotent_and_preserves_ids(
    client: TestClient,
    app: FastAPI,
) -> None:
    fixture = _fixture()

    first = _import(app, fixture)

    assert first.brands_created == 1
    assert first.models_created == 1
    assert first.categories_created == 1
    assert first.districts_created == 1
    assert first.areas_created == 1

    with app.state.session_factory() as session:
        brand_id = session.scalar(select(DeviceBrand.id))
        model_id = session.scalar(select(DeviceModel.id))

    second = _import(app, fixture)

    assert second.brands_created == 0
    assert second.brands_updated == 0
    assert second.brands_deactivated == 0
    assert second.models_created == 0
    assert second.models_updated == 0
    assert second.models_deactivated == 0
    assert second.categories_created == 0
    assert second.categories_updated == 0
    assert second.categories_deactivated == 0
    assert second.districts_created == 0
    assert second.districts_updated == 0
    assert second.districts_deactivated == 0
    assert second.areas_created == 0
    assert second.areas_updated == 0
    assert second.areas_deactivated == 0

    with app.state.session_factory() as session:
        assert session.scalar(select(DeviceBrand.id)) == brand_id
        assert session.scalar(select(DeviceModel.id)) == model_id


def test_changed_fixture_updates_and_deactivates_without_deleting(
    client: TestClient,
    app: FastAPI,
) -> None:
    first = _import(
        app,
        _fixture(
            brands=[
                {
                    "name": "Samsung",
                    "slug": "samsung",
                    "models": [
                        {"name": "Galaxy A15", "release_year": 2023},
                        {"name": "Galaxy S24", "release_year": 2024},
                    ],
                },
                {
                    "name": "Xiaomi",
                    "slug": "xiaomi",
                    "models": [{"name": "Redmi Note 13", "release_year": 2024}],
                },
            ],
            repair_categories=[
                {
                    "name": "Screen replacement",
                    "slug": "screen-replacement",
                    "description": "Cracked glass.",
                },
                {
                    "name": "Battery replacement",
                    "slug": "battery-replacement",
                    "description": "Fast draining.",
                },
            ],
            districts=[
                {
                    "name": "Kathmandu",
                    "areas": [{"name": "Thamel"}, {"name": "New Baneshwor"}],
                }
            ],
        ),
    )
    assert first.brands_created == 2
    assert first.models_created == 3

    with app.state.session_factory() as session:
        samsung_id = session.scalar(select(DeviceBrand.id).where(DeviceBrand.slug == "samsung"))
        s24_id = session.scalar(select(DeviceModel.id).where(DeviceModel.name == "Galaxy S24"))

    second = _import(
        app,
        _fixture(
            version="test-2",
            brands=[
                {
                    "name": "Samsung Electronics",
                    "slug": "samsung",
                    "models": [
                        {"name": "Galaxy S24", "release_year": 2025},
                        {"name": "Galaxy A35", "release_year": 2024},
                    ],
                }
            ],
            repair_categories=[
                {
                    "name": "Screen replacement",
                    "slug": "screen-replacement",
                    "description": "Cracked glass.",
                }
            ],
            districts=[
                {
                    "name": "Kathmandu",
                    "areas": [{"name": "Thamel"}],
                }
            ],
        ),
    )

    assert second.brands_updated == 1
    assert second.brands_deactivated == 1
    assert second.models_created == 1
    assert second.models_updated == 1
    assert second.models_deactivated == 2
    assert second.categories_deactivated == 1
    assert second.areas_deactivated == 1

    with app.state.session_factory() as session:
        assert session.scalar(select(func.count()).select_from(DeviceBrand)) == 2
        assert session.scalar(select(func.count()).select_from(DeviceModel)) == 4
        assert session.scalar(select(func.count()).select_from(RepairCategory)) == 2
        assert session.scalar(select(func.count()).select_from(District)) == 1
        assert session.scalar(select(func.count()).select_from(Area)) == 2

        samsung = session.get(DeviceBrand, samsung_id)
        assert samsung is not None
        assert samsung.name == "Samsung Electronics"
        assert samsung.is_active is True

        xiaomi = session.scalar(select(DeviceBrand).where(DeviceBrand.slug == "xiaomi"))
        assert xiaomi is not None
        assert xiaomi.is_active is False

        s24 = session.get(DeviceModel, s24_id)
        assert s24 is not None
        assert s24.release_year == 2025
        assert s24.is_active is True

        a15 = session.scalar(select(DeviceModel).where(DeviceModel.name == "Galaxy A15"))
        assert a15 is not None
        assert a15.is_active is False

        note = session.scalar(select(DeviceModel).where(DeviceModel.name == "Redmi Note 13"))
        assert note is not None
        assert note.is_active is False

        battery = session.scalar(
            select(RepairCategory).where(RepairCategory.slug == "battery-replacement")
        )
        assert battery is not None
        assert battery.is_active is False

        baneshwor = session.scalar(select(Area).where(Area.name == "New Baneshwor"))
        assert baneshwor is not None
        assert baneshwor.is_active is False


def test_real_fixture_imports_cleanly_and_is_idempotent(
    client: TestClient,
    app: FastAPI,
) -> None:
    fixture = load_fixture(SEED_PATH)

    first = _import(app, fixture)

    assert first.brands_created == len(fixture.brands)
    assert first.models_created == sum(len(brand.models) for brand in fixture.brands)
    assert first.categories_created == len(fixture.repair_categories)
    assert first.districts_created == len(fixture.districts)
    assert first.areas_created == sum(len(district.areas) for district in fixture.districts)

    second = _import(app, fixture)

    assert second.brands_updated == 0
    assert second.models_updated == 0
    assert second.categories_updated == 0
    assert second.districts_updated == 0
    assert second.areas_updated == 0
    assert second.brands_deactivated == 0
    assert second.models_deactivated == 0
    assert second.categories_deactivated == 0
    assert second.districts_deactivated == 0
    assert second.areas_deactivated == 0
