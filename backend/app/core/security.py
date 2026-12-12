import contextlib
import hashlib
import secrets
from dataclasses import dataclass
from datetime import datetime, timedelta
from functools import lru_cache
from uuid import UUID, uuid4

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, UnsupportedParametersError, VerificationError

from app.core.clock import utc_now
from app.core.config import Settings

JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_TYPE = "access"  # noqa: S105 - token type, not a secret


class InvalidAccessTokenError(Exception):
    """Raised when an access token is malformed, expired, or has wrong claims."""


@dataclass(frozen=True)
class AccessToken:
    token: str
    expires_at: datetime


class PasswordService:
    """Argon2id password hashing with recorded parameters.

    Parameters: 64 MiB memory, 3 iterations, parallelism 4, 32-byte hash and
    16-byte salt. These are verified on login and upgraded when they change.
    """

    def __init__(self) -> None:
        self._hasher = PasswordHasher(
            time_cost=3,
            memory_cost=65_536,
            parallelism=4,
            hash_len=32,
            salt_len=16,
        )
        self._dummy_hash = self._hasher.hash(secrets.token_urlsafe(32))

    def hash(self, password: str) -> str:
        return self._hasher.hash(password)

    def verify(self, password_hash: str | None, password: str) -> bool:
        if not password_hash:
            self.verify_dummy(password)
            return False
        try:
            return self._hasher.verify(password_hash, password)
        except (VerificationError, InvalidHashError, UnsupportedParametersError):
            return False

    def verify_dummy(self, password: str) -> None:
        """Performs a verification against a throwaway hash for unknown accounts."""

        with contextlib.suppress(
            VerificationError,
            InvalidHashError,
            UnsupportedParametersError,
        ):
            self._hasher.verify(self._dummy_hash, password)

    def needs_rehash(self, password_hash: str) -> bool:
        return self._hasher.check_needs_rehash(password_hash)


@lru_cache
def get_password_service() -> PasswordService:
    return PasswordService()


class TokenService:
    """Creates and validates short-lived HS256 access tokens."""

    def __init__(self, settings: Settings) -> None:
        self._secret = settings.jwt_secret.get_secret_value()
        self._issuer = settings.jwt_issuer
        self._audience = settings.jwt_audience
        self._ttl_seconds = settings.access_token_ttl_seconds

    def create_access_token(self, user_id: UUID) -> AccessToken:
        issued_at = utc_now()
        expires_at = issued_at + timedelta(seconds=self._ttl_seconds)
        payload = {
            "sub": str(user_id),
            "jti": uuid4().hex,
            "typ": ACCESS_TOKEN_TYPE,
            "iss": self._issuer,
            "aud": self._audience,
            "iat": int(issued_at.timestamp()),
            "exp": int(expires_at.timestamp()),
        }
        token = jwt.encode(payload, self._secret, algorithm=JWT_ALGORITHM)
        return AccessToken(token=token, expires_at=expires_at)

    def decode_access_token(self, token: str) -> UUID:
        try:
            payload = jwt.decode(
                token,
                self._secret,
                algorithms=[JWT_ALGORITHM],
                audience=self._audience,
                issuer=self._issuer,
                options={"require": ["sub", "jti", "typ", "iss", "aud", "iat", "exp"]},
            )
        except jwt.PyJWTError as exc:
            raise InvalidAccessTokenError from exc

        if payload.get("typ") != ACCESS_TOKEN_TYPE:
            raise InvalidAccessTokenError
        try:
            return UUID(str(payload["sub"]))
        except (KeyError, TypeError, ValueError) as exc:
            raise InvalidAccessTokenError from exc


def generate_refresh_token() -> str:
    """Returns a 64-character URL-safe refresh token with 48 random bytes."""

    return secrets.token_urlsafe(48)


def hash_refresh_token(raw_token: str) -> str:
    """Returns the lowercase SHA-256 hex digest stored in PostgreSQL."""

    return hashlib.sha256(raw_token.encode("utf-8")).hexdigest()
