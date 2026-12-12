from fastapi import APIRouter, Depends, Response

from app.modules.auth.dependencies import get_auth_service, get_current_user
from app.modules.auth.schemas import (
    ChangePasswordRequest,
    UpdateProfileRequest,
    UserResponse,
)
from app.modules.auth.service import AuthService
from app.modules.users.models import User

router = APIRouter(prefix="/users", tags=["users"])


@router.patch("/me", response_model=UserResponse)
def update_me(
    data: UpdateProfileRequest,
    current_user: User = Depends(get_current_user),
    service: AuthService = Depends(get_auth_service),
) -> UserResponse:
    user = service.update_profile(current_user, data)
    return UserResponse.model_validate(user)


@router.post("/me/change-password", status_code=204)
def change_password(
    data: ChangePasswordRequest,
    current_user: User = Depends(get_current_user),
    service: AuthService = Depends(get_auth_service),
) -> Response:
    service.change_password(current_user, data)
    return Response(status_code=204)
