import logging
from collections.abc import Mapping

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.core.problem_details import (
    ProblemFieldError,
    problem_response,
)

logger = logging.getLogger(__name__)

_HTTP_TITLES = {
    400: "Bad request",
    401: "Unauthorized",
    403: "Forbidden",
    404: "Not found",
    405: "Method not allowed",
    409: "Conflict",
    413: "Request too large",
    415: "Unsupported media type",
    422: "Validation failed",
    429: "Too many requests",
    500: "Internal server error",
    503: "Service unavailable",
}

_HTTP_ERROR_TYPES = {
    400: "bad-request",
    401: "unauthorized",
    403: "forbidden",
    404: "not-found",
    405: "method-not-allowed",
    409: "conflict",
    413: "request-too-large",
    415: "unsupported-media-type",
    422: "validation-error",
    429: "rate-limited",
    500: "internal-error",
    503: "service-unavailable",
}


class AppError(Exception):
    """Base class for expected, safe application failures."""

    def __init__(
        self,
        *,
        status_code: int,
        error_type: str,
        title: str,
        detail: str,
        errors: list[ProblemFieldError] | None = None,
        headers: Mapping[str, str] | None = None,
    ) -> None:
        super().__init__(detail)
        self.status_code = status_code
        self.error_type = error_type
        self.title = title
        self.detail = detail
        self.errors = errors
        self.headers = headers


def _request_id(request: Request) -> str | None:
    return getattr(request.state, "request_id", None)


def register_exception_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def handle_app_error(request: Request, exc: AppError) -> JSONResponse:
        return problem_response(
            status_code=exc.status_code,
            title=exc.title,
            detail=exc.detail,
            error_type=exc.error_type,
            request=request,
            errors=exc.errors,
            headers=exc.headers,
        )

    @app.exception_handler(RequestValidationError)
    async def handle_validation_error(
        request: Request,
        exc: RequestValidationError,
    ) -> JSONResponse:
        errors = []
        for error in exc.errors():
            location = [
                str(part) for part in error.get("loc", ()) if part not in {"body", "query", "path"}
            ]
            errors.append(
                ProblemFieldError(
                    field=".".join(location) if location else "request",
                    code=str(error.get("type", "invalid")),
                    message=str(error.get("msg", "Invalid value")),
                )
            )

        return problem_response(
            status_code=422,
            title="Validation failed",
            detail="The request contains invalid fields.",
            error_type="validation-error",
            request=request,
            errors=errors,
        )

    @app.exception_handler(StarletteHTTPException)
    async def handle_http_error(
        request: Request,
        exc: StarletteHTTPException,
    ) -> JSONResponse:
        title = _HTTP_TITLES.get(exc.status_code, "Request failed")
        error_type = _HTTP_ERROR_TYPES.get(exc.status_code, "request-failed")
        detail = exc.detail if isinstance(exc.detail, str) else title

        return problem_response(
            status_code=exc.status_code,
            title=title,
            detail=detail,
            error_type=error_type,
            request=request,
            headers=exc.headers,
        )

    @app.exception_handler(Exception)
    async def handle_unhandled_error(
        request: Request,
        exc: Exception,
    ) -> JSONResponse:
        logger.exception(
            "unhandled_exception",
            extra={
                "event": "unhandled_exception",
                "request_id": _request_id(request),
            },
        )
        return problem_response(
            status_code=500,
            title="Internal server error",
            detail=("An unexpected error occurred. Quote the request ID when contacting support."),
            error_type="internal-error",
            request=request,
        )
