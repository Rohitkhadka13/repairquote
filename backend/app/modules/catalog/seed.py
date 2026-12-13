import re
from pathlib import Path

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

_SLUG_PATTERN = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")


def _non_blank(value: str) -> str:
    normalized = value.strip()
    if not normalized:
        raise ValueError("must not be blank")
    return normalized


class _StrictModel(BaseModel):
    model_config = ConfigDict(extra="forbid")


class ModelSeed(_StrictModel):
    name: str = Field(min_length=1, max_length=120)
    release_year: int | None = Field(default=None, ge=1990, le=2100)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        return _non_blank(value)


class BrandSeed(_StrictModel):
    name: str = Field(min_length=1, max_length=80)
    slug: str = Field(min_length=1, max_length=80)
    models: list[ModelSeed] = Field(min_length=1)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        return _non_blank(value)

    @field_validator("slug")
    @classmethod
    def normalize_slug(cls, value: str) -> str:
        normalized = value.strip().lower()
        if not _SLUG_PATTERN.fullmatch(normalized):
            raise ValueError("must use lowercase letters, digits, and single hyphens")
        return normalized

    @model_validator(mode="after")
    def unique_model_names(self) -> "BrandSeed":
        names = [model.name.casefold() for model in self.models]
        if len(names) != len(set(names)):
            raise ValueError("model names must be unique within a brand")
        return self


class RepairCategorySeed(_StrictModel):
    name: str = Field(min_length=1, max_length=80)
    slug: str = Field(min_length=1, max_length=80)
    description: str | None = Field(default=None, max_length=500)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        return _non_blank(value)

    @field_validator("slug")
    @classmethod
    def normalize_slug(cls, value: str) -> str:
        normalized = value.strip().lower()
        if not _SLUG_PATTERN.fullmatch(normalized):
            raise ValueError("must use lowercase letters, digits, and single hyphens")
        return normalized

    @field_validator("description")
    @classmethod
    def normalize_description(cls, value: str | None) -> str | None:
        if value is None:
            return None
        normalized = value.strip()
        return normalized or None


class AreaSeed(_StrictModel):
    name: str = Field(min_length=1, max_length=120)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        return _non_blank(value)


class DistrictSeed(_StrictModel):
    name: str = Field(min_length=1, max_length=80)
    areas: list[AreaSeed] = Field(min_length=1)

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        return _non_blank(value)

    @model_validator(mode="after")
    def unique_area_names(self) -> "DistrictSeed":
        names = [area.name.casefold() for area in self.areas]
        if len(names) != len(set(names)):
            raise ValueError("area names must be unique within a district")
        return self


class CatalogFixture(_StrictModel):
    """A versioned catalogue seed file.

    Natural keys are stable across imports: brand/category slugs, district
    names, and names within a brand or district. Rows that disappear from a
    fixture are deactivated, never deleted.
    """

    version: str = Field(min_length=1, max_length=40)
    brands: list[BrandSeed] = Field(min_length=1)
    repair_categories: list[RepairCategorySeed] = Field(min_length=1)
    districts: list[DistrictSeed] = Field(min_length=1)

    @model_validator(mode="after")
    def unique_natural_keys(self) -> "CatalogFixture":
        brand_names = [brand.name.casefold() for brand in self.brands]
        brand_slugs = [brand.slug for brand in self.brands]
        category_names = [category.name.casefold() for category in self.repair_categories]
        category_slugs = [category.slug for category in self.repair_categories]
        district_names = [district.name.casefold() for district in self.districts]

        if len(brand_names) != len(set(brand_names)):
            raise ValueError("brand names must be unique")
        if len(brand_slugs) != len(set(brand_slugs)):
            raise ValueError("brand slugs must be unique")
        if len(category_names) != len(set(category_names)):
            raise ValueError("repair category names must be unique")
        if len(category_slugs) != len(set(category_slugs)):
            raise ValueError("repair category slugs must be unique")
        if len(district_names) != len(set(district_names)):
            raise ValueError("district names must be unique")
        return self


def load_fixture(path: Path) -> CatalogFixture:
    return CatalogFixture.model_validate_json(path.read_text(encoding="utf-8"))
