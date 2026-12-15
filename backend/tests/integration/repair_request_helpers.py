import io
from typing import Any
from uuid import uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient
from PIL import Image

from tests.integration.catalog_helpers import CatalogIds, seed_catalog

API = "/api/v1/repair-requests"


def seed(app: FastAPI) -> CatalogIds:
    with app.state.session_factory() as session:
        return seed_catalog(session)


def create_draft(
    client: TestClient,
    headers: dict[str, str],
    ids: CatalogIds,
    *,
    category: bool = False,
    description: bool = False,
    area: bool = False,
    client_request_id: str | None = None,
    device_model_id: str | None = None,
    custom_device_label: str | None = None,
) -> dict[str, Any]:
    payload: dict[str, object] = {
        "client_request_id": client_request_id or str(uuid4()),
    }
    if custom_device_label is not None:
        payload["custom_device_label"] = custom_device_label
    else:
        payload["device_model_id"] = device_model_id or str(ids.galaxy_a15_id)
    if category:
        payload["repair_category_id"] = str(ids.screen_id)
    if description:
        payload["description"] = "Cracked screen on the top-right corner."
    if area:
        payload["area_id"] = str(ids.thamel_id)

    response = client.post(API, json=payload, headers=headers)
    assert response.status_code == 201, response.text
    body: dict[str, Any] = response.json()
    return body


def complete_draft(
    client: TestClient,
    headers: dict[str, str],
    ids: CatalogIds,
) -> dict[str, Any]:
    draft = create_draft(client, headers, ids, category=True, description=True, area=True)
    return draft


def image_bytes(
    *,
    size: tuple[int, int] = (2000, 1200),
    format: str = "JPEG",
    color: tuple[int, int, int] = (200, 60, 50),
    exif: bool = False,
) -> bytes:
    image = Image.new("RGB", size, color)
    output = io.BytesIO()
    save_options: dict[str, object] = {}
    if exif:
        metadata = Image.Exif()
        metadata[0x010E] = "Private caption"
        save_options["exif"] = metadata
    image.save(output, format=format, **save_options)
    return output.getvalue()


def upload_image(
    client: TestClient,
    headers: dict[str, str],
    request_id: str,
    data: bytes,
    *,
    content_type: str = "image/jpeg",
    filename: str = "phone.jpg",
) -> Any:
    return client.post(
        f"{API}/{request_id}/images",
        files={"file": (filename, data, content_type)},
        headers=headers,
    )
