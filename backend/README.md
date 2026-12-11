# RepairQuote API

FastAPI modular monolith for RepairQuote.

## Local setup

```bash
cp .env.example .env
uv sync --frozen
uv run alembic upgrade head
uv run uvicorn app.main:app --reload --no-access-log
```

The API is available at `http://127.0.0.1:8000`. Health checks:

```bash
curl http://127.0.0.1:8000/healthz
curl http://127.0.0.1:8000/readyz
```

PostgreSQL must be running with the roles and databases created by
`infra/db/init/001_roles.sql` (the root Compose setup does this automatically).

## Checks

```bash
uv run ruff format --check .
uv run ruff check .
uv run mypy app tests
uv run pytest
```

`tests/integration` requires the PostgreSQL test database. Tests never use SQLite.

## Environment

Configuration is validated by `app.core.config.Settings`. Runtime uses
`DATABASE_URL` and the restricted `repairquote_app` role. Alembic uses
`MIGRATION_DATABASE_URL` and the `repairquote_migrator` role. Production
requires a non-placeholder `JWT_SECRET`.

The `/docs` and OpenAPI routes are enabled only in development and test.
