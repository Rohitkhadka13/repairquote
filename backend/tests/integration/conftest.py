from collections.abc import Callable, Iterator

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text

from app.core.config import Settings
from tests.integration.auth_helpers import DEFAULT_PASSWORD


@pytest.fixture(autouse=True)
def clean_database_tables(test_settings: Settings) -> Iterator[None]:
    engine = create_engine(
        test_settings.migration_database_url or test_settings.database_url,
        pool_pre_ping=True,
    )

    def truncate() -> None:
        with engine.begin() as connection:
            connection.execute(
                text(
                    "TRUNCATE TABLE notifications, quote_status_history, "
                    "repair_request_status_history, quotes, "
                    "business_service_areas, business_repair_categories, "
                    "business_locations, business_members, businesses, "
                    "repair_request_images, repair_requests, areas, "
                    "districts, device_models, device_brands, repair_categories, "
                    "refresh_tokens, users "
                    "RESTART IDENTITY CASCADE"
                )
            )

    truncate()
    yield
    truncate()
    engine.dispose()


@pytest.fixture(autouse=True)
def reset_rate_limiter(app: FastAPI) -> Iterator[None]:
    limiter = app.state.rate_limiter
    limiter.clear()
    yield
    limiter.clear()


@pytest.fixture()
def register_user(client: TestClient) -> Callable[..., dict[str, object]]:
    def register(
        *,
        email: str = "consumer@example.com",
        password: str = DEFAULT_PASSWORD,
        full_name: str = "Sita Sharma",
        phone: str | None = "+9779812345678",
    ) -> dict[str, object]:
        payload: dict[str, object] = {
            "full_name": full_name,
            "email": email,
            "password": password,
        }
        if phone is not None:
            payload["phone"] = phone
        response = client.post("/api/v1/auth/register", json=payload)
        assert response.status_code == 201, response.text
        body: dict[str, object] = response.json()
        return body

    return register


@pytest.fixture()
def auth_header() -> Callable[[dict[str, object]], dict[str, str]]:
    def header(auth: dict[str, object]) -> dict[str, str]:
        return {"Authorization": f"Bearer {auth['access_token']}"}

    return header
