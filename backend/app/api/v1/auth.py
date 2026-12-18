from fastapi import APIRouter, Depends, Response
from sqlalchemy.orm import Session

from app.core.rate_limit import rate_limit
from app.db.session import get_session
from app.modules.auth.dependencies import (
    get_auth_service,
    get_current_user,
    get_platform,
)
from app.modules.auth.schemas import (
    AuthResponse,
    LoginRequest,
    LogoutRequest,
    MeResponse,
    RefreshRequest,
    RegisterRequest,
    ShopSummary,
    UserResponse,
)
from app.modules.auth.service import AuthService, IssuedSession
from app.modules.businesses.eligibility import owned_business_for_user
from app.modules.users.models import User

router = APIRouter(prefix="/auth", tags=["auth"])

_login_limit = rate_limit("login", limit=5, window_seconds=60)
_registration_limit = rate_limit("registration", limit=3, window_seconds=3600)
_refresh_limit = rate_limit("refresh", limit=30, window_seconds=60)


def _auth_response(issued: IssuedSession) -> AuthResponse:
    return AuthResponse(
        access_token=issued.access_token,
        expires_in=issued.access_expires_in,
        refresh_token=issued.refresh_token,
        refresh_expires_in=issued.refresh_expires_in,
        user=UserResponse.model_validate(issued.user),
    )


@router.post(
    "/register",
    response_model=AuthResponse,
    status_code=201,
    dependencies=[Depends(_registration_limit)],
)
def register(
    data: RegisterRequest,
    platform: str | None = Depends(get_platform),
    service: AuthService = Depends(get_auth_service),
) -> AuthResponse:
    return _auth_response(service.register(data, platform=platform))


@router.post(
    "/login",
    response_model=AuthResponse,
    dependencies=[Depends(_login_limit)],
)
def login(
    data: LoginRequest,
    platform: str | None = Depends(get_platform),
    service: AuthService = Depends(get_auth_service),
) -> AuthResponse:
    return _auth_response(service.login(data, platform=platform))


@router.post(
    "/refresh",
    response_model=AuthResponse,
    dependencies=[Depends(_refresh_limit)],
)
def refresh(
    data: RefreshRequest,
    platform: str | None = Depends(get_platform),
    service: AuthService = Depends(get_auth_service),
) -> AuthResponse:
    return _auth_response(service.refresh(data.refresh_token, platform=platform))


@router.post("/logout", status_code=204)
def logout(
    data: LogoutRequest,
    service: AuthService = Depends(get_auth_service),
) -> Response:
    service.logout(data.refresh_token)
    return Response(status_code=204)


@router.post("/logout-all", status_code=204)
def logout_all(
    current_user: User = Depends(get_current_user),
    service: AuthService = Depends(get_auth_service),
) -> Response:
    service.logout_all(current_user)
    return Response(status_code=204)


@router.get("/me", response_model=MeResponse)
def me(
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> MeResponse:
    business = owned_business_for_user(session, current_user.id)
    shop = ShopSummary.model_validate(business) if business is not None else None
    return MeResponse(
        user=UserResponse.model_validate(current_user),
        shop=shop,
    )
