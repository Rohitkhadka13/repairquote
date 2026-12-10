# Development Log

- **Last updated:** 2026-12-10
- **Current stage:** Stage 0 — documentation baseline
- **Application code:** none yet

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

## Log rules

- Add an entry for each working session or meaningful change.
- Record decisions, not a diary of every file edit.
- Link to ADRs for trade-offs.
- Update the current stage and next actions.
- Note unverified items explicitly; never claim tests or security checks passed unless executed.
