import re

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.core.errors import AppError
from app.core.security import InvalidAccessTokenError
from app.db.session import get_session
from app.modules.auth.service import AuthService
from app.modules.users.models import User, UserStatus

_bearer = HTTPBearer(auto_error=False)
_PLATFORM_PATTERN = re.compile(r"^[a-z0-9._-]{1,40}$")


def _unauthorized(detail: str) -> AppError:
    return AppError(
        status_code=401,
        error_type="unauthorized",
        title="Unauthorized",
        detail=detail,
        headers={"WWW-Authenticate": "Bearer"},
    )


def get_platform(request: Request) -> str | None:
    value = request.headers.get("X-Client-Platform")
    if value is None:
        return None
    normalized = value.strip().lower()
    return normalized if _PLATFORM_PATTERN.fullmatch(normalized) else None


def get_auth_service(
    request: Request,
    session: Session = Depends(get_session),
) -> AuthService:
    return AuthService(
        session=session,
        settings=request.app.state.settings,
        passwords=request.app.state.password_service,
        tokens=request.app.state.token_service,
    )


def get_current_user(
    request: Request,
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    session: Session = Depends(get_session),
) -> User:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise _unauthorized("Authentication is required.")

    try:
        user_id = request.app.state.token_service.decode_access_token(credentials.credentials)
    except InvalidAccessTokenError as exc:
        raise _unauthorized("Your session is invalid or has expired.") from exc

    client_ip = request.client.host if request.client is not None else "unknown"
    retry_after = request.app.state.rate_limiter.hit(
        f"authenticated:{client_ip}",
        limit=120,
        window_seconds=60,
    )
    if retry_after is not None:
        raise AppError(
            status_code=429,
            error_type="rate-limited",
            title="Too many requests",
            detail="Too many requests. Try again later.",
            headers={"Retry-After": str(retry_after)},
        )

    user = session.get(User, user_id)
    if user is None or user.deleted_at is not None:
        raise _unauthorized("Your session is invalid or has expired.")
    if user.status != UserStatus.active:
        raise AppError(
            status_code=403,
            error_type="forbidden",
            title="Forbidden",
            detail="This account is suspended.",
        )
    return user
