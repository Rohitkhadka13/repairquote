from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, File, Query, Request, Response, UploadFile
from fastapi.responses import FileResponse

from app.core.errors import AppError
from app.modules.auth.dependencies import get_current_user
from app.modules.quotes.dependencies import get_quote_service
from app.modules.quotes.schemas import CustomerQuoteListResponse, CustomerQuoteResponse
from app.modules.quotes.service import QuoteService
from app.modules.repair_requests.dependencies import (
    get_repair_request_service,
    user_rate_limit,
)
from app.modules.repair_requests.images import PrivateImageStorage
from app.modules.repair_requests.models import RepairRequestImage, RepairRequestStatus
from app.modules.repair_requests.schemas import (
    RepairRequestCreate,
    RepairRequestListResponse,
    RepairRequestResponse,
    RepairRequestUpdate,
    RequestImageResponse,
)
from app.modules.repair_requests.service import RepairRequestService
from app.modules.users.models import User

router = APIRouter(prefix="/repair-requests", tags=["repair-requests"])

_create_limit = user_rate_limit("request-create", limit=5, window_seconds=86_400)
_upload_limit = user_rate_limit("image-upload", limit=20, window_seconds=3_600)
_read_limit = user_rate_limit("image-read", limit=120, window_seconds=3_600)

Limit = Annotated[int, Query(ge=1, le=50)]
Offset = Annotated[int, Query(ge=0)]


@router.post("", response_model=RepairRequestResponse, status_code=201)
def create_repair_request(
    data: RepairRequestCreate,
    response: Response,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
    _: None = Depends(_create_limit),
) -> RepairRequestResponse:
    request, existed = service.create(user, data)
    if existed:
        response.status_code = 200
    return RepairRequestResponse.from_model(request)


@router.get("", response_model=RepairRequestListResponse)
def list_repair_requests(
    status: RepairRequestStatus | None = None,
    limit: Limit = 20,
    offset: Offset = 0,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
) -> RepairRequestListResponse:
    items, total = service.list_owned(
        user,
        status=status,
        limit=limit,
        offset=offset,
    )
    return RepairRequestListResponse(
        items=[RepairRequestResponse.from_model(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/{request_id}", response_model=RepairRequestResponse)
def get_repair_request(
    request_id: UUID,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
) -> RepairRequestResponse:
    request = service.get_owned(user, request_id)
    return RepairRequestResponse.from_model(request)


@router.get("/{request_id}/quotes", response_model=CustomerQuoteListResponse)
def list_request_quotes(
    request_id: UUID,
    limit: Limit = 20,
    offset: Offset = 0,
    user: User = Depends(get_current_user),
    service: QuoteService = Depends(get_quote_service),
) -> CustomerQuoteListResponse:
    items, total = service.list_for_request(
        user,
        request_id,
        limit=limit,
        offset=offset,
    )
    return CustomerQuoteListResponse(
        items=[CustomerQuoteResponse.from_model(item) for item in items],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.patch("/{request_id}", response_model=RepairRequestResponse)
def update_repair_request(
    request_id: UUID,
    data: RepairRequestUpdate,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
) -> RepairRequestResponse:
    request = service.update(user, request_id, data)
    return RepairRequestResponse.from_model(request)


@router.post("/{request_id}/submit", response_model=RepairRequestResponse)
def submit_repair_request(
    request_id: UUID,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
) -> RepairRequestResponse:
    request = service.submit(user, request_id)
    return RepairRequestResponse.from_model(request)


@router.post("/{request_id}/cancel", response_model=RepairRequestResponse)
def cancel_repair_request(
    request_id: UUID,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
) -> RepairRequestResponse:
    request = service.cancel(user, request_id)
    return RepairRequestResponse.from_model(request)


@router.post(
    "/{request_id}/images",
    response_model=RequestImageResponse,
    status_code=201,
)
def upload_request_image(
    request_id: UUID,
    request: Request,
    file: Annotated[UploadFile, File()],
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
    _: None = Depends(_upload_limit),
) -> RequestImageResponse:
    max_upload_bytes = request.app.state.settings.max_image_upload_bytes
    raw = file.file.read(max_upload_bytes + 1)
    image = service.add_image(user, request_id, raw)
    return RequestImageResponse.from_model(request_id, image)


@router.delete("/{request_id}/images/{image_id}", status_code=204)
def delete_request_image(
    request_id: UUID,
    image_id: UUID,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
) -> Response:
    service.delete_image(user, request_id, image_id)
    return Response(status_code=204)


@router.get("/{request_id}/images/{image_id}")
def get_request_image(
    request_id: UUID,
    image_id: UUID,
    request: Request,
    user: User = Depends(get_current_user),
    service: RepairRequestService = Depends(get_repair_request_service),
    _: None = Depends(_read_limit),
) -> FileResponse:
    image: RepairRequestImage = service.get_image(user, request_id, image_id)
    storage: PrivateImageStorage = request.app.state.image_storage
    path = storage.path_for(image.storage_key)
    if not path.is_file():
        raise AppError(
            status_code=404,
            error_type="not-found",
            title="Not found",
            detail="The requested image was not found.",
        )
    return FileResponse(
        path,
        media_type="image/jpeg",
        headers={
            "Cache-Control": "private, no-store",
            "Content-Disposition": "inline",
        },
    )
