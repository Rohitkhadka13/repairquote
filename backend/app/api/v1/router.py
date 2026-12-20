"""Version 1 API routes.

Feature routers are added here as their modules are implemented.
"""

from fastapi import APIRouter

from app.api.v1 import (
    auth,
    businesses,
    catalog,
    notifications,
    quotes,
    repair_requests,
    shop,
    users,
)

router = APIRouter()
router.include_router(auth.router)
router.include_router(businesses.router)
router.include_router(catalog.router)
router.include_router(notifications.router)
router.include_router(quotes.router)
router.include_router(repair_requests.router)
router.include_router(shop.router)
router.include_router(users.router)
