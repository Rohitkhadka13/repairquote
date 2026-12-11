import logging
from typing import Literal

from fastapi import APIRouter, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from sqlalchemy import text
from sqlalchemy.engine import Engine
from sqlalchemy.exc import SQLAlchemyError

from app.core.problem_details import (
    PROBLEM_MEDIA_TYPE,
    ProblemDetails,
    problem_response,
)

logger = logging.getLogger(__name__)

router = APIRouter(tags=["health"])


class HealthResponse(BaseModel):
    status: Literal["ok"] = "ok"
    service: str
    version: str


class ReadinessResponse(BaseModel):
    status: Literal["ready"] = "ready"
    checks: dict[str, str]


def check_database(engine: Engine) -> None:
    with engine.connect() as connection:
        connection.execute(text("SELECT 1"))


@router.get("/healthz", response_model=HealthResponse, summary="Liveness check")
def healthz(request: Request) -> HealthResponse:
    settings = request.app.state.settings
    return HealthResponse(
        service=settings.app_name,
        version=settings.app_version,
    )


@router.get(
    "/readyz",
    response_model=ReadinessResponse,
    summary="Readiness check",
    responses={
        503: {
            "model": ProblemDetails,
            "content": {PROBLEM_MEDIA_TYPE: {}},
        },
    },
)
def readyz(request: Request) -> ReadinessResponse | JSONResponse:
    try:
        check_database(request.app.state.engine)
    except SQLAlchemyError:
        logger.warning(
            "database_readiness_check_failed",
            extra={"event": "readiness_failed"},
            exc_info=True,
        )
        return problem_response(
            status_code=503,
            title="Service unavailable",
            detail="The database is not available.",
            error_type="service-unavailable",
            request=request,
        )

    return ReadinessResponse(checks={"database": "ok"})
