# ruff: noqa: E402, I001
"""Test configuration.

Environment variables must be set before importing the application module so
that module-level settings validation uses the test database and test secret.
"""

import os
from collections.abc import Iterator

os.environ.setdefault("APP_ENV", "test")
os.environ.setdefault(
    "DATABASE_URL",
    "postgresql+psycopg://repairquote_app:repairquote_dev_app@127.0.0.1:5432/repairquote_test",
)
os.environ.setdefault(
    "MIGRATION_DATABASE_URL",
    "postgresql+psycopg://repairquote_migrator:repairquote_dev_migrator@127.0.0.1:5432/repairquote_test",
)
os.environ.setdefault(
    "JWT_SECRET",
    "test-only-0123456789abcdef0123456789abcdef0123456789abcdef",
)
os.environ.setdefault("LOG_LEVEL", "WARNING")

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.core.config import Settings, get_settings
from app.main import create_app


@pytest.fixture()
def test_settings() -> Settings:
    get_settings.cache_clear()
    return get_settings()


@pytest.fixture()
def app(test_settings: Settings) -> FastAPI:
    return create_app(test_settings)


@pytest.fixture()
def client(app: FastAPI) -> Iterator[TestClient]:
    with TestClient(app) as test_client:
        yield test_client
