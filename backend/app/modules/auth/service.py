import logging
import math
from dataclasses import dataclass
from datetime import datetime, timedelta
from uuid import UUID, uuid4

from sqlalchemy import select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.clock import utc_now
from app.core.config import Settings
from app.core.errors import AppError
from app.core.security import (
    PasswordService,
    TokenService,
    generate_refresh_token,
    hash_refresh_token,
)
from app.modules.auth.schemas import (
    ChangePasswordRequest,
    LoginRequest,
    RegisterRequest,
    UpdateProfileRequest,
)
from app.modules.users.models import RefreshToken, User, UserStatus

logger = logging.getLogger(__name__)

GENERIC_LOGIN_ERROR = "Email or password is incorrect."
INVALID_SESSION_ERROR = "Your session has expired. Sign in again."
SUSPENDED_ACCOUNT_ERROR = "This account is suspended."


@dataclass(frozen=True)
class IssuedSession:
    access_token: str
    access_expires_in: int
    refresh_token: str
    refresh_expires_in: int
    user: User


def _invalid_credentials() -> AppError:
    return AppError(
        status_code=401,
        error_type="unauthorized",
        title="Unauthorized",
        detail=GENERIC_LOGIN_ERROR,
        headers={"WWW-Authenticate": "Bearer"},
    )


def _invalid_session() -> AppError:
    return AppError(
        status_code=401,
        error_type="unauthorized",
        title="Unauthorized",
        detail=INVALID_SESSION_ERROR,
        headers={"WWW-Authenticate": "Bearer"},
    )


def _throttled(retry_after: int) -> AppError:
    return AppError(
        status_code=429,
        error_type="rate-limited",
        title="Too many requests",
        detail="Too many attempts. Try again later.",
        headers={"Retry-After": str(retry_after)},
    )


def _suspended() -> AppError:
    return AppError(
        status_code=403,
        error_type="forbidden",
        title="Forbidden",
        detail=SUSPENDED_ACCOUNT_ERROR,
    )


class AuthService:
    def __init__(
        self,
        *,
        session: Session,
        settings: Settings,
        passwords: PasswordService,
        tokens: TokenService,
    ) -> None:
        self._session = session
        self._settings = settings
        self._passwords = passwords
        self._tokens = tokens

    def register(self, data: RegisterRequest, platform: str | None) -> IssuedSession:
        email = str(data.email)
        existing = self._session.scalar(select(User.id).where(User.email == email))
        if existing is not None:
            raise AppError(
                status_code=409,
                error_type="conflict",
                title="Conflict",
                detail="An account with this email already exists.",
            )

        user = User(
            email=email,
            password_hash=self._passwords.hash(data.password),
            full_name=data.full_name,
            phone=data.phone,
            status=UserStatus.active.value,
        )
        self._session.add(user)
        try:
            self._session.flush()
            issued = self._issue_session(user, platform=platform)
            self._session.commit()
        except IntegrityError as exc:
            self._session.rollback()
            raise AppError(
                status_code=409,
                error_type="conflict",
                title="Conflict",
                detail="An account with this email already exists.",
            ) from exc

        logger.info(
            "user_registered",
            extra={"event": "user_registered", "user_id": str(user.id)},
        )
        return issued

    def login(self, data: LoginRequest, platform: str | None) -> IssuedSession:
        email = str(data.email)
        user = self._session.scalar(select(User).where(User.email == email))
        now = utc_now()

        if (
            user is None
            or user.email is None
            or user.password_hash is None
            or user.deleted_at is not None
        ):
            self._passwords.verify_dummy(data.password)
            raise _invalid_credentials()

        if user.locked_until is not None and user.locked_until > now:
            locked_retry_after = max(
                1,
                math.ceil((user.locked_until - now).total_seconds()),
            )
            raise _throttled(locked_retry_after)

        if not self._passwords.verify(user.password_hash, data.password):
            failure_retry_after = self._record_failed_login(user, now)
            self._session.commit()
            if failure_retry_after is not None:
                raise _throttled(failure_retry_after)
            raise _invalid_credentials()

        if user.status != UserStatus.active:
            raise _suspended()

        if self._passwords.needs_rehash(user.password_hash):
            user.password_hash = self._passwords.hash(data.password)
        user.failed_login_count = 0
        user.locked_until = None
        user.last_login_at = now
        issued = self._issue_session(user, platform=platform)
        self._session.commit()

        logger.info(
            "login_succeeded",
            extra={"event": "login_succeeded", "user_id": str(user.id)},
        )
        return issued

    def refresh(self, raw_token: str, platform: str | None) -> IssuedSession:
        now = utc_now()
        token = self._session.scalar(
            select(RefreshToken)
            .where(RefreshToken.token_hash == hash_refresh_token(raw_token))
            .with_for_update()
        )
        if token is None:
            raise _invalid_session()

        if token.revoked_at is not None:
            self._revoke_family(token.family_id, now)
            self._session.commit()
            logger.warning(
                "refresh_token_reuse_detected",
                extra={
                    "event": "refresh_token_reuse_detected",
                    "user_id": str(token.user_id),
                },
            )
            raise _invalid_session()

        if token.expires_at <= now:
            token.revoked_at = now
            self._session.commit()
            raise _invalid_session()

        user = self._session.get(User, token.user_id)
        if user is None or user.deleted_at is not None:
            self._revoke_family(token.family_id, now)
            self._session.commit()
            raise _invalid_session()
        if user.status != UserStatus.active:
            self._revoke_family(token.family_id, now)
            self._session.commit()
            raise _suspended()

        issued = self._issue_session(
            user,
            platform=platform,
            family_id=token.family_id,
            now=now,
        )
        replacement = self._session.scalar(
            select(RefreshToken)
            .where(RefreshToken.token_hash == hash_refresh_token(issued.refresh_token))
            .with_for_update()
        )
        if replacement is None:  # pragma: no cover - guarded by the insert above
            raise RuntimeError("refresh token replacement was not persisted")
        token.revoked_at = now
        token.replaced_by_id = replacement.id
        self._session.commit()
        return issued

    def logout(self, raw_token: str) -> None:
        now = utc_now()
        token = self._session.scalar(
            select(RefreshToken)
            .where(RefreshToken.token_hash == hash_refresh_token(raw_token))
            .with_for_update()
        )
        if token is None or token.revoked_at is not None:
            return
        self._revoke_family(token.family_id, now)
        self._session.commit()
        logger.info(
            "session_logged_out",
            extra={"event": "session_logged_out", "user_id": str(token.user_id)},
        )

    def logout_all(self, user: User) -> None:
        self._revoke_all(user.id, utc_now())
        self._session.commit()
        logger.info(
            "all_sessions_logged_out",
            extra={"event": "all_sessions_logged_out", "user_id": str(user.id)},
        )

    def update_profile(self, user: User, data: UpdateProfileRequest) -> User:
        if "full_name" in data.model_fields_set and data.full_name is not None:
            user.full_name = data.full_name
        if "phone" in data.model_fields_set:
            user.phone = data.phone
        self._session.commit()
        return user

    def change_password(
        self,
        user: User,
        data: ChangePasswordRequest,
    ) -> None:
        if user.password_hash is None or not self._passwords.verify(
            user.password_hash,
            data.current_password,
        ):
            raise AppError(
                status_code=400,
                error_type="bad-request",
                title="Bad request",
                detail="Current password is incorrect.",
            )

        user.password_hash = self._passwords.hash(data.new_password)
        user.failed_login_count = 0
        user.locked_until = None
        self._revoke_all(user.id, utc_now())
        self._session.commit()
        logger.info(
            "password_changed",
            extra={"event": "password_changed", "user_id": str(user.id)},
        )

    def _issue_session(
        self,
        user: User,
        *,
        platform: str | None,
        family_id: UUID | None = None,
        now: datetime | None = None,
    ) -> IssuedSession:
        issued_at = now or utc_now()
        refresh_token = generate_refresh_token()
        expires_at = issued_at + timedelta(days=self._settings.refresh_token_ttl_days)
        self._session.add(
            RefreshToken(
                user_id=user.id,
                token_hash=hash_refresh_token(refresh_token),
                family_id=family_id or uuid4(),
                issued_at=issued_at,
                expires_at=expires_at,
                platform=platform,
            )
        )
        self._session.flush()

        access = self._tokens.create_access_token(user.id)
        return IssuedSession(
            access_token=access.token,
            access_expires_in=self._settings.access_token_ttl_seconds,
            refresh_token=refresh_token,
            refresh_expires_in=int((expires_at - issued_at).total_seconds()),
            user=user,
        )

    def _record_failed_login(self, user: User, now: datetime) -> int | None:
        failed_count = user.failed_login_count + 1
        user.failed_login_count = failed_count
        lock_duration = self._lock_duration(failed_count)
        if lock_duration is None:
            return None
        user.locked_until = now + lock_duration
        logger.warning(
            "login_locked",
            extra={"event": "login_locked", "user_id": str(user.id)},
        )
        return max(1, math.ceil(lock_duration.total_seconds()))

    @staticmethod
    def _lock_duration(failed_count: int) -> timedelta | None:
        if failed_count >= 15:
            return timedelta(hours=24)
        if failed_count >= 10:
            return timedelta(minutes=30)
        if failed_count >= 5:
            return timedelta(minutes=5)
        return None

    def _revoke_family(self, family_id: UUID, now: datetime) -> None:
        self._session.execute(
            update(RefreshToken)
            .where(
                RefreshToken.family_id == family_id,
                RefreshToken.revoked_at.is_(None),
            )
            .values(revoked_at=now)
        )

    def _revoke_all(self, user_id: UUID, now: datetime) -> None:
        self._session.execute(
            update(RefreshToken)
            .where(
                RefreshToken.user_id == user_id,
                RefreshToken.revoked_at.is_(None),
            )
            .values(revoked_at=now)
        )
