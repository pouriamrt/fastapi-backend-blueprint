# FastAPI Project Generator (Terraform)

A Terraform-based code generator that creates a production-ready FastAPI application structure with clean architecture, versioned APIs, and best practices.

## Overview

This Terraform configuration automatically generates a complete FastAPI project structure with:
- **Versioned APIs** (v1, v2) with independent endpoints
- **Clean architecture** with proper layering (API → Services → Repositories → Models)
- **Database support** with migration framework
- **Testing infrastructure** with pytest
- **Task automation** with Invoke
- **Middleware** for logging and authentication
- **Exception handling** with centralized error handlers
- **Utility modules** for common operations

## Features

- ✅ Multi-version API support (v1/v2)
- ✅ Clean separation of concerns (layered architecture)
- ✅ Database abstraction layer with migrations
- ✅ Comprehensive test suite structure
- ✅ Configuration management with Pydantic Settings
- ✅ Middleware support (logging, auth)
- ✅ Background task framework
- ✅ External API integration utilities
- ✅ Request validation helpers
- ✅ Automated project scaffolding

## Requirements

- **Terraform** >= 1.5.0
- **Python** >= 3.11 (for the generated project)
- **PowerShell** (for Windows directory creation)

## Usage

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Customize Project Name (Optional)

The default project name is `app`. You can override it:

```bash
terraform apply -var="project_name=my-api"
```

### 3. Generate the Project

```bash
terraform apply
```

This will create the project structure in a directory named after `project_name` (default: `app/`).

### 4. Set Up the Generated Project

```bash
cd app  # or your custom project name

# Copy environment file
cp .env.example .env

# Edit .env with your settings
# DATABASE_URL=sqlite+aiosqlite:///./dev.db
# etc.

# Install dependencies
pip install -e ".[dev]"
```

### 5. Run the Application

Using Invoke:
```bash
invoke dev
```

Or directly:
```bash
uvicorn api.main:app --reload
```

## Generated Project Structure

The output of `terraform apply` is a directory (default: `app/`) containing the following structure:

```
app/
├── api/
│   ├── main.py                    # FastAPI application entry point
│   ├── core/
│   │   ├── config.py              # Settings and configuration
│   │   └── lifespan.py            # Application lifespan management
│   ├── api/
│   │   ├── v1/
│   │   │   ├── router.py          # v1 API router
│   │   │   ├── dependencies.py    # Dependency injection
│   │   │   └── endpoints/
│   │   │       ├── health.py      # Health check endpoint
│   │   │       └── users.py       # User endpoints
│   │   └── v2/
│   │       ├── router.py          # v2 API router
│   │       ├── dependencies.py    # Dependency injection
│   │       └── endpoints/
│   │           ├── health.py      # Health check endpoint
│   │           └── users.py       # User endpoints (v2 schema)
│   ├── schemas/                   # Pydantic models for API
│   ├── models/                    # Domain models
│   ├── services/                  # Business logic layer
│   ├── repositories/              # Data access layer
│   ├── db/
│   │   ├── database.py            # Database session management
│   │   └── migrations/            # Database migration files
│   ├── middleware/
│   │   ├── logging.py             # Request logging middleware
│   │   └── auth.py                # Authentication middleware
│   ├── exceptions/
│   │   └── handlers.py            # Global exception handlers
│   ├── integrations/              # External API clients
│   ├── utils/                     # Utility functions
│   └── background/                # Background task processing
├── tests/
│   └── api/
│       ├── v1/                    # v1 API tests
│       └── v2/                    # v2 API tests
├── scripts/
│   └── tasks.py                   # Invoke task definitions
├── pyproject.toml                 # Project dependencies
├── invoke.yaml                    # Invoke configuration
├── .env.example                   # Environment variables template
└── README.md                      # Generated project README
```

## API Endpoints

### Health Checks
- `GET /api/v1/healthz` - v1 health check
- `GET /api/v2/healthz` - v2 health check

### Users API (v1)
- `GET /api/v1/users` - List all users
- `GET /api/v1/users/{user_id}` - Get user by ID
- `POST /api/v1/users` - Create new user

### Users API (v2)
- `GET /api/v2/users` - List all users (with flags)
- `GET /api/v2/users/{user_id}` - Get user by ID (with flags)
- `POST /api/v2/users` - Create new user (v2 format)

## Available Invoke Tasks

```bash
invoke dev      # Run development server with auto-reload
invoke test     # Run test suite
invoke lint     # Run code linter (ruff)
invoke format   # Format code (ruff)
invoke migrate  # Run database migrations
```

## Architecture

The generated project follows a clean architecture pattern:

```
API Layer (endpoints)
    ↓
Services Layer (business logic)
    ↓
Repositories Layer (data access)
    ↓
Database
```

- **Endpoints**: Handle HTTP requests/responses
- **Services**: Contain business logic and orchestration
- **Repositories**: Abstract database operations
- **Models**: Domain entities
- **Schemas**: API request/response models (Pydantic)

## Configuration

Configuration is managed through environment variables (see `.env.example`):

- `ENV` - Environment name (dev, staging, prod)
- `VERSION` - Application version
- `DATABASE_URL` - Database connection string
- `LOG_LEVEL` - Logging level (DEBUG, INFO, WARNING, ERROR)

## Development

### Running Tests

```bash
invoke test
# or
pytest
```

### Code Quality

```bash
# Lint
invoke lint

# Format
invoke format
```

## Customization

After generation, you can:
1. Implement actual database operations in `api/repositories/`
2. Add business logic in `api/services/`
3. Create new endpoints in `api/api/v1/endpoints/` or `api/api/v2/endpoints/`
4. Configure middleware in `api/core/lifespan.py`
5. Add new migrations in `api/db/migrations/`

## Notes

- The generated code includes placeholder implementations that should be replaced with actual functionality
- Database operations are currently stubbed - implement real database logic in repositories
- Authentication middleware is a skeleton - implement proper auth logic for production
- Migrations use a placeholder structure - integrate with Alembic or your preferred migration tool

## License

This is a code generation template. Generated code is yours to use and modify as needed.

## Contributing

Feel free to modify the Terraform configuration to add more features or customize the generated structure to your needs.
