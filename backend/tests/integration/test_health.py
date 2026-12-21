import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import AppEnvironment, Settings
from app.main import create_app


def _test_app(settings: Settings) -> FastAPI:
    app = create_app(settings)

    class EchoPayload(BaseModel):
        model_config = ConfigDict(extra="forbid")
        value: int

    @app.post("/_test/echo")
    def echo(payload: EchoPayload) -> dict[str, int]:
        return {"value": payload.value}

    @app.get("/_test/boom")
    def boom() -> None:
        raise RuntimeError("sensitive internal detail")

    return app


def test_healthz_returns_ok(client: TestClient) -> None:
    response = client.get("/healthz")

    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"
    assert body["service"]
    assert body["version"]
    assert response.headers["X-Request-ID"]


def test_healthz_accepts_a_valid_request_id(client: TestClient) -> None:
    response = client.get(
        "/healthz",
        headers={"X-Request-ID": "mobile-request_01:abc"},
    )

    assert response.status_code == 200
    assert response.headers["X-Request-ID"] == "mobile-request_01:abc"


@pytest.mark.parametrize(
    "incoming",
    ["bad id with spaces", "x" * 65, "<script>alert(1)</script>"],
)
def test_healthz_replaces_an_invalid_request_id(
    client: TestClient,
    incoming: str,
) -> None:
    response = client.get("/healthz", headers={"X-Request-ID": incoming})

    assert response.status_code == 200
    returned = response.headers["X-Request-ID"]
    assert returned != incoming
    assert len(returned) == 32


def test_security_headers_are_present(client: TestClient) -> None:
    response = client.get("/healthz")

    assert response.headers["X-Content-Type-Options"] == "nosniff"
    assert response.headers["X-Frame-Options"] == "DENY"
    assert response.headers["Referrer-Policy"] == "no-referrer"
    assert response.headers["Permissions-Policy"] == "camera=(), microphone=(), geolocation=()"
    assert response.headers["Cache-Control"] == "no-store"


def test_docs_and_openapi_are_disabled_outside_development_and_test(
    test_settings: Settings,
) -> None:
    app = _test_app(test_settings.model_copy(update={"app_env": AppEnvironment.staging}))

    with TestClient(app) as client:
        for path in ("/docs", "/openapi.json", "/redoc"):
            response = client.get(path)

            assert response.status_code == 404
            assert response.json()["type"] == "urn:repairquote:error:not-found"


def test_no_cors_headers_are_returned_for_cross_origin_callers(client: TestClient) -> None:
    headers = {
        "Origin": "https://evil.example",
        "Access-Control-Request-Method": "GET",
    }

    preflight = client.options("/healthz", headers=headers)
    simple = client.get("/healthz", headers={"Origin": "https://evil.example"})

    assert preflight.status_code == 405
    assert "access-control-allow-origin" not in preflight.headers
    assert "access-control-allow-origin" not in simple.headers


def test_readyz_returns_ready_when_database_check_succeeds(
    client: TestClient,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr("app.api.health.check_database", lambda engine: None)

    response = client.get("/readyz")

    assert response.status_code == 200
    assert response.json() == {
        "status": "ready",
        "checks": {"database": "ok"},
    }


def test_readyz_returns_503_without_leaking_database_details(
    client: TestClient,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    def fail(_engine: object) -> None:
        raise SQLAlchemyError("postgres password=secret")

    monkeypatch.setattr("app.api.health.check_database", fail)

    response = client.get("/readyz")

    assert response.status_code == 503
    assert response.headers["content-type"].startswith("application/problem+json")
    body = response.json()
    assert body["type"] == "urn:repairquote:error:service-unavailable"
    assert "password" not in response.text
    assert body["request_id"]


def test_not_found_uses_problem_details(client: TestClient) -> None:
    response = client.get("/does-not-exist")

    assert response.status_code == 404
    assert response.headers["content-type"].startswith("application/problem+json")
    body = response.json()
    assert body["status"] == 404
    assert body["type"] == "urn:repairquote:error:not-found"
    assert body["instance"] == "/does-not-exist"
    assert body["request_id"] == response.headers["X-Request-ID"]


def test_wrong_method_uses_problem_details(client: TestClient) -> None:
    response = client.post("/healthz")

    assert response.status_code == 405
    assert response.headers["allow"] == "GET"
    assert response.headers["content-type"].startswith("application/problem+json")


def test_declared_body_over_limit_is_rejected(client: TestClient) -> None:
    response = client.post("/healthz", content=b"x" * 1_048_577)

    assert response.status_code == 413
    body = response.json()
    assert body["type"] == "urn:repairquote:error:request-too-large"
    assert body["request_id"] == response.headers["X-Request-ID"]


def test_validation_errors_include_field_details(
    test_settings: Settings,
) -> None:
    app = _test_app(test_settings)

    with TestClient(app) as client:
        response = client.post("/_test/echo", json={"value": "not-an-integer"})

    assert response.status_code == 422
    body = response.json()
    assert body["type"] == "urn:repairquote:error:validation-error"
    assert body["errors"][0]["field"] == "value"
    assert body["errors"][0]["code"] == "int_parsing"


def test_unknown_input_fields_are_rejected(test_settings: Settings) -> None:
    app = _test_app(test_settings)

    with TestClient(app) as client:
        response = client.post(
            "/_test/echo",
            json={"value": 1, "is_platform_admin": True},
        )

    assert response.status_code == 422
    body = response.json()
    assert body["errors"][0]["field"] == "is_platform_admin"
    assert body["errors"][0]["code"] == "extra_forbidden"


def test_unhandled_errors_return_generic_problem_details(
    test_settings: Settings,
) -> None:
    app = _test_app(test_settings)

    with TestClient(app, raise_server_exceptions=False) as client:
        response = client.get("/_test/boom")

    assert response.status_code == 500
    body = response.json()
    assert body["type"] == "urn:repairquote:error:internal-error"
    assert body["request_id"]
    assert response.headers["X-Request-ID"] == body["request_id"]
    assert "sensitive internal detail" not in response.text
