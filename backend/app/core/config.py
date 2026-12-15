from enum import StrEnum
from functools import lru_cache
from pathlib import Path

from pydantic import Field, SecretStr, field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class AppEnvironment(StrEnum):
    development = "development"
    test = "test"
    staging = "staging"
    production = "production"


class Settings(BaseSettings):
    """Validated application configuration.

    Values come from environment variables and an optional local `.env` file.
    Secrets are never read from source-controlled defaults.
    """

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
        case_sensitive=False,
    )

    app_name: str = "RepairQuote API"
    app_version: str = "0.1.0"
    app_env: AppEnvironment = AppEnvironment.development
    log_level: str = "INFO"
    api_v1_prefix: str = "/api/v1"

    database_url: str
    migration_database_url: str | None = None
    database_pool_size: int = Field(default=5, ge=1, le=20)
    database_max_overflow: int = Field(default=5, ge=0, le=20)
    database_connect_timeout_seconds: int = Field(default=5, ge=1, le=30)

    jwt_secret: SecretStr = Field(min_length=32)
    jwt_issuer: str = "repairquote-api"
    jwt_audience: str = "repairquote-mobile"
    access_token_ttl_seconds: int = Field(default=900, ge=60, le=3600)
    refresh_token_ttl_days: int = Field(default=30, ge=1, le=90)

    max_request_body_bytes: int = Field(
        default=1_048_576,
        ge=1024,
        le=8_388_608,
    )
    max_image_upload_bytes: int = Field(
        default=8_388_608,
        ge=1024,
        le=8_388_608,
    )
    max_multipart_body_bytes: int = Field(
        default=8_650_752,
        ge=2048,
        le=16_777_216,
    )
    image_storage_dir: Path = Path("var/private-images")

    @model_validator(mode="after")
    def validate_multipart_limit(self) -> "Settings":
        if self.max_multipart_body_bytes <= self.max_image_upload_bytes:
            raise ValueError("MAX_MULTIPART_BODY_BYTES must exceed MAX_IMAGE_UPLOAD_BYTES")
        return self

    @field_validator("database_url", "migration_database_url")
    @classmethod
    def validate_postgres_url(cls, value: str | None) -> str | None:
        if value is None:
            return None
        if not value.startswith("postgresql+psycopg://"):
            raise ValueError("must use the postgresql+psycopg:// driver")
        return value

    @field_validator("log_level")
    @classmethod
    def validate_log_level(cls, value: str) -> str:
        normalized = value.upper()
        allowed = {"DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"}
        if normalized not in allowed:
            raise ValueError("must be DEBUG, INFO, WARNING, ERROR, or CRITICAL")
        return normalized

    @model_validator(mode="after")
    def validate_production_secret(self) -> "Settings":
        if self.app_env is AppEnvironment.production:
            secret = self.jwt_secret.get_secret_value()
            if secret.startswith(("dev-only-", "test-only-")):
                raise ValueError("JWT_SECRET must be replaced before production")
        return self

    @property
    def docs_enabled(self) -> bool:
        return self.app_env in {AppEnvironment.development, AppEnvironment.test}


@lru_cache
def get_settings() -> Settings:
    return Settings()
