from datetime import UTC, datetime, timedelta
from uuid import uuid4

import jwt
import pytest

from app.core.config import Settings
from app.core.security import (
    JWT_ALGORITHM,
    InvalidAccessTokenError,
    PasswordService,
    TokenService,
    generate_refresh_token,
    hash_refresh_token,
)


def _settings(
    *,
    jwt_issuer: str = "repairquote-api",
    jwt_audience: str = "repairquote-mobile",
) -> Settings:
    return Settings(
        _env_file=None,
        database_url="postgresql+psycopg://user:pass@127.0.0.1:5432/repairquote",
        jwt_secret="x" * 64,
        jwt_issuer=jwt_issuer,
        jwt_audience=jwt_audience,
    )


def test_password_hash_round_trip_and_rehash_detection() -> None:
    passwords = PasswordService()
    password_hash = passwords.hash("correct horse battery staple")

    assert password_hash.startswith("$argon2id$")
    assert passwords.verify(password_hash, "correct horse battery staple") is True
    assert passwords.verify(password_hash, "wrong password value") is False
    assert passwords.needs_rehash(password_hash) is False


def test_missing_hash_still_verifies_against_the_dummy_hash() -> None:
    passwords = PasswordService()

    assert passwords.verify(None, "anything at all") is False
    passwords.verify_dummy("anything at all")


def test_access_token_round_trip() -> None:
    service = TokenService(_settings())
    user_id = uuid4()

    access = service.create_access_token(user_id)

    assert service.decode_access_token(access.token) == user_id
    assert access.expires_at > datetime.now(UTC)


def test_expired_access_token_is_rejected(monkeypatch: pytest.MonkeyPatch) -> None:
    service = TokenService(_settings())
    past = datetime.now(UTC) - timedelta(hours=1)
    monkeypatch.setattr("app.core.security.utc_now", lambda: past)

    access = service.create_access_token(uuid4())

    with pytest.raises(InvalidAccessTokenError):
        service.decode_access_token(access.token)


def test_wrong_issuer_and_audience_are_rejected() -> None:
    user_id = uuid4()
    wrong_issuer = TokenService(_settings(jwt_issuer="another-service"))
    wrong_audience = TokenService(_settings(jwt_audience="another-client"))
    service = TokenService(_settings())

    for token in (
        wrong_issuer.create_access_token(user_id).token,
        wrong_audience.create_access_token(user_id).token,
    ):
        with pytest.raises(InvalidAccessTokenError):
            service.decode_access_token(token)


def test_non_access_token_type_is_rejected() -> None:
    settings = _settings()
    now = datetime.now(UTC)
    token = jwt.encode(
        {
            "sub": str(uuid4()),
            "jti": "test",
            "typ": "refresh",
            "iss": settings.jwt_issuer,
            "aud": settings.jwt_audience,
            "iat": int(now.timestamp()),
            "exp": int((now + timedelta(minutes=5)).timestamp()),
        },
        settings.jwt_secret.get_secret_value(),
        algorithm=JWT_ALGORITHM,
    )

    with pytest.raises(InvalidAccessTokenError):
        TokenService(settings).decode_access_token(token)


def test_refresh_tokens_are_random_and_only_hashes_are_stored() -> None:
    first = generate_refresh_token()
    second = generate_refresh_token()

    assert first != second
    assert len(first) >= 64
    assert len(hash_refresh_token(first)) == 64
    assert hash_refresh_token(first) != first
