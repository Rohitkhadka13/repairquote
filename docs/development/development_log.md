# Development Log

- **Last updated:** 2026-12-13
- **Current stage:** Stage 3 — public catalogue implemented locally; Stage 4 next
- **Application code:** Flutter auth and catalogue flows plus FastAPI auth/users/catalogue APIs exist

## 2026-12-10 — Stage 0

### Completed

- Inspected the environment; confirmed no existing RepairQuote project.
- Created the `repairquote` monorepo at `/Users/roheet/repairquote`.
- Locked the four blocking product decisions:
  - Area/category broadcast to approved shops.
  - Email + password authentication with optional phone.
  - One Flutter app with consumer and shop-owner role switch.
  - English-first UI with i18n scaffolding.
- Drafted the lean documentation set:
  - Product requirements
  - User journeys
  - Wireframes
  - System design and architecture decisions
  - Database schema
  - API contracts
  - Security design and threat model
  - Test strategy
  - Setup, coding standards, roadmap, zero-budget assessment, and this log
- Removed the empty `docs/decisions` directory; ADRs live in `architecture_decisions.md`.
- Confirmed MVP exclusions: reviews, chat, payments, AI, push notifications, maps, admin UI, RLS, Redis, Celery.

### Decisions

- Modular monolith over microservices.
- Synchronous SQLAlchemy 2.x over async database access for MVP simplicity.
- Write-path migration credentials separated from runtime database credentials.
- Integer NPR amounts and server-generated totals.
- Revision-based quote immutability.
- Quote “viewed” recorded as a timestamp, not a status.
- No quote draft state in the MVP.
- CLI-only administration.
- Private local image storage behind an abstraction.
- No public shop directory in the MVP.

### Open items (non-blocking)

- Choose transactional-email provider before implementing password reset/verification.
- Confirm Play Store timing; pilot uses a signed APK.
- Confirm final app identifiers (`com.repairquote.app` or similar) before Android signing setup.
- Confirm eventual domain name before production TLS configuration.

### Next

Stage 1 — project foundations:

1. Create Flutter and FastAPI projects.
2. Add PostgreSQL via Docker Compose.
3. Configure Alembic and an initial empty migration.
4. Add backend configuration, logging, error handling, and health endpoints.
5. Add Flutter theme, router, DI, and a launch screen.
6. Add CI jobs for lint, type check, tests, and builds.
7. Add local setup and developer commands.

No application code or schema migration should begin until Stage 0 documents are reviewed.

## 2026-12-11 — Stage 1

### Completed

- Upgraded Flutter from 3.38.4/Dart 3.10.3 to 3.50.3/Dart 3.14.3. The older SDK could not resolve `bloc_test` with the selected `json_serializable`/`json_annotation` versions.
- Flutter foundation:
  - `bootstrap.dart`, validated `AppConfig`, Material 3 theme tokens, GoRouter, GetIt, Dio factory, secure-storage abstraction.
  - English ARB file and `gen-l10n` scaffolding under `lib/l10n`.
  - Branded launch screen with the estimate disclaimer; no fake request/quote features.
  - Unit and widget tests for configuration, Dio, secure storage, launch screen, and not-found routing.
- Android foundation:
  - Application ID and Kotlin package changed to `com.repairquote.app`.
  - `INTERNET` permission; cleartext HTTP allowed only in debug builds.
  - Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20 for Flutter 3.50 compatibility.
- FastAPI foundation:
  - Pydantic settings with startup validation and production placeholder rejection.
  - Structured JSON logging with request IDs and PII-safe request logs.
  - Request context, body-size limit, and security-header middleware.
  - RFC 9457 Problem Details for validation, HTTP, application, and unhandled errors.
  - `/healthz` liveness and `/readyz` database readiness checks.
  - Synchronous SQLAlchemy engine/session factory and declarative base with naming conventions.
  - Alembic environment and empty `0001_baseline` migration.
  - Unit and PostgreSQL integration tests, including runtime-role permission checks.
- Infrastructure and tooling:
  - Compose PostgreSQL 16 bound to localhost, with owner/migrator/app roles and development/test databases.
  - Root `.env.example`, backend `.env.example`, Makefile, and documented local fallback.
  - GitHub Actions workflow for backend and mobile checks, plus a debug APK build on `main`.
- Dependencies use `httpx2` for Starlette 1.x's TestClient and the official `material_ui` package required by Flutter 3.50.

### Verification executed

- `dart format --output=none --set-exit-if-changed lib test`: clean.
- `flutter analyze`: no issues.
- `flutter test`: 14 tests passed.
- `flutter build apk --debug`: succeeded; produced `mobile/build/app/outputs/flutter-apk/app-debug.apk` (~159 MB debug artifact). Gradle 9.5.0's wrapper JVM timed out downloading its distribution, so the checksum-verified distribution was pre-seeded with curl; the build itself completed normally. Flutter warns that applying the Kotlin Gradle Plugin will require the built-in-Kotlin migration in a future SDK; it is non-blocking for Stage 1.
- Installed the debug APK on an Android 15 (API 35) emulator and launched `com.repairquote.app/.MainActivity`: cold start succeeded, the process remained alive, no crash appeared in logcat, and the launch screen rendered with the expected branded content and estimate disclaimer.
- `ruff format --check`, `ruff check`, `mypy app tests`: clean.
- `pytest`: 25 tests passed against PostgreSQL 16.16.
- `alembic upgrade head` and `alembic check`: baseline applied, no model drift.
- `pip-audit`: no known vulnerabilities.
- Local Uvicorn run: `/healthz` and `/readyz` returned `200`, with security headers and request IDs.
- Integration test confirmed `repairquote_app` cannot create schema objects.

### Environment notes and unverified items

- Docker is not installed on this workstation. The Compose file and Docker init path were **not** executed. The same role bootstrap SQL was verified against a temporary Homebrew PostgreSQL 16.16 cluster, and CI targets `postgres:16-alpine`.
- The GitHub Actions workflow has not run on a remote repository yet. Do not claim CI is green until the first push completes.
- Android release signing remains deferred to Stage 7; local release builds still use debug keys.

### Decisions

- Application ID `com.repairquote.app`.
- Request IDs are accepted only when 1–64 characters from a safe set; otherwise the server generates one.
- JWT secrets are validated at startup; production rejects dev/test placeholders.
- OpenAPI/docs are enabled only in development and test.
- Generated localization files are not committed; `flutter pub get` regenerates them.

### Next

Stage 2 — authentication and users:

1. Add users, refresh-token tables, and migration.
2. Implement Argon2id, access JWT, rotating hashed refresh tokens, reuse detection, and throttling.
3. Add register/login/refresh/logout/me/profile/change-password endpoints and authorization policies.
4. Add Flutter secure session storage, AuthBloc, Dio refresh interceptor, router guards, and auth screens.
5. Add auth unit, integration, and security tests.
6. Implement email verification/password reset only after a transactional-email provider is configured.

## 2026-12-12 — Stage 2

### Completed

- Users and refresh tokens:
  - Added the `users` and `refresh_tokens` tables in `0002_auth`, including account status, lockout fields, email uniqueness, hashed refresh-token families, replacement links, platform labels, and cleanup indexes.
  - Refresh tokens are 48 random bytes stored only as SHA-256 hex. Rotation keeps the family; reusing a rotated token revokes the family.
- Backend security:
  - Argon2id with 64 MiB memory, 3 iterations, parallelism 4, a 32-byte hash, and a 16-byte salt; unknown accounts still pay for a dummy verification, and outdated hashes are upgraded on login.
  - HS256 access tokens with `sub`, `jti`, `typ`, `iss`, `aud`, `iat`, and `exp`; 15-minute default lifetime.
  - Generic login errors, suspension checks on every protected request, progressive account lockout at 5/10/15 failures, and per-IP throttles for registration, login, refresh, and authenticated requests.
  - Phone numbers normalize to E.164 with Nepal defaults; emails are lowercased; unknown request fields are rejected.
  - An email-sender abstraction exists but refuses to send. Password reset and verification remain disabled until a transactional-email provider is configured.
- API:
  - Added `/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/logout-all`, `/auth/me`, `/users/me`, and `/users/me/change-password`.
  - `/auth/me` returns `shop: null` until businesses exist.
  - Password change revokes every session, including the current one; the client must sign in again. Security, product, and API documents were aligned with this stricter behavior.
- Flutter:
  - Freezed/json_serializable auth DTOs, typed failures mapped from Problem Details, an auth repository, an in-memory access token, and a refresh token in `flutter_secure_storage`.
  - A Dio interceptor attaches the access token, shares one refresh across concurrent 401s, retries the original request once, and publishes session expiry to the app.
  - `AuthBloc` restores sessions, handles login, registration, logout, logout-all, and expiry, and drives GoRouter guards.
  - Welcome, login, registration, splash, and authenticated home screens with English strings, field validation, and password-manager hints.
- Tests:
  - 68 backend tests cover password hashing, JWT claims and expiry, refresh rotation and reuse, family revocation, suspension, lockout, per-IP throttling, profile updates, and password change.
  - 50 Flutter tests cover failure mapping, token storage, single-flight refresh, interceptor retry and refresh-failure propagation, AuthBloc behavior, routing guards, form validation, login, registration, logout, and session expiry.

### Verification executed

- Backend:
  - `uv run ruff format --check .`, `uv run ruff check .`, `uv run mypy app tests`: clean.
  - `uv run pytest`: 68 passed against PostgreSQL 16.16.
  - `uv run alembic upgrade head` and `uv run alembic check`: `0002_auth` applied; no model drift.
  - `uv run pip-audit`: no known vulnerabilities.
- Mobile:
  - `dart format --output=none --set-exit-if-changed lib test`: clean.
  - `flutter analyze`: no issues.
  - `flutter test`: 50 passed.
  - `flutter build apk --debug`: succeeded; produced `mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Applied `0001_baseline` and `0002_auth` to the local `repairquote` development database; `repairquote_test` remains at head.

### Environment notes and unverified items

- GitHub Actions still has not run remotely. Do not claim CI green until the workflow is pushed and completes.
- Docker Compose remains unexecuted locally because Docker is unavailable. Role and migration behavior was verified on a Homebrew PostgreSQL 16.16 cluster.
- The Stage 2 APK was built but not launched on the emulator during this session. Session restore and refresh rotation are covered by automated tests, not a device smoke test.
- Per-IP throttles are per process. A multi-worker deployment needs proxy-level limits or a shared store.
- Flutter warns that applying the Kotlin Gradle Plugin will require migration to built-in Kotlin in a future SDK; still non-blocking.

### Decisions

- Password change revokes every session, including the one that made the change.
- Logout-all clears the local session only after the server confirms revocation. A network failure keeps the user signed in so the action can be retried.
- Refresh failures caused by network or server errors keep the stored session for a later retry; only invalid, expired, or suspended sessions clear it.
- Refresh uses a separate Dio instance to avoid interceptor recursion, and one in-flight future is shared by concurrent 401 responses.
- Session restoration requires a network refresh because access tokens are never persisted.
- Email verification and password reset stay disabled until a transactional email provider exists.

### Next

Stage 3 — catalogue:

1. Add brands, models, categories, districts, and areas tables with a migration.
2. Add versioned seed fixtures and an idempotent CLI importer.
3. Add public catalogue search endpoints with result limits.
4. Add Flutter catalogue models, a searchable brand/model picker, and category/area selectors.
5. Add catalogue tests and update the API and setup documents.

## 2026-12-13 — Stage 3

### Completed

- Catalogue schema:
  - Added `device_brands`, `device_models`, `repair_categories`, `districts`, and `areas` with UUID keys, unique/non-blank checks, bounded sort order, release-year bounds, timestamps, and restricted parent deletes.
  - Added migration `0003_catalog`; applied it to the development and test databases.
  - Catalogue rows are deactivated, never deleted while referenced.
- Seed and import:
  - Added versioned fixture `backend/seeds/catalog/v1.json` with 13 brands, 47 models, 9 repair categories, 3 Kathmandu Valley districts, and 24 areas.
  - Added strict fixture validation for unknown fields, empty sections, blanks, duplicate names/slugs, unsafe slugs, and release years outside 1990–2100.
  - Added an idempotent, transactional importer using natural keys: brand/category slug, district name, and model/area names within their parent.
  - Added CLI `uv run python -m app.cli.import_catalog [--dry-run]`; `--dry-run` applies and rolls back.
- Public API:
  - Added `/api/v1/catalog/brands`, `/models`, `/repair-categories`, `/districts`, and `/areas`.
  - Collections use `{items,total,limit,offset}` with default 20 and maximum 50. Model search is capped at 80 characters and escapes `%` and `_`.
  - Only active rows are returned; models require an active brand and areas require an active district. Unknown areas/districts return empty pages.
  - Catalogue reads require no authentication and are limited to 240 requests/minute/IP per process.
  - No catalogue write endpoints; administration stays seed/CLI-only.
- Flutter:
  - Added immutable catalogue entities, typed failures, a repository contract, Freezed/json DTOs, a Dio client, and failure mapping. Catalogue reads skip auth headers and refresh handling so stale sessions cannot cause a catalogue-triggered sign-out.
  - Added `CatalogCubit` with parallel initial loading, brand/model selection, debounced model search, request-race invalidation, unlisted-device fallback, district/area loading, retries, and clear-selection.
  - Added searchable brand/model sheets, district/area sheets, and an authenticated catalogue page with device, problem, area, summary, loading, empty, and error states.
  - Wired the repository through GetIt, `RepairQuoteApp`, the router, and bootstrap; added the protected `/catalog` route and a home entry card.
  - The selection remains local; no request, photo, or quote data is created in Stage 3.
- Documentation and tooling:
  - Added `make catalog-dry-run` and `make catalog-import`.
  - Updated README, setup, API contracts, database schema, security design, test strategy, and roadmap.

### Verification executed

- Backend:
  - `uv run ruff format --check .`, `uv run ruff check .`, `uv run mypy app tests`: clean.
  - `uv run pytest`: 88 passed against PostgreSQL 16.16, including catalogue filtering, sorting, pagination, validation, inactive rows, literal-wildcard search, public access, importer idempotency, and deactivation-without-deletion.
  - `uv run alembic check`: no model drift at `0003_catalog`.
  - `uv run pip-audit`: no known vulnerabilities.
  - Development import: dry run rolled back with no changes; the first real import created 13 brands, 47 models, 9 categories, 3 districts, and 24 areas; a repeat dry run reported zero changes.
- Mobile:
  - `dart format --output=none --set-exit-if-changed lib test`: clean.
  - `flutter analyze`: no issues.
  - `flutter test`: 77 passed, including catalogue cubit races, unlisted-device fallback, API parsing and public options, authenticated selection flow, protected routing, and load retry.
  - `flutter build apk --debug`: succeeded; produced `mobile/build/app/outputs/flutter-apk/app-debug.apk`.

### Environment notes and unverified items

- GitHub Actions still has not run on a remote repository. Do not claim CI green until the workflow is pushed and completes.
- Docker Compose remains unexecuted locally because Docker is unavailable. PostgreSQL behavior was verified on a Homebrew PostgreSQL 16.16 cluster.
- The Stage 3 debug APK was installed and launched on an Android 15 (API 35) emulator against the seeded development API. Verified on-device: welcome screen, registration API account sign-in, home entry card, live catalogue load, brand/model search sheets, repair-category chip, district/area sheets, and the complete summary (`Samsung Galaxy A15`, `Screen replacement`, `Thamel, Kathmandu`). After a cold boot, the stored refresh token restored the session and the catalogue reopened. The emulator became unresponsive under heavy load before the unlisted-device field could be exercised on-device; that fallback remains covered by widget tests, not a device smoke test.
- Per-IP catalogue throttling is per process; a multi-worker deployment needs proxy limits or shared storage.
- Flutter still warns that applying the Kotlin Gradle Plugin will require migration to built-in Kotlin in a future SDK; non-blocking for Stage 3.

### Decisions

- The catalogue is public read-only. The only supported write path is the versioned fixture and CLI importer.
- Missing fixture rows are deactivated rather than deleted; stable natural keys preserve IDs across imports.
- Model responses are flat (`brand_id`, `brand_name`) to keep mobile parsing simple.
- `/catalog/areas` requires `district_id`; an unknown or inactive parent returns an empty page rather than `404`.
- Catalogue searches intentionally treat `%` and `_` literally.
- Catalogue mobile requests skip auth and refresh handling so a public read cannot force a session sign-out.
- Stage 3 only selects device, category, and area locally; submission and photos remain Stage 4.

### Next

Stage 4 — repair requests and private images:

1. Add repair-request and image tables with draft/submit/cancel states and expiry fields.
2. Implement the image upload pipeline with content validation, re-encoding, EXIF stripping, private storage, and authenticated serving.
3. Add scoped consumer request endpoints with client idempotency UUIDs.
4. Add the Flutter request wizard, draft resume, photo flow, and request list/detail.
5. Add IDOR, upload, duplicate-submission, and draft-resume tests.

## Log rules

- Add an entry for each working session or meaningful change.
- Record decisions, not a diary of every file edit.
- Link to ADRs for trade-offs.
- Update the current stage and next actions.
- Note unverified items explicitly; never claim tests or security checks passed unless executed.
