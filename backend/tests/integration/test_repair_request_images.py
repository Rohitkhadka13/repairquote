import hashlib
import io
from pathlib import Path
from typing import Any
from uuid import UUID, uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient
from PIL import Image
from sqlalchemy import select

from app.modules.repair_requests.models import RepairRequestImage
from tests.integration.catalog_helpers import CatalogIds, seed_catalog
from tests.integration.repair_request_helpers import (
    API,
    complete_draft,
    create_draft,
    image_bytes,
    upload_image,
)


def _seed(app: FastAPI) -> CatalogIds:
    with app.state.session_factory() as session:
        return seed_catalog(session)


def _headers(auth: dict[str, Any]) -> dict[str, str]:
    return {"Authorization": f"Bearer {auth['access_token']}"}


def _image_rows(app: FastAPI, request_id: str) -> list[RepairRequestImage]:
    with app.state.session_factory() as session:
        return list(
            session.scalars(
                select(RepairRequestImage)
                .where(RepairRequestImage.request_id == UUID(request_id))
                .order_by(RepairRequestImage.position)
            ).all()
        )


def test_upload_reencodes_bounds_and_strips_metadata(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)

    response = upload_image(
        client,
        headers,
        draft["id"],
        image_bytes(size=(2000, 1200), exif=True),
        filename="private-name.jpg",
    )

    assert response.status_code == 201, response.text
    body = response.json()
    assert body["content_type"] == "image/jpeg"
    assert (body["width"], body["height"]) == (1600, 960)
    assert body["byte_size"] > 0
    assert body["url"].startswith(f"{API}/{draft['id']}/images/")
    assert "storage_key" not in str(body)
    assert "private-name" not in str(body)

    detail = client.get(f"{API}/{draft['id']}", headers=headers).json()
    assert detail["image_count"] == 1
    assert detail["images"][0]["id"] == body["id"]

    served = client.get(body["url"], headers=headers)
    assert served.status_code == 200
    assert served.headers["Content-Type"].startswith("image/jpeg")
    assert served.headers["X-Content-Type-Options"] == "nosniff"
    assert served.headers["Cache-Control"] == "private, no-store"
    assert served.headers["Content-Disposition"] == "inline"

    with Image.open(io.BytesIO(served.content)) as stored:
        assert stored.format == "JPEG"
        assert (stored.width, stored.height) == (1600, 960)
        assert len(stored.getexif()) == 0

    rows = _image_rows(app, draft["id"])
    assert len(rows) == 1
    image = rows[0]
    assert image.storage_key not in body["url"]
    assert image.position == 1
    assert image.sha256 == hashlib.sha256(served.content).hexdigest()
    path: Path = app.state.image_storage.path_for(image.storage_key)
    assert path.is_file()
    assert path.stat().st_mode & 0o777 == 0o600
    assert not (app.state.image_storage.root / "public").exists()


def test_upload_verifies_content_not_filename_or_declared_type(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)

    png = io.BytesIO()
    Image.new("RGBA", (800, 600), (10, 100, 200, 80)).save(png, format="PNG")

    response = upload_image(
        client,
        headers,
        draft["id"],
        png.getvalue(),
        content_type="text/html",
        filename="payload.html",
    )

    assert response.status_code == 201, response.text
    assert response.json()["content_type"] == "image/jpeg"
    served = client.get(response.json()["url"], headers=headers)
    assert served.status_code == 200
    with Image.open(io.BytesIO(served.content)) as stored:
        assert stored.format == "JPEG"


def test_three_image_limit_and_position_reuse(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)

    uploaded = []
    for _ in range(3):
        response = upload_image(client, headers, draft["id"], image_bytes())
        assert response.status_code == 201, response.text
        uploaded.append(response.json())

    fourth = upload_image(client, headers, draft["id"], image_bytes())
    assert fourth.status_code == 422
    assert fourth.json()["errors"][0]["code"] == "too-many-images"

    detail = client.get(f"{API}/{draft['id']}", headers=headers).json()
    assert detail["image_count"] == 3
    assert len(detail["images"]) == 3

    removed = client.delete(
        f"{API}/{draft['id']}/images/{uploaded[1]['id']}",
        headers=headers,
    )
    assert removed.status_code == 204
    rows = _image_rows(app, draft["id"])
    assert [row.position for row in rows] == [1, 3]

    replacement = upload_image(client, headers, draft["id"], image_bytes())
    assert replacement.status_code == 201
    assert [row.position for row in _image_rows(app, draft["id"])] == [1, 2, 3]

    detail = client.get(f"{API}/{draft['id']}", headers=headers).json()
    assert detail["image_count"] == 3


def test_image_delete_removes_row_and_private_file(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)
    uploaded = upload_image(client, headers, draft["id"], image_bytes()).json()
    image = _image_rows(app, draft["id"])[0]
    path = app.state.image_storage.path_for(image.storage_key)
    assert path.exists()

    response = client.delete(
        f"{API}/{draft['id']}/images/{uploaded['id']}",
        headers=headers,
    )

    assert response.status_code == 204
    assert not path.exists()
    assert _image_rows(app, draft["id"]) == []
    missing = client.get(uploaded["url"], headers=headers)
    assert missing.status_code == 404


def test_images_are_owner_only(client: TestClient, app: FastAPI, register_user: Any) -> None:
    ids = _seed(app)
    owner = register_user()
    other = register_user(email="other@example.com")
    owner_headers = _headers(owner)
    other_headers = _headers(other)
    draft = create_draft(client, owner_headers, ids)
    uploaded = upload_image(client, owner_headers, draft["id"], image_bytes()).json()

    other_get = client.get(uploaded["url"], headers=other_headers)
    other_upload = upload_image(client, other_headers, draft["id"], image_bytes())
    other_delete = client.delete(
        f"{API}/{draft['id']}/images/{uploaded['id']}",
        headers=other_headers,
    )
    unknown_request = upload_image(client, owner_headers, str(uuid4()), image_bytes())
    unknown_image = client.get(
        f"{API}/{draft['id']}/images/{uuid4()}",
        headers=owner_headers,
    )

    for response in (other_get, other_upload, other_delete, unknown_request, unknown_image):
        assert response.status_code == 404
        assert "storage" not in response.text.lower()

    assert client.get(uploaded["url"], headers=owner_headers).status_code == 200


def test_submitted_request_keeps_images_readable_but_immutable(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = complete_draft(client, headers, ids)
    uploaded = upload_image(client, headers, draft["id"], image_bytes()).json()
    assert client.post(f"{API}/{draft['id']}/submit", headers=headers).status_code == 200

    add = upload_image(client, headers, draft["id"], image_bytes())
    remove = client.delete(
        f"{API}/{draft['id']}/images/{uploaded['id']}",
        headers=headers,
    )
    read = client.get(uploaded["url"], headers=headers)

    assert add.status_code == 409
    assert remove.status_code == 409
    assert read.status_code == 200


def test_upload_rejects_invalid_and_excessive_content(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)
    endpoint = f"{API}/{draft['id']}/images"

    unauthenticated = client.post(
        endpoint,
        files={"file": ("x.jpg", image_bytes(), "image/jpeg")},
    )
    text = upload_image(client, headers, draft["id"], b"not an image")

    gif = io.BytesIO()
    Image.new("RGB", (20, 20), (0, 0, 0)).save(gif, format="GIF")
    gif_response = upload_image(client, headers, draft["id"], gif.getvalue())

    # Pillow CVE-2026-137940 involves ImageMath over crafted mode-I TIFF input;
    # TIFF is not an accepted upload format.
    tiff = io.BytesIO()
    Image.new("I", (1, 1), -2147483648).save(tiff, format="TIFF")
    tiff_response = upload_image(client, headers, draft["id"], tiff.getvalue())

    svg = upload_image(
        client,
        headers,
        draft["id"],
        b'<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>',
    )
    corrupt = upload_image(client, headers, draft["id"], b"\xff\xd8\xff\xe0broken")
    empty = upload_image(client, headers, draft["id"], b"")

    wide = io.BytesIO()
    Image.new("RGB", (12_001, 1), (0, 0, 0)).save(wide, format="PNG")
    oversized_dimensions = upload_image(client, headers, draft["id"], wide.getvalue())

    oversized_raw = upload_image(
        client,
        headers,
        draft["id"],
        b"x" * (8_388_609),
    )

    assert unauthenticated.status_code == 401
    for response in (text, gif_response, tiff_response, svg, corrupt):
        assert response.status_code == 415, response.text
    assert tiff_response.json()["errors"][0]["code"] == "unsupported-format"
    assert empty.status_code == 422
    assert oversized_dimensions.status_code == 422
    assert oversized_dimensions.json()["errors"][0]["code"] == "image-too-large"
    assert oversized_raw.status_code == 413

    assert _image_rows(app, draft["id"]) == []


def test_declared_multipart_body_over_limit_is_rejected(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    draft = create_draft(client, headers, ids)
    limit = app.state.settings.max_multipart_body_bytes

    response = client.post(
        f"{API}/{draft['id']}/images",
        content=b"x" * (limit + 1),
        headers={**headers, "Content-Type": "multipart/form-data; boundary=abc"},
    )

    assert response.status_code == 413
    assert response.json()["type"].endswith("request-too-large")


def test_upload_and_read_have_per_user_limits(
    client: TestClient,
    app: FastAPI,
    register_user: Any,
    auth_header: Any,
) -> None:
    ids = _seed(app)
    auth = register_user()
    headers = auth_header(auth)
    user_id = auth["user"]["id"]
    draft = create_draft(client, headers, ids)
    uploaded = upload_image(client, headers, draft["id"], image_bytes()).json()

    limiter = app.state.rate_limiter
    # The successful upload above already consumed one of the 20 hourly slots.
    for _ in range(19):
        assert limiter.hit(f"image-upload:{user_id}", limit=20, window_seconds=3_600) is None
    upload_limited = upload_image(client, headers, draft["id"], image_bytes())

    for _ in range(120):
        assert limiter.hit(f"image-read:{user_id}", limit=120, window_seconds=3_600) is None
    read_limited = client.get(uploaded["url"], headers=headers)

    assert upload_limited.status_code == 429
    assert int(upload_limited.headers["Retry-After"]) > 0
    assert read_limited.status_code == 429
    assert int(read_limited.headers["Retry-After"]) > 0
