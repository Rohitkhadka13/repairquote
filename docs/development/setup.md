# RepairQuote — Setup (Planned)

- **Status:** Stage 0 planning document
- **Last updated:** 2026-12-10
- **Important:** The commands below describe the Stage 1 target. They will not work until the Flutter and FastAPI projects exist.

## 1. Prerequisites

- macOS or Linux development machine with a modern CPU and at least 8 GB RAM.
- Git.
- Python 3.12+ (3.12 or 3.13 preferred; pin in the project).
- `uv` for Python dependency management.
- Flutter stable and Dart SDK.
- Android SDK, Android Studio or command-line tools, and a physical Android device or emulator.
- Docker Desktop or Docker Engine with Compose.
- A code editor with Dart and Python support.
- Optional: `direnv` for local environment variables.

Verify current stable versions before Stage 1; do not blindly upgrade mid-stage.

## 2. Repository

```bash
git clone <repository-url> repairquote
cd repairquote
```

Initial repository layout target:

```text
repairquote/
├── mobile/
├── backend/
├── docs/
├── infra/
├── .github/workflows/
├── README.md
├── Makefile
└── .editorconfig
```

## 3. Local PostgreSQL

Planned `infra/docker-compose.yml`:

```bash
docker compose up -d db
```

Target defaults:

- PostgreSQL 16+.
- Port `5432` bound to `127.0.0.1` only.
- Separate development database, test database, and roles.
- No default superuser connection used by the API.
- Data stored in a named Docker volume.
- Secrets loaded from an untracked `.env`; `.env.example` contains placeholders only.

Planned roles:

- `repairquote_owner` — database ownership, not app runtime.
- `repairquote_migrator` — migrations only.
- `repairquote_app` — runtime DML only.

## 4. Backend

```bash
cd backend
cp .env.example .env      # then fill local values
uv sync
uv run alembic upgrade head
uv run uvicorn app.main:app --reload
```

Planned checks:

```bash
uv run ruff format --check
uv run ruff check
uv run mypy
uv run pytest
```

Planned health endpoints:

```bash
curl http://127.0.0.1:8000/healthz
curl http://127.0.0.1:8000/readyz
```

The API will use synchronous SQLAlchemy and a dedicated app database role. Migration commands use the migrator role; do not reuse migration credentials for runtime.

## 5. Flutter

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Notes:

- `10.0.2.2` reaches the host from the Android emulator.
- Use the development machine's LAN address for a physical device, with a local HTTPS tunnel or debug network configuration as appropriate.
- Do not put secrets in Flutter source or committed config.
- Production base URLs are supplied at build time; no environment is inferred silently.
- Run `flutter analyze`, `dart format --set-exit-if-changed .`, and `flutter test` before committing.

## 6. Migrations and seed data

Planned commands:

```bash
cd backend
uv run alembic revision --autogenerate -m "describe change"
uv run alembic upgrade head
uv run python -m app.cli seed-catalog --file fixtures/catalog.json
```

Rules:

- Review every generated migration; autogenerate is not authoritative.
- Never modify a production database manually.
- Seed commands must be idempotent.
- Back up before production migrations.
- Do not create fake shops or fake quotes in production data.

## 7. Tests

Planned:

```bash
cd backend
uv run alembic upgrade head
uv run pytest tests/unit tests/integration tests/security

cd ../mobile
flutter test
```

Test database must be PostgreSQL, not SQLite. Integration tests may require the Compose database to be running and a test-specific environment file.

## 8. Environment variables (planned)

Backend examples:

- `APP_ENV`
- `APP_NAME`
- `DATABASE_URL` (runtime app role)
- `MIGRATION_DATABASE_URL` (migrator role, used only by migration tooling)
- `JWT_SECRET`
- `JWT_ISSUER`
- `JWT_AUDIENCE`
- `ACCESS_TOKEN_TTL_SECONDS`
- `REFRESH_TOKEN_TTL_DAYS`
- `CORS_ALLOWED_ORIGINS` (empty by default)
- `UPLOAD_ROOT`
- `MAX_UPLOAD_BYTES`
- `EMAIL_PROVIDER` / transactional-email credentials (when enabled)
- `LOG_LEVEL`

Flutter examples:

- `API_BASE_URL`
- Optional build flags for environment name and logging level.

Never commit real `.env` files, signing keys, or production secrets.

## 9. Android signing (pilot)

- Generate a release keystore outside the repository.
- Store credentials in an ignored `key.properties` or CI secret store.
- Verify the signed APK installs and updates correctly on a physical device.
- Do not publish debug-signed builds to pilot users.
- Document the SHA-256 fingerprint and keystore recovery/escrow process.

## 10. Common failures to document as implementation lands

- Emulator cannot reach localhost → use `10.0.2.2`.
- Database authentication failure → verify role, database, and env file.
- Migration fails → check migrator role privileges and pending migration order.
- Cleartext HTTP blocked on physical devices → use a debug network configuration or HTTPS tunnel; production requires HTTPS.
- Flutter plugin version conflict → check `pub.dev` compatibility and resolve deliberately.

This document must be updated with actual, tested commands at the end of Stage 1.
