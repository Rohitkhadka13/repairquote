# RepairQuote — Coding Standards

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10

## 1. General principles

- Security and correctness before cleverness.
- Prefer explicit, readable code over premature abstraction.
- Keep functions focused and files cohesive.
- Validate at boundaries; trust nothing from clients.
- Handle errors explicitly; do not swallow failures.
- Do not commit secrets, generated build artifacts, or production data.
- Update tests and documentation with behavior changes.
- Do not leave TODO placeholders for essential security or business behavior.
- Do not add dependencies without checking maintenance, license, transitive cost, and compatibility.

## 2. Dart / Flutter

### Structure

- Feature-first under `lib/features/`.
- Presentation: `bloc/`, `pages/`, `widgets/`.
- Data: API clients, DTOs, repository implementations.
- Domain: entities, repository contracts, state enums, and validation that is genuinely needed.
- Core: networking, secure storage, DI, errors, validators, formatters.
- No business logic in widgets.
- No direct `Dio` calls from pages or BLoCs; use repositories.
- No service-locator lookups scattered through widgets; inject dependencies through constructors or BLoC providers.

### Naming and style

- `lowerCamelCase` members, `UpperCamelCase` types, `snake_case` files.
- Use `const` constructors where possible.
- Prefer `final` and immutable models.
- Use Freezed for immutable state/models where variation or unions are useful.
- Use `json_serializable` for API DTOs.
- Avoid `dynamic`; type API boundaries explicitly.
- Use `int` for NPR amounts; never use `double` for money.
- Store/transport timestamps as UTC; format for Nepal in one shared formatter.
- Keep widgets small; extract design-system components when reused.

### State and errors

- BLoC/Cubit states must cover loading, success, empty, and failure.
- Do not use one generic state class for every feature.
- Avoid giant global BLoCs.
- Prevent duplicate submissions by disabling actions and tracking in-flight state.
- Map API Problem Details to typed user-safe failures.
- Never display stack traces, status codes, or backend internals.
- On 401: single-flight refresh; retry once; otherwise logout.
- No automatic retries for non-idempotent mutations.
- Clear tokens and private image caches on logout.

### Security

- Access token in memory; refresh token in secure storage.
- Never log tokens, passwords, emails, phones, or image data.
- Do not put sensitive identifiers in deep-link URLs.
- Validate input client-side for UX, but rely on server validation.
- Do not treat hidden buttons as authorization.
- Use HTTPS in production; debug cleartext exceptions must be debug-only.

### Accessibility and UI

- Interactive targets at least 48×48 dp.
- Provide semantics labels, logical focus order, and error announcements.
- Support 200% text scaling and 360×640 screens.
- Do not convey status by colour alone.
- Use bundled fonts; no runtime font downloads.
- Use intentional loading/empty/error states, not generic spinners.

### Testing

- Unit-test models, validators, formatters, repositories, and BLoCs.
- Widget-test core forms and quote/acceptance components.
- Add a regression test for every bug fix.
- Keep tests deterministic; no real network calls in unit tests.
- Use `bloc_test` and `mocktail`; avoid over-mocking simple value objects.

## 3. Python / FastAPI

### Structure and typing

- Python 3.12+ with full type hints on public functions and service boundaries.
- Feature modules under `app/modules/<feature>/`.
- Routers are thin; services own business rules and transactions.
- Repositories are added when query scoping/composition warrants them.
- Pydantic v2 schemas: explicit fields, `extra="forbid"` on inputs, role-specific outputs.
- SQLAlchemy 2.x typed mappings (`Mapped[...]`).
- Synchronous SQLAlchemy; do not mix async database sessions.
- Inject dependencies; avoid module-level mutable state.

### Validation and errors

- Validate all bounds server-side, including ownership-independent limits.
- Use decimal-free integer NPR amounts.
- Derive actor identity, roles, totals, statuses, and timestamps server-side.
- Raise domain exceptions; map them centrally to Problem Details.
- Never expose SQL, stack traces, internal paths, or upstream messages.
- Log with structured context and request IDs; redact PII and secrets.
- Return 404 for inaccessible objects; 403 for function-level role failures.

### Database

- Alembic is the only schema-change path.
- Use migrations for constraints and indexes, not just columns.
- Use parameterized queries; no string interpolation into SQL.
- Commit only in the service/unit-of-work layer.
- Explicitly handle transaction boundaries, row locks, and unique-constraint races.
- Use `timestamptz` in UTC.
- Enforce critical invariants in PostgreSQL as backstops.
- Never connect the app as a superuser or migrator.

### Security

- No secrets in source; configuration validated at startup.
- Do not log request bodies, headers, tokens, emails, phones, or images.
- Do not trust JWTs beyond verified claims; load user status/roles from the DB.
- Whitelist JWT algorithms; verify issuer, audience, type, and expiry.
- Enforce object-level authorization in every service/query.
- Apply rate/body/pagination limits.
- Leave CORS disabled unless a specific browser client is added.
- No user-supplied server-side URL fetching in MVP.
- Upload: validate content, bound pixels/size, re-encode, strip metadata, store privately, serve with authorization.

### Testing

- Unit-test policies, state machines, token rotation, and validation.
- Integration-test against real PostgreSQL.
- Include IDOR, privilege escalation, upload, expiry, and concurrency tests.
- Test migrations and constraints.
- Do not claim a test passed unless executed in CI or locally.

## 4. API conventions

- `/api/v1` base path.
- `snake_case` JSON; UUID strings; UTC ISO timestamps; integer NPR.
- Direct resource responses; paginated collections; RFC 9457 errors.
- Explicit allowed transitions; 409 for conflicts.
- Additive changes preferred; breaking changes require a new version.
- Every route documented in generated OpenAPI and covered by tests.
- Never add hidden or unversioned admin endpoints.

## 5. Git and review

- Trunk-based development with short-lived branches.
- Commit messages: imperative summary, optional body explaining why.
- One logical change per commit/PR.
- Do not mix broad refactors with feature work.
- Include tests and documentation updates in the same change.
- Review for security, authorization, data integrity, error handling, and UX states.
- Do not commit generated credentials, `.env`, APKs, keystores, or customer data.
- Do not rewrite unrelated files.

## 6. Documentation

- Update the relevant document when behavior, contracts, or decisions change.
- Record architectural choices in `architecture_decisions.md`.
- Keep the development log current.
- Generate OpenAPI from code; do not hand-maintain endpoint schemas.
- Documentation must not claim features, tests, or security properties that do not exist.
