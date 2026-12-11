from collections.abc import Mapping

from fastapi import Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from app.core.logging import request_id_var

PROBLEM_MEDIA_TYPE = "application/problem+json"


class ProblemFieldError(BaseModel):
    field: str
    code: str
    message: str


class ProblemDetails(BaseModel):
    type: str
    title: str
    status: int
    detail: str
    instance: str | None = None
    request_id: str | None = None
    errors: list[ProblemFieldError] | None = None


def problem_response(
    *,
    status_code: int,
    title: str,
    detail: str,
    error_type: str,
    request: Request | None = None,
    request_id: str | None = None,
    errors: list[ProblemFieldError] | None = None,
    headers: Mapping[str, str] | None = None,
) -> JSONResponse:
    """Builds an RFC 9457 Problem Details response.

    Only safe, user-facing detail belongs here. Internal exception text must
    never be placed in a response.
    """

    if request_id is None and request is not None:
        request_id = getattr(request.state, "request_id", None)
    if request_id is None:
        request_id = request_id_var.get()

    problem = ProblemDetails(
        type=f"urn:repairquote:error:{error_type}",
        title=title,
        status=status_code,
        detail=detail,
        instance=request.url.path if request is not None else None,
        request_id=request_id,
        errors=errors,
    )

    response = JSONResponse(
        status_code=status_code,
        content=problem.model_dump(exclude_none=True),
        media_type=PROBLEM_MEDIA_TYPE,
        headers=dict(headers) if headers is not None else None,
    )
    if request_id:
        response.headers["X-Request-ID"] = request_id
    return response
