# RepairQuote — Development Roadmap

- **Status:** Stages 1–6 implemented locally and pushed to GitHub; Stage 7 hardening and pilot next
- **Last updated:** 2026-12-20
- **Assumption:** 2–3 focused hours per day, AI-assisted implementation, mandatory human review

## 1. Estimates

| Stage | Focus | Done when | Estimate |
|---|---|---|---|
| 0 | Decisions and documentation | Docs reviewed; blocking decisions locked | 2–4 days |
| 1 | Foundations | Repo, PostgreSQL, FastAPI skeleton, Flutter skeleton, CI, health checks, migrations | 3–5 days |
| 2 | Authentication and users | Register/login/refresh/logout/session restore, token security, router guards, tests | 6–8 days |
| 3 | Catalogue | Brands, models, categories, districts, areas, seeds, pickers | 2–3 days |
| 4 | Repair requests | Draft/submit/cancel, image pipeline, wizard, list/detail, access tests | 6–8 days |
| 5 | Shop onboarding and inbox | Business profile, approval, service areas/categories, inbox eligibility | 5–7 days |
| 6 | Quotes and comparison | Submit/withdraw/revision, acceptance, revision approval, notifications, comparison UI | 7–9 days |
| 7 | Hardening and pilot | Security checks, backups, accessibility, low-end QA, signed APK, real-shop pilot | 7–10 days |

**Total:** approximately 38–54 working days, or **10–14 weeks** at 2–3 hours/day, including a 20% buffer. The first complete end-to-end journey should be available around weeks 9–12.

## 2. Stage 1 — Foundations

1. Create `mobile/` with a minimal Flutter app; configure analysis options and formatting.
2. Create `backend/` with a minimal FastAPI app, settings, structured logging, Problem Details, and health/readiness endpoints.
3. Add PostgreSQL 16+ with Docker Compose, localhost-only binding, and named volume.
4. Add Alembic with an initial baseline and role/bootstrap SQL.
5. Add `.env.example`, local secrets workflow, and startup configuration validation.
6. Add CI for backend format/lint/type/test/migration audit and Flutter format/analyze/test.
7. Add Makefile or task scripts for common local commands.
8. Update `setup.md` with commands actually executed.

**Stage 1 acceptance:** clean clone → documented commands → API health 200 → Flutter app launches → CI green.

## 3. Stage 2 — Authentication

- Users and refresh-token tables; Argon2id; JWT service; refresh rotation/reuse detection.
- Register, login, refresh, logout, logout-all, me, update profile, change password.
- Login throttling, generic errors, suspension checks.
- Flutter secure storage, AuthBloc, Dio refresh interceptor, router guards, login/register screens.
- Auth unit/integration/security tests.
- Email-sender abstraction; password reset/verification only when email provider is configured.

**Acceptance:** session restores after app restart; refresh rotation works; reuse revokes family; logging out clears state; tests pass.

**Status:** implemented locally. Backend and Flutter test suites pass, the debug APK builds, and migrations are drift-free. A device smoke test and the first remote CI run remain pending.

## 4. Stage 3 — Catalogue

- Brands, models, categories, districts, areas tables.
- Versioned seed fixtures; idempotent CLI.
- Public catalogue endpoints and search limits.
- Flutter models, searchable brand/model picker, category/area selectors.

**Acceptance:** user can select a seeded model and area; unlisted model fallback works; catalogue changes are seed/CLI-only.

**Status:** implemented locally. The public catalogue API, versioned fixture, idempotent importer, and authenticated Flutter selection screen are complete. A user can select a seeded model, repair category, and area, or enter an unlisted device. Backend and Flutter suites pass, and a device smoke test confirmed live seeded selection through the summary on an Android 15 emulator. The unlisted-device field was not exercised on-device, and the first remote CI run remains pending.

## 5. Stage 4 — Repair requests and images

- Request schema with client UUID, draft editing, submit, cancel, 14-day expiry.
- Image upload pipeline: limits, content verification, re-encode, EXIF stripping, private storage, authenticated serving.
- Flutter wizard, draft resume, photo picker/compression, upload retry, request list/detail.
- IDOR, upload, and duplicate-submission tests.

**Acceptance:** a consumer submits a request with up to three photos; another user cannot access any part of it; draft survives app restart.

**Status:** implemented locally. The backend supports partial drafts, idempotent creation, editing, submit, cancel, lazy 14-day expiry, image validation/re-encoding/metadata stripping, private storage, authenticated image serving, and owner-only access with 404 for other users. The Flutter app has a four-step wizard, server-backed draft resume, photo picking/compression/upload with retry/delete, a request list, and owner-scoped detail. Backend and Flutter suites pass, Ruff/mypy are clean, migrations are drift-free, and the debug APK builds. A physical-device smoke test on a vivo 1906 (Android 11) confirmed registration, live catalogue selection, draft creation, gallery photo picking, authenticated image display, draft resume after app restart, submit, detail, and the request list. Cleanup jobs for draft/image retention, an in-app audit history, and the first remote CI run remain pending.

## 6. Stage 5 — Shop onboarding and inbox

- Business, member, location, service-area, category tables.
- Create pending business; owner-only profile/categories/areas; operator CLI approval/suspension.
- Shop eligibility query: active business, matching area/category, open request, own-member exclusion.
- Flutter onboarding, pending state, dashboard, inbox, request detail.
- Authorization tests for pending, suspended, ineligible, and own-member cases.

**Acceptance:** pending/suspended shops cannot quote; approved shop sees only eligible open requests and no customer identity.

**Status:** implemented locally. Migration `0005_businesses` adds businesses, active owner memberships, primary locations, service areas, and repair categories with partial unique indexes for one active owner per business and one actively owned business per user. Businesses start `pending`; owners can view their profile in any status and edit profile, categories, and service areas while `pending`, `active`, or `suspended` (not after closure). Business status and admin flags are changed only through the server CLI: `approve`/`suspend`/`close` require an active platform-admin operator account, admin promotion/demotion is CLI-only, and status changes emit structured logs. The shop inbox requires an active business and filters open, unexpired submitted requests by service area and repair category, excluding requests from any business member; shop views omit customer identity and contact details. Eligible active shops can read eligible request images; ineligible or non-active callers retain `404`, and accepted-shop access was deferred to Stage 6 (now delivered). The Flutter app adds onboarding, pending/active/suspended/closed dashboards, profile editing, a locally locked inbox for non-active shops, and privacy-safe inbox/detail screens with authenticated photo loading. At Stage 5 completion, backend (`117 passed`) and mobile (`154 passed`) suites passed, migrations were drift-free, and the debug APK built. Stage 5 has not yet been smoke-tested on a physical device; remote CI and Docker Compose remain unrun.

## 7. Stage 6 — Quotes and comparison

- Quote schema, server totals, submit/withdraw, revisions, status history.
- Acceptance transaction with row locks and unique accepted quote.
- Contact consent and contact reveal rules.
- Expiry enforcement and CLI expiry job.
- In-app notifications.
- Flutter quote form, comparison, detail, acceptance sheet, revision approval, shop quote history.
- Concurrency, IDOR, immutability, and revision tests.

**Acceptance:** complete consumer → request → shop quote → compare → accept → revision journey works; one accepted quote maximum; no silent changes.

**Status:** implemented locally. Migration `0006_quotes` adds quotes with server-generated stored totals, append-only `quote_status_history` and `repair_request_status_history` with runtime-role `SELECT`/`INSERT` only, and in-app `notifications`. Partial unique indexes enforce one current submitted quote per business/request, one accepted quote per request, and at most one current submitted successor per quote. Backend endpoints cover customer comparison/detail/history, accept/decline with phone-sharing consent, pending-revision approval/decline, shop submission/withdrawal/revision/history, accepted-shop request/image access, quote-relationship public business profiles, and owner-scoped notification listing/read actions. Expiry is enforced lazily and persisted idempotently by `uv run python -m app.cli.expire_quotes`; quote submission and revision share a 10/day/shop throttle. The Flutter app adds quote comparison with client-side sorting, quote detail with accept/decline sheets and consent, revision approval/decline, shop quote form/history/detail/withdraw, and an app-level notification inbox with unread badges. Backend (`131 passed`) and mobile (`263 passed`) suites pass, Ruff/mypy are clean, migrations are drift-free, and the debug APK builds. Stages 5–6 have not yet been smoke-tested on a physical device after restarting the local API; the end-of-Stage-6 human authorization-matrix and quote state-machine review, confirmation of the remote CI run, Docker Compose verification, and Stage 7 hardening/pilot remain pending.

## 8. Stage 7 — Hardening and pilot

- Rate/body limits, headers, docs exposure, CORS check.
- Backup and restore drill.
- Dependency audit and secret scan.
- Accessibility and 200% text pass.
- Entry-level Android/slow-network QA.
- Signed APK and installation instructions.
- Onboard 3–5 shops; seed catalogue; run 20–30 requests over four weeks.
- Measure time-to-first-quote, response rate, acceptance rate, revisions, and incidents.

## 9. Scope cut order

If schedule slips, defer in this order:

1. In-app notifications.
2. Draft-resume polish.
3. Separate shop profile screen.
4. Admin reports.
5. Image thumbnails.

Never cut:

- authorization tests;
- upload validation/metadata stripping;
- database constraints;
- token rotation/reuse detection;
- backups and restore verification;
- estimate disclaimers and contact consent.

## 10. Review gates

- End of Stage 1: architecture and setup review.
- End of Stage 2: auth/threat review.
- End of Stage 4: upload and IDOR review.
- End of Stage 6: full authorization matrix and quote state-machine review.
- Before pilot: go-live security checklist and manual end-to-end test.
