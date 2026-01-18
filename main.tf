terraform {
  required_version = ">= 1.5.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = ">= 2.4.0"
    }
  }
}

provider "local" {}

variable "project_name" {
  type    = string
  default = "app"
}

locals {
  root = abspath(var.project_name)

  dirs = [
    local.root,
    "${local.root}/api",
    "${local.root}/api/core",
    "${local.root}/api/api",
    "${local.root}/api/api/v1",
    "${local.root}/api/api/v1/endpoints",
    "${local.root}/api/api/v2",
    "${local.root}/api/api/v2/endpoints",
    "${local.root}/api/schemas",
    "${local.root}/api/models",
    "${local.root}/api/services",
    "${local.root}/api/repositories",
    "${local.root}/api/db",
    "${local.root}/api/db/migrations",
    "${local.root}/api/integrations",
    "${local.root}/api/middleware",
    "${local.root}/api/exceptions",
    "${local.root}/api/background",
    "${local.root}/api/utils",
    "${local.root}/scripts",
    "${local.root}/tests/api/v1",
    "${local.root}/tests/api/v2",
  ]
}

resource "terraform_data" "mkdirs" {
  provisioner "local-exec" {
    command     = join("; ", [for d in local.dirs : "New-Item -ItemType Directory -Force -Path '${d}' -ErrorAction SilentlyContinue | Out-Null"])
    interpreter = ["powershell", "-Command"]
  }
}

resource "local_file" "files" {
  for_each = {
    "README.md" = <<EOF
# app

Production-grade FastAPI app:
- versioned APIs (v1, v2)
- Invoke for scripts
- clean layering
EOF

    ".env.example" = <<EOF
ENV=dev
VERSION=0.1.0
DATABASE_URL=sqlite+aiosqlite:///./dev.db
LOG_LEVEL=INFO
EOF

    "invoke.yaml" = "run:\n  echo: true\n"

    "pyproject.toml" = <<EOF
[project]
name = "app"
version = "0.1.0"
requires-python = ">=3.11"
dependencies = [
  "fastapi>=0.110",
  "uvicorn[standard]>=0.27",
  "pydantic-settings>=2.0",
  "invoke>=2.2",
]

[project.optional-dependencies]
dev = [
  "pytest>=8",
  "httpx>=0.27",
  "ruff>=0.6",
]
EOF

    "api/main.py" = <<EOF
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
EOF

    "api/core/config.py" = <<EOF
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    ENV: str = "dev"
    VERSION: str = "0.1.0"
    DATABASE_URL: str
    LOG_LEVEL: str = "INFO"

    class Config:
        env_file = ".env"

settings = Settings()
EOF

    "api/core/lifespan.py" = <<EOF
from contextlib import asynccontextmanager
from fastapi import FastAPI

@asynccontextmanager
async def lifespan(app: FastAPI):
    yield
EOF

    "api/exceptions/handlers.py" = <<EOF
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

def register_exception_handlers(app: FastAPI):
    @app.exception_handler(Exception)
    async def handler(request: Request, exc: Exception):
        return JSONResponse(
            status_code=500,
            content={"error": "internal_server_error"},
        )
EOF

    "api/api/v1/router.py" = <<EOF
from fastapi import APIRouter
from api.api.v1.endpoints import health, users

router = APIRouter()
router.include_router(health.router)
router.include_router(users.router, prefix="/users")
EOF

    "api/api/v2/router.py" = <<EOF
from fastapi import APIRouter
from api.api.v2.endpoints import health, users

router = APIRouter()
router.include_router(health.router)
router.include_router(users.router, prefix="/users")
EOF

    "api/api/v1/endpoints/health.py" = <<EOF
from fastapi import APIRouter
router = APIRouter()

@router.get("/healthz")
async def health():
    return {"status": "ok", "version": "v1"}
EOF

    "api/api/v2/endpoints/health.py" = <<EOF
from fastapi import APIRouter
router = APIRouter()

@router.get("/healthz")
async def health():
    return {"status": "ok", "version": "v2"}
EOF

    "api/api/v1/endpoints/users.py" = <<EOF
from fastapi import APIRouter, Depends, HTTPException, status
from api.schemas.users import UserOut
from api.services.users import UserService
from api.api.v1.dependencies import get_user_service

router = APIRouter()

@router.get("", response_model=list[UserOut])
async def list_users(service: UserService = Depends(get_user_service)):
    return await service.list_users()

@router.get("/{user_id}", response_model=UserOut)
async def get_user(user_id: int, service: UserService = Depends(get_user_service)):
    user = await service.get_user(user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user

@router.post("", response_model=UserOut, status_code=status.HTTP_201_CREATED)
async def create_user(
    name: str,
    service: UserService = Depends(get_user_service)
):
    return await service.create_user(name)
EOF

    "api/api/v2/endpoints/users.py" = <<EOF
from fastapi import APIRouter, Depends, HTTPException, status
from api.schemas.users import UserOutV2
from api.services.users import UserService
from api.api.v2.dependencies import get_user_service

router = APIRouter()

@router.get("", response_model=list[UserOutV2])
async def list_users(service: UserService = Depends(get_user_service)):
    return await service.list_users_v2()

@router.get("/{user_id}", response_model=UserOutV2)
async def get_user(user_id: int, service: UserService = Depends(get_user_service)):
    user = await service.get_user_v2(user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user
EOF

    "api/api/v1/dependencies.py" = <<EOF
from api.services.users import UserService
from api.repositories.users import UserRepository

def get_user_service() -> UserService:
    repo = UserRepository()
    return UserService(repo)
EOF

    "api/api/v2/dependencies.py" = <<EOF
from api.services.users import UserService
from api.repositories.users import UserRepository

def get_user_service() -> UserService:
    repo = UserRepository()
    return UserService(repo)
EOF

    "api/schemas/users.py" = <<EOF
from pydantic import BaseModel
from typing import List

class UserOut(BaseModel):
    id: int
    name: str

class UserOutV2(BaseModel):
    id: int
    name: str
    flags: List[str] = []
EOF

    "api/models/users.py" = <<EOF
from dataclasses import dataclass
from typing import List, Optional

@dataclass
class User:
    id: Optional[int]
    name: str

    def to_dict(self) -> dict:
        return {"id": self.id, "name": self.name}
EOF

    "api/repositories/users.py" = <<EOF
from typing import Optional, List
from api.models.users import User
from api.db.database import get_db_session

class UserRepository:
    async def create(self, name: str) -> User:
        # Example: async database operation
        async with get_db_session() as session:
            # In real implementation, would insert into database
            user = User(id=None, name=name)
            # Simulate saving
            user.id = 1
            return user

    async def get_by_id(self, user_id: int) -> Optional[User]:
        # Example: async database query
        async with get_db_session() as session:
            # In real implementation, would query database
            if user_id == 1:
                return User(id=1, name="Example User")
            return None

    async def list_all(self) -> List[User]:
        # Example: async database query
        async with get_db_session() as session:
            # In real implementation, would query database
            return [User(id=1, name="Example User")]
EOF

    "api/services/users.py" = <<EOF
from typing import Optional, List
from api.models.users import User
from api.repositories.users import UserRepository
from api.schemas.users import UserOut, UserOutV2

class UserService:
    def __init__(self, repository: UserRepository):
        self.repository = repository

    async def create_user(self, name: str) -> UserOut:
        user = await self.repository.create(name)
        return UserOut(id=user.id, name=user.name)

    async def get_user(self, user_id: int) -> Optional[UserOut]:
        user = await self.repository.get_by_id(user_id)
        if not user:
            return None
        return UserOut(id=user.id, name=user.name)

    async def list_users(self) -> List[UserOut]:
        users = await self.repository.list_all()
        return [UserOut(id=u.id, name=u.name) for u in users]

    async def get_user_v2(self, user_id: int) -> Optional[UserOutV2]:
        user = await self.repository.get_by_id(user_id)
        if not user:
            return None
        return UserOutV2(id=user.id, name=user.name, flags=["verified"])

    async def list_users_v2(self) -> List[UserOutV2]:
        users = await self.repository.list_all()
        return [UserOutV2(id=u.id, name=u.name, flags=["verified"]) for u in users]
EOF

    "api/db/database.py" = <<EOF
from contextlib import asynccontextmanager
from api.core.config import settings

@asynccontextmanager
async def get_db_session():
    # Example: database session management
    # In real implementation, would use SQLAlchemy or similar
    try:
        session = {}  # Placeholder for actual session
        yield session
    finally:
        pass  # Close session
EOF

    "api/db/migrations/001_initial.py" = <<EOF
"""
Example database migration file.
In real implementation, use Alembic or similar migration tool.
"""

async def upgrade():
    # Create users table
    pass

async def downgrade():
    # Drop users table
    pass
EOF

    "api/middleware/logging.py" = <<EOF
from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware
import logging

logger = logging.getLogger(__name__)

class LoggingMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        logger.info(f"{request.method} {request.url.path}")
        response = await call_next(request)
        logger.info(f"Response status: {response.status_code}")
        return response
EOF

    "api/middleware/auth.py" = <<EOF
from fastapi import Request, HTTPException, status
from starlette.middleware.base import BaseHTTPMiddleware

class AuthMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        # Example: check authentication token
        auth_header = request.headers.get("Authorization")
        if not auth_header and request.url.path.startswith("/api/"):
            # In production, implement proper authentication
            pass
        response = await call_next(request)
        return response
EOF

    "api/utils/validators.py" = <<EOF
from typing import Any
from fastapi import HTTPException, status

def validate_not_empty(value: Any, field_name: str = "value"):
    """Validate that a value is not empty."""
    if not value:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"{field_name} cannot be empty"
        )
    return value

def validate_positive_int(value: int, field_name: str = "value"):
    """Validate that an integer is positive."""
    if value <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"{field_name} must be positive"
        )
    return value
EOF

    "api/utils/helpers.py" = <<EOF
from typing import TypeVar, List, Callable, Awaitable
import asyncio

T = TypeVar('T')

async def batch_process(
    items: List[T],
    processor: Callable[[T], Awaitable[None]],
    batch_size: int = 10
):
    """Process items in batches."""
    for i in range(0, len(items), batch_size):
        batch = items[i:i + batch_size]
        await asyncio.gather(*[processor(item) for item in batch])
EOF

    "api/integrations/external_api.py" = <<EOF
from typing import Optional, Dict, Any
import httpx
from api.core.config import settings

class ExternalAPIClient:
    def __init__(self, base_url: str):
        self.base_url = base_url
        self.client = httpx.AsyncClient()

    async def get(self, endpoint: str) -> Optional[Dict[str, Any]]:
        """Example external API GET request."""
        try:
            response = await self.client.get(f"{self.base_url}{endpoint}")
            response.raise_for_status()
            return response.json()
        except httpx.HTTPError:
            return None

    async def close(self):
        await self.client.aclose()
EOF

    "api/background/tasks.py" = <<EOF
from typing import Callable, Any
import asyncio
from api.utils.logging import get_logger

logger = get_logger(__name__)

async def background_task(func: Callable, *args: Any, **kwargs: Any):
    """Run a function as a background task."""
    try:
        await func(*args, **kwargs)
    except Exception as e:
        logger.error(f"Background task failed: {e}", exc_info=True)

def schedule_task(func: Callable, *args: Any, **kwargs: Any):
    """Schedule a background task."""
    asyncio.create_task(background_task(func, *args, **kwargs))
EOF

    "api/utils/logging.py" = <<EOF
import logging
from api.core.config import settings

def get_logger(name: str) -> logging.Logger:
    """Get a configured logger instance."""
    logger = logging.getLogger(name)
    logger.setLevel(getattr(logging, settings.LOG_LEVEL))
    return logger
EOF

    "tests/api/v1/test_health.py" = <<EOF
import pytest
from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_health_endpoint():
    response = client.get("/api/v1/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "version": "v1"}
EOF

    "tests/api/v2/test_health.py" = <<EOF
import pytest
from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_health_endpoint():
    response = client.get("/api/v2/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "version": "v2"}
EOF

    "tests/api/v1/test_users.py" = <<EOF
import pytest
from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_list_users():
    response = client.get("/api/v1/users")
    assert response.status_code == 200
    assert isinstance(response.json(), list)

def test_get_user_not_found():
    response = client.get("/api/v1/users/999")
    assert response.status_code == 404
EOF

    "tests/api/v2/test_users.py" = <<EOF
import pytest
from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_list_users():
    response = client.get("/api/v2/users")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
    if data:
        assert "flags" in data[0]
EOF

    "api/core/__init__.py" = <<EOF
# Core module
EOF

    "api/api/v1/__init__.py" = <<EOF
# API v1 module
EOF

    "api/api/v2/__init__.py" = <<EOF
# API v2 module
EOF

    "api/api/v1/endpoints/__init__.py" = <<EOF
# API v1 endpoints
EOF

    "api/api/v2/endpoints/__init__.py" = <<EOF
# API v2 endpoints
EOF

    "scripts/tasks.py" = <<EOF
from invoke import task

@task
def dev(ctx):
    ctx.run("uvicorn api.main:app --reload")

@task
def test(ctx):
    ctx.run("pytest -q")

@task
def lint(ctx):
    ctx.run("ruff check .")

@task
def format(ctx):
    ctx.run("ruff format .")

@task
def migrate(ctx):
    ctx.run("python -m api.db.migrations.apply")
EOF
  }

  filename   = "${local.root}/${each.key}"
  content    = each.value
  depends_on = [terraform_data.mkdirs]
}
