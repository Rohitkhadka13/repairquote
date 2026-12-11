import pytest
from pydantic import ValidationError

from app.core.config import AppEnvironment, Settings


def _settings(
    *,
    app_env: AppEnvironment = AppEnvironment.development,
    jwt_secret: str = "x" * 40,
    database_url: str = "postgresql+psycopg://user:pass@127.0.0.1:5432/repairquote",
    log_level: str = "INFO",
) -> Settings:
    return Settings(
        _env_file=None,
        app_env=app_env,
        jwt_secret=jwt_secret,
        database_url=database_url,
        log_level=log_level,
    )


def test_development_settings_enable_docs() -> None:
    settings = _settings(app_env=AppEnvironment.development)

    assert settings.docs_enabled is True
    assert settings.app_env is AppEnvironment.development


def test_production_disables_docs_and_accepts_a_real_secret() -> None:
    settings = _settings(
        app_env=AppEnvironment.production,
        jwt_secret="a" * 64,
    )

    assert settings.docs_enabled is False


def test_production_rejects_the_development_secret() -> None:
    with pytest.raises(ValidationError, match="JWT_SECRET must be replaced"):
        _settings(
            app_env=AppEnvironment.production,
            jwt_secret="dev-only-" + "a" * 40,
        )


def test_secret_must_be_long_enough() -> None:
    with pytest.raises(ValidationError):
        _settings(jwt_secret="too-short")


def test_database_url_must_use_psycopg_three() -> None:
    with pytest.raises(ValidationError, match="postgresql\\+psycopg"):
        _settings(database_url="postgresql://user:pass@127.0.0.1:5432/repairquote")


def test_log_level_is_normalized() -> None:
    settings = _settings(log_level="debug")

    assert settings.log_level == "DEBUG"


def test_invalid_log_level_is_rejected() -> None:
    with pytest.raises(ValidationError, match="must be DEBUG"):
        _settings(log_level="verbose")
