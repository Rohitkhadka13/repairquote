from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.router import router as root_router
from app.api.v1.router import router as v1_router
from app.core.config import Settings, get_settings
from app.core.email import UnconfiguredEmailSender
from app.core.errors import register_exception_handlers
from app.core.logging import configure_logging
from app.core.middleware import (
    BodySizeLimitMiddleware,
    RequestContextMiddleware,
    SecurityHeadersMiddleware,
)
from app.core.rate_limit import RateLimiter
from app.core.security import TokenService, get_password_service
from app.db.session import create_database_engine, create_session_factory
from app.modules.repair_requests.images import PrivateImageStorage


def create_app(settings: Settings | None = None) -> FastAPI:
    app_settings = settings or get_settings()
    configure_logging(app_settings.log_level)

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        engine = create_database_engine(app_settings)
        app.state.engine = engine
        app.state.session_factory = create_session_factory(engine)
        app.state.image_storage = PrivateImageStorage(app_settings.image_storage_dir)
        try:
            yield
        finally:
            engine.dispose()

    app = FastAPI(
        title=app_settings.app_name,
        version=app_settings.app_version,
        description="RepairQuote API for indicative repair estimates in Nepal.",
        lifespan=lifespan,
        docs_url="/docs" if app_settings.docs_enabled else None,
        redoc_url=None,
        openapi_url="/openapi.json" if app_settings.docs_enabled else None,
    )
    app.state.settings = app_settings
    app.state.password_service = get_password_service()
    app.state.token_service = TokenService(app_settings)
    app.state.rate_limiter = RateLimiter()
    app.state.email_sender = UnconfiguredEmailSender()

    # Last added is outermost: request context wraps headers and body limits.
    app.add_middleware(
        BodySizeLimitMiddleware,
        max_body_bytes=app_settings.max_request_body_bytes,
        max_multipart_body_bytes=app_settings.max_multipart_body_bytes,
    )
    app.add_middleware(SecurityHeadersMiddleware)
    app.add_middleware(RequestContextMiddleware)

    register_exception_handlers(app)
    app.include_router(root_router)
    app.include_router(v1_router, prefix=app_settings.api_v1_prefix)
    return app


app = create_app()
