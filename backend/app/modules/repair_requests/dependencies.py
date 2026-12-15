from collections.abc import Callable

from fastapi import Depends, Request
from sqlalchemy.orm import Session

from app.core.errors import AppError
from app.core.rate_limit import RateLimiter
from app.db.session import get_session
from app.modules.auth.dependencies import get_current_user
from app.modules.repair_requests.images import PrivateImageStorage
from app.modules.repair_requests.service import RepairRequestService
from app.modules.users.models import User


def get_repair_request_service(
    request: Request,
    session: Session = Depends(get_session),
) -> RepairRequestService:
    storage: PrivateImageStorage = request.app.state.image_storage
    return RepairRequestService(
        session=session,
        storage=storage,
        max_upload_bytes=request.app.state.settings.max_image_upload_bytes,
    )


def user_rate_limit(
    scope: str,
    *,
    limit: int,
    window_seconds: int,
) -> Callable[[Request, User], None]:
    """Builds a per-authenticated-user throttle dependency."""

    def dependency(
        request: Request,
        user: User = Depends(get_current_user),
    ) -> None:
        limiter: RateLimiter = request.app.state.rate_limiter
        retry_after = limiter.hit(
            f"{scope}:{user.id}",
            limit=limit,
            window_seconds=window_seconds,
        )
        if retry_after is not None:
            raise AppError(
                status_code=429,
                error_type="rate-limited",
                title="Too many requests",
                detail="Too many attempts. Try again later.",
                headers={"Retry-After": str(retry_after)},
            )

    return dependency
