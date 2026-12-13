from dataclasses import dataclass
from uuid import UUID

from sqlalchemy.orm import Session

from app.modules.catalog.models import (
    Area,
    DeviceBrand,
    DeviceModel,
    District,
    RepairCategory,
)


@dataclass(frozen=True)
class CatalogIds:
    samsung_id: UUID
    xiaomi_id: UUID
    inactive_brand_id: UUID
    galaxy_a15_id: UUID
    galaxy_s24_id: UUID
    inactive_model_id: UUID
    redmi_note_13_id: UUID
    nokia_g42_id: UUID
    screen_id: UUID
    battery_id: UUID
    inactive_category_id: UUID
    kathmandu_id: UUID
    lalitpur_id: UUID
    inactive_district_id: UUID
    thamel_id: UUID
    baneshwor_id: UUID
    inactive_area_id: UUID
    patan_id: UUID
    bhaktapur_area_id: UUID


def seed_catalog(session: Session) -> CatalogIds:
    samsung = DeviceBrand(name="Samsung", slug="samsung", sort_order=0)
    xiaomi = DeviceBrand(name="Xiaomi", slug="xiaomi", sort_order=1)
    nokia = DeviceBrand(name="Nokia", slug="nokia", sort_order=2, is_active=False)
    session.add_all([samsung, xiaomi, nokia])
    session.flush()

    galaxy_a15 = DeviceModel(
        brand_id=samsung.id,
        name="Galaxy A15",
        release_year=2023,
        sort_order=0,
    )
    galaxy_s24 = DeviceModel(
        brand_id=samsung.id,
        name="Galaxy S24",
        release_year=2024,
        sort_order=1,
    )
    galaxy_a05 = DeviceModel(
        brand_id=samsung.id,
        name="Galaxy A05",
        release_year=2023,
        sort_order=2,
        is_active=False,
    )
    redmi_note_13 = DeviceModel(
        brand_id=xiaomi.id,
        name="Redmi Note 13",
        release_year=2024,
        sort_order=0,
    )
    nokia_g42 = DeviceModel(
        brand_id=nokia.id,
        name="G42 5G",
        release_year=2023,
        sort_order=0,
    )
    session.add_all([galaxy_a15, galaxy_s24, galaxy_a05, redmi_note_13, nokia_g42])

    screen = RepairCategory(
        name="Screen replacement",
        slug="screen-replacement",
        description="Cracked glass.",
        sort_order=0,
    )
    battery = RepairCategory(
        name="Battery replacement",
        slug="battery-replacement",
        description="Fast draining.",
        sort_order=1,
    )
    water = RepairCategory(
        name="Water damage",
        slug="water-damage",
        description="Liquid exposure.",
        sort_order=2,
        is_active=False,
    )
    session.add_all([screen, battery, water])

    kathmandu = District(name="Kathmandu", sort_order=0)
    lalitpur = District(name="Lalitpur", sort_order=1)
    bhaktapur = District(name="Bhaktapur", sort_order=2, is_active=False)
    session.add_all([kathmandu, lalitpur, bhaktapur])
    session.flush()

    thamel = Area(district_id=kathmandu.id, name="Thamel", sort_order=0)
    baneshwor = Area(district_id=kathmandu.id, name="New Baneshwor", sort_order=1)
    chabahil = Area(
        district_id=kathmandu.id,
        name="Chabahil",
        sort_order=2,
        is_active=False,
    )
    patan = Area(district_id=lalitpur.id, name="Patan", sort_order=0)
    bhaktapur_area = Area(
        district_id=bhaktapur.id,
        name="Bhaktapur Durbar Square",
        sort_order=0,
    )
    session.add_all([thamel, baneshwor, chabahil, patan, bhaktapur_area])
    session.flush()
    session.commit()

    return CatalogIds(
        samsung_id=samsung.id,
        xiaomi_id=xiaomi.id,
        inactive_brand_id=nokia.id,
        galaxy_a15_id=galaxy_a15.id,
        galaxy_s24_id=galaxy_s24.id,
        inactive_model_id=galaxy_a05.id,
        redmi_note_13_id=redmi_note_13.id,
        nokia_g42_id=nokia_g42.id,
        screen_id=screen.id,
        battery_id=battery.id,
        inactive_category_id=water.id,
        kathmandu_id=kathmandu.id,
        lalitpur_id=lalitpur.id,
        inactive_district_id=bhaktapur.id,
        thamel_id=thamel.id,
        baneshwor_id=baneshwor.id,
        inactive_area_id=chabahil.id,
        patan_id=patan.id,
        bhaktapur_area_id=bhaktapur_area.id,
    )
