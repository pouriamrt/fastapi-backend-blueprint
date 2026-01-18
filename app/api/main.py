from fastapi import FastAPI
from api.core.config import settings
from api.core.lifespan import lifespan
from api.api.v1.router import router as v1_router
from api.api.v2.router import router as v2_router
from api.exceptions.handlers import register_exception_handlers

def create_app() -> FastAPI:
    app = FastAPI(
        title="My Service",
        version=settings.VERSION,
        lifespan=lifespan,
    )

    app.include_router(v1_router, prefix="/api/v1")
    app.include_router(v2_router, prefix="/api/v2")

    register_exception_handlers(app)
    return app

app = create_app()
