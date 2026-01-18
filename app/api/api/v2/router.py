from fastapi import APIRouter
from api.api.v2.endpoints import health, users

router = APIRouter()
router.include_router(health.router)
router.include_router(users.router, prefix="/users")
