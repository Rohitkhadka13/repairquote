from dataclasses import dataclass
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.modules.catalog.models import (
    Area,
    DeviceBrand,
    DeviceModel,
    District,
    RepairCategory,
)
from app.modules.catalog.seed import (
    BrandSeed,
    CatalogFixture,
    DistrictSeed,
    RepairCategorySeed,
)


@dataclass
class ImportSummary:
    version: str
    brands_created: int = 0
    brands_updated: int = 0
    brands_deactivated: int = 0
    models_created: int = 0
    models_updated: int = 0
    models_deactivated: int = 0
    categories_created: int = 0
    categories_updated: int = 0
    categories_deactivated: int = 0
    districts_created: int = 0
    districts_updated: int = 0
    districts_deactivated: int = 0
    areas_created: int = 0
    areas_updated: int = 0
    areas_deactivated: int = 0

    def describe(self) -> str:
        parts = [
            f"fixture {self.version}",
            f"brands {self.brands_created} created / {self.brands_updated} updated / "
            f"{self.brands_deactivated} deactivated",
            f"models {self.models_created} created / {self.models_updated} updated / "
            f"{self.models_deactivated} deactivated",
            f"categories {self.categories_created} created / "
            f"{self.categories_updated} updated / {self.categories_deactivated} deactivated",
            f"districts {self.districts_created} created / "
            f"{self.districts_updated} updated / {self.districts_deactivated} deactivated",
            f"areas {self.areas_created} created / {self.areas_updated} updated / "
            f"{self.areas_deactivated} deactivated",
        ]
        return "Catalogue import: " + "; ".join(parts)


def _apply(record: object, changes: dict[str, object]) -> bool:
    changed = False
    for field, value in changes.items():
        if getattr(record, field) != value:
            setattr(record, field, value)
            changed = True
    return changed


class CatalogImporter:
    """Creates, updates, and deactivates catalogue rows from a versioned fixture."""

    def __init__(self, session: Session) -> None:
        self._session = session

    def import_fixture(self, fixture: CatalogFixture) -> ImportSummary:
        summary = ImportSummary(version=fixture.version)
        self._import_brands(fixture.brands, summary)
        self._import_categories(fixture.repair_categories, summary)
        self._import_districts(fixture.districts, summary)
        self._session.flush()
        return summary

    def _import_brands(
        self,
        seeds: list[BrandSeed],
        summary: ImportSummary,
    ) -> None:
        existing = {brand.slug: brand for brand in self._session.scalars(select(DeviceBrand)).all()}
        seen_ids: set[UUID] = set()

        for order, seed in enumerate(seeds):
            brand = existing.get(seed.slug)
            if brand is None:
                brand = DeviceBrand(
                    name=seed.name,
                    slug=seed.slug,
                    sort_order=order,
                )
                self._session.add(brand)
                self._session.flush()
                summary.brands_created += 1
            else:
                changed = _apply(
                    brand,
                    {
                        "name": seed.name,
                        "sort_order": order,
                        "is_active": True,
                    },
                )
                if changed:
                    summary.brands_updated += 1

            seen_ids.add(brand.id)
            self._import_models(brand, seed, summary)

        for brand in existing.values():
            if brand.id in seen_ids:
                continue
            if brand.is_active:
                brand.is_active = False
                summary.brands_deactivated += 1
            for model in self._session.scalars(
                select(DeviceModel).where(
                    DeviceModel.brand_id == brand.id,
                    DeviceModel.is_active.is_(True),
                )
            ).all():
                model.is_active = False
                summary.models_deactivated += 1

    def _import_models(
        self,
        brand: DeviceBrand,
        seed: BrandSeed,
        summary: ImportSummary,
    ) -> None:
        existing = {
            model.name: model
            for model in self._session.scalars(
                select(DeviceModel).where(DeviceModel.brand_id == brand.id)
            ).all()
        }
        seen_names: set[str] = set()

        for order, model_seed in enumerate(seed.models):
            seen_names.add(model_seed.name)
            model = existing.get(model_seed.name)
            if model is None:
                self._session.add(
                    DeviceModel(
                        brand_id=brand.id,
                        name=model_seed.name,
                        release_year=model_seed.release_year,
                        sort_order=order,
                    )
                )
                summary.models_created += 1
            else:
                changed = _apply(
                    model,
                    {
                        "release_year": model_seed.release_year,
                        "sort_order": order,
                        "is_active": True,
                    },
                )
                if changed:
                    summary.models_updated += 1

        for name, model in existing.items():
            if name not in seen_names and model.is_active:
                model.is_active = False
                summary.models_deactivated += 1

    def _import_categories(
        self,
        seeds: list[RepairCategorySeed],
        summary: ImportSummary,
    ) -> None:
        existing = {
            category.slug: category
            for category in self._session.scalars(select(RepairCategory)).all()
        }
        seen_ids: set[UUID] = set()

        for order, seed in enumerate(seeds):
            category = existing.get(seed.slug)
            if category is None:
                category = RepairCategory(
                    name=seed.name,
                    slug=seed.slug,
                    description=seed.description,
                    sort_order=order,
                )
                self._session.add(category)
                self._session.flush()
                summary.categories_created += 1
            else:
                changed = _apply(
                    category,
                    {
                        "name": seed.name,
                        "description": seed.description,
                        "sort_order": order,
                        "is_active": True,
                    },
                )
                if changed:
                    summary.categories_updated += 1
            seen_ids.add(category.id)

        for category in existing.values():
            if category.id in seen_ids:
                continue
            if category.is_active:
                category.is_active = False
                summary.categories_deactivated += 1

    def _import_districts(
        self,
        seeds: list[DistrictSeed],
        summary: ImportSummary,
    ) -> None:
        existing = {
            district.name: district for district in self._session.scalars(select(District)).all()
        }
        seen_ids: set[UUID] = set()

        for order, seed in enumerate(seeds):
            district = existing.get(seed.name)
            if district is None:
                district = District(
                    name=seed.name,
                    sort_order=order,
                )
                self._session.add(district)
                self._session.flush()
                summary.districts_created += 1
            else:
                changed = _apply(
                    district,
                    {
                        "sort_order": order,
                        "is_active": True,
                    },
                )
                if changed:
                    summary.districts_updated += 1

            seen_ids.add(district.id)
            self._import_areas(district, seed, summary)

        for district in existing.values():
            if district.id in seen_ids:
                continue
            if district.is_active:
                district.is_active = False
                summary.districts_deactivated += 1
            for area in self._session.scalars(
                select(Area).where(
                    Area.district_id == district.id,
                    Area.is_active.is_(True),
                )
            ).all():
                area.is_active = False
                summary.areas_deactivated += 1

    def _import_areas(
        self,
        district: District,
        seed: DistrictSeed,
        summary: ImportSummary,
    ) -> None:
        existing = {
            area.name: area
            for area in self._session.scalars(
                select(Area).where(Area.district_id == district.id)
            ).all()
        }
        seen_names: set[str] = set()

        for order, area_seed in enumerate(seed.areas):
            seen_names.add(area_seed.name)
            area = existing.get(area_seed.name)
            if area is None:
                self._session.add(
                    Area(
                        district_id=district.id,
                        name=area_seed.name,
                        sort_order=order,
                    )
                )
                summary.areas_created += 1
            else:
                changed = _apply(
                    area,
                    {
                        "sort_order": order,
                        "is_active": True,
                    },
                )
                if changed:
                    summary.areas_updated += 1

        for name, area in existing.items():
            if name not in seen_names and area.is_active:
                area.is_active = False
                summary.areas_deactivated += 1


def import_catalog(session: Session, fixture: CatalogFixture) -> ImportSummary:
    """Applies a fixture inside the caller's transaction.

    The caller decides whether to commit or roll back.
    """

    return CatalogImporter(session).import_fixture(fixture)
