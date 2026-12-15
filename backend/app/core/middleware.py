import logging
import re
import time
import uuid

from starlette.middleware.base import BaseHTTPMiddleware, RequestResponseEndpoint
from starlette.requests import Request
from starlette.responses import Response
from starlette.types import ASGIApp

from app.core.logging import request_id_var
from app.core.problem_details import problem_response

logger = logging.getLogger(__name__)

_REQUEST_ID_PATTERN = re.compile(r"^[A-Za-z0-9._:-]{1,64}$")


class RequestContextMiddleware(BaseHTTPMiddleware):
    """Assigns a request ID, measures duration, and emits one structured log."""

    async def dispatch(
        self,
        request: Request,
        call_next: RequestResponseEndpoint,
    ) -> Response:
        incoming = request.headers.get("X-Request-ID")
        request_id = (
            incoming
            if incoming is not None and _REQUEST_ID_PATTERN.fullmatch(incoming)
            else uuid.uuid4().hex
        )

        token = request_id_var.set(request_id)
        request.state.request_id = request_id
        started = time.perf_counter()
        status_code = 500

        try:
            response = await call_next(request)
            status_code = response.status_code
            response.headers["X-Request-ID"] = request_id
            return response
        finally:
            duration_ms = round((time.perf_counter() - started) * 1000, 1)
            logger.info(
                "request_completed",
                extra={
                    "event": "http_request",
                    "method": request.method,
                    "path": request.url.path,
                    "status_code": status_code,
                    "duration_ms": duration_ms,
                },
            )
            request_id_var.reset(token)


class BodySizeLimitMiddleware(BaseHTTPMiddleware):
    """Rejects declared request bodies above the configured limit.

    Multipart uploads have a larger, separately configured allowance. Streaming
    reads inside the image pipeline enforce the per-image cap even when a
    request omits Content-Length.
    """

    def __init__(
        self,
        app: ASGIApp,
        max_body_bytes: int,
        max_multipart_body_bytes: int,
    ) -> None:
        super().__init__(app)
        self.max_body_bytes = max_body_bytes
        self.max_multipart_body_bytes = max_multipart_body_bytes

    async def dispatch(
        self,
        request: Request,
        call_next: RequestResponseEndpoint,
    ) -> Response:
        if request.method in {"POST", "PUT", "PATCH"}:
            content_length = request.headers.get("content-length")
            if content_length is not None:
                try:
                    declared_length = int(content_length)
                except ValueError:
                    return problem_response(
                        status_code=400,
                        title="Bad request",
                        detail="The Content-Length header is invalid.",
                        error_type="bad-request",
                        request=request,
                    )
                content_type = request.headers.get("content-type", "")
                limit = (
                    self.max_multipart_body_bytes
                    if content_type.lower().startswith("multipart/form-data")
                    else self.max_body_bytes
                )
                if declared_length > limit:
                    return problem_response(
                        status_code=413,
                        title="Request too large",
                        detail="The request body exceeds the allowed size.",
                        error_type="request-too-large",
                        request=request,
                        headers={"Connection": "close"},
                    )

        return await call_next(request)


class SecurityHeadersMiddleware(BaseHTTPMiddleware):
    """Applies baseline response headers. TLS/HSTS termination is at the proxy."""

    async def dispatch(
        self,
        request: Request,
        call_next: RequestResponseEndpoint,
    ) -> Response:
        response = await call_next(request)
        response.headers.setdefault("X-Content-Type-Options", "nosniff")
        response.headers.setdefault("X-Frame-Options", "DENY")
        response.headers.setdefault("Referrer-Policy", "no-referrer")
        response.headers.setdefault(
            "Permissions-Policy",
            "camera=(), microphone=(), geolocation=()",
        )
        response.headers.setdefault("Cache-Control", "no-store")
        return response
