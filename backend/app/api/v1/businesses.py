from fastapi import APIRouter, Depends

from app.modules.auth.dependencies import get_current_user
from app.modules.businesses.dependencies import get_business_service
from app.modules.businesses.schemas import BusinessCreateRequest, BusinessResponse
from app.modules.businesses.service import BusinessService
from app.modules.users.models import User

router = APIRouter(prefix="/businesses", tags=["businesses"])


@router.post("", response_model=BusinessResponse, status_code=201)
def create_business(
    data: BusinessCreateRequest,
    user: User = Depends(get_current_user),
    service: BusinessService = Depends(get_business_service),
) -> BusinessResponse:
    business = service.create(user, data)
    return BusinessResponse.from_model(business)
