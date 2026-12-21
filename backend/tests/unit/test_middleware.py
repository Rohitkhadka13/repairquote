from collections.abc import Iterator

import pytest
from fastapi import FastAPI, File, UploadFile
from fastapi.testclient import TestClient
from pydantic import BaseModel

from app.core.errors import register_exception_handlers
from app.core.middleware import BodySizeLimitMiddleware, RequestContextMiddleware


class _EchoPayload(BaseModel):
    value: str


def _build_app(*, max_body_bytes: int = 100, max_multipart_bytes: int = 400) -> FastAPI:
    app = FastAPI()
    register_exception_handlers(app)
    app.add_middleware(
        BodySizeLimitMiddleware,
        max_body_bytes=max_body_bytes,
        max_multipart_body_bytes=max_multipart_bytes,
    )
    app.add_middleware(RequestContextMiddleware)

    @app.post("/_echo")
    def echo(payload: _EchoPayload) -> dict[str, int]:
        return {"length": len(payload.value)}

    @app.post("/_upload")
    async def upload(file: UploadFile = File(...)) -> dict[str, int]:
        return {"size": len(await file.read())}

    return app


def _chunks(total_bytes: int, chunk_size: int = 64) -> Iterator[bytes]:
    remaining = total_bytes
    while remaining > 0:
        size = min(chunk_size, remaining)
        yield b"a" * size
        remaining -= size


def _chunk_bytes(data: bytes, chunk_size: int = 64) -> Iterator[bytes]:
    for start in range(0, len(data), chunk_size):
        yield data[start : start + chunk_size]


def _multipart_body(file_bytes: int) -> bytes:
    return (
        b"--boundary\r\n"
        b'Content-Disposition: form-data; name="file"; filename="sample.bin"\r\n'
        b"Content-Type: application/octet-stream\r\n\r\n"
        + b"a" * file_bytes
        + b"\r\n--boundary--\r\n"
    )


def test_chunked_json_body_at_limit_is_accepted() -> None:
    app = _build_app(max_body_bytes=100)

    def payload() -> Iterator[bytes]:
        yield b'{"value":"'
        yield b"a" * 80
        yield b'"}'

    with TestClient(app) as client:
        response = client.post(
            "/_echo",
            content=payload(),
            headers={"Content-Type": "application/json"},
        )

    assert response.status_code == 200
    assert response.json() == {"length": 80}


def test_chunked_json_body_over_limit_returns_problem_details() -> None:
    app = _build_app(max_body_bytes=100)

    def payload() -> Iterator[bytes]:
        yield b'{"value":"'
        yield from _chunks(200)
        yield b'"}'

    with TestClient(app) as client:
        response = client.post(
            "/_echo",
            content=payload(),
            headers={"Content-Type": "application/json"},
        )

    assert response.status_code == 413
    assert response.headers["connection"] == "close"
    assert response.headers["content-type"].startswith("application/problem+json")
    assert response.headers["X-Request-ID"] == response.json()["request_id"]
    body = response.json()
    assert body["type"] == "urn:repairquote:error:request-too-large"
    assert body["detail"] == "The request body exceeds the allowed size."
    assert "a" * 20 not in response.text


def test_chunked_json_body_with_understated_content_length_is_rejected() -> None:
    app = _build_app(max_body_bytes=100)

    with TestClient(app) as client:
        response = client.post(
            "/_echo",
            content=_chunks(200),
            headers={
                "Content-Type": "application/json",
                "Content-Length": "10",
            },
        )

    assert response.status_code == 413
    assert response.json()["type"] == "urn:repairquote:error:request-too-large"


def test_invalid_content_length_returns_bad_request() -> None:
    app = _build_app()

    with TestClient(app) as client:
        response = client.post(
            "/_echo",
            content=b'{"value":"ok"}',
            headers={
                "Content-Type": "application/json",
                "Content-Length": "not-a-number",
            },
        )

    assert response.status_code == 400
    assert response.json()["type"] == "urn:repairquote:error:bad-request"


def test_chunked_multipart_body_over_limit_returns_problem_details() -> None:
    app = _build_app(max_body_bytes=100, max_multipart_bytes=400)
    multipart = _multipart_body(file_bytes=600)

    with TestClient(app) as client:
        response = client.post(
            "/_upload",
            content=_chunk_bytes(multipart),
            headers={"Content-Type": "multipart/form-data; boundary=boundary"},
        )

    assert response.status_code == 413
    assert response.headers["connection"] == "close"
    assert response.json()["type"] == "urn:repairquote:error:request-too-large"


def test_chunked_multipart_body_at_limit_is_accepted() -> None:
    app = _build_app(max_body_bytes=100, max_multipart_bytes=400)
    multipart = _multipart_body(file_bytes=250)
    assert len(multipart) < 400

    with TestClient(app) as client:
        response = client.post(
            "/_upload",
            content=_chunk_bytes(multipart),
            headers={"Content-Type": "multipart/form-data; boundary=boundary"},
        )

    assert response.status_code == 200
    assert response.json() == {"size": 250}


@pytest.mark.parametrize("declared_length", ["401", "10000"])
def test_declared_multipart_body_over_limit_returns_problem_details(
    declared_length: str,
) -> None:
    app = _build_app(max_body_bytes=100, max_multipart_bytes=400)
    multipart = _multipart_body(file_bytes=250)

    with TestClient(app) as client:
        response = client.post(
            "/_upload",
            content=multipart,
            headers={
                "Content-Type": "multipart/form-data; boundary=boundary",
                "Content-Length": declared_length,
            },
        )

    assert response.status_code == 413
    assert response.json()["type"] == "urn:repairquote:error:request-too-large"
