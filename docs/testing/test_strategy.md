# RepairQuote — Test Strategy

- **Status:** Stages 1–6 suites implemented locally; Stage 7 hardening checks, 200% text-scale widget suite, automated Android accessibility-guideline suite, physical-device Stages 5–6 smoke test, offline/slow-network QA, and release APK build/install verification completed locally; production signing credentials, human TalkBack/on-device 200% pass, and the shop pilot remain
- **Last updated:** 2026-12-24
- **Applies to:** FastAPI backend, Flutter Android app, database, security flows

## 1. Principles

- Test behavior and boundaries, not implementation details.
- Use a real PostgreSQL database for backend integration/security tests; never SQLite.
- Security-critical paths receive explicit, repeatable tests.
- Tests must run in CI and locally with documented commands.
- Test data is synthetic; no real customer photos, phone numbers, emails, or shop data.
- Do not claim tests pass until they have actually been executed.

## 2. Quality gates

A feature is complete only when:

- server-side validation and authorization are tested;
- database constraints and migration behavior are tested;
- client loading, empty, error, and success states are tested;
- relevant security cases pass;
- formatting, lint, type checks, and dependency audits pass;
- API and documentation changes are included.

## 3. Backend testing

### 3.1 Unit tests

- Authorization policy functions for every role/object combination.
- Request and quote state machines.
- Quote revision rules and acceptance idempotency.
- Expiry calculations with deterministic clock injection.
- Money/total validation (integer NPR).
- Refresh-token rotation, reuse detection, logout, and family revocation.
- Argon2id verification and login throttling.
- Image validation/re-encoding policy.
- Problem-details mapping and redaction.
- Input bounds and validation edge cases.
- Catalogue fixture validation: empty sections, duplicate names/slugs, unsafe slugs, blank values, unknown fields, and release-year bounds.

### 3.2 Integration tests

Use FastAPI TestClient/HTTPX against a real PostgreSQL test database.

- Register → login → refresh → logout.
- Session restore, suspension, password change revocation.
- Draft → image upload → submit → cancel.
- Client request UUID retry returns one draft.
- Shop onboarding, pending approval, activation, suspension.
- Shop inbox eligibility by area, category, request status, own-member exclusion.
- Quote submission, comparison visibility, withdrawal, decline, expiry.
- Quote acceptance closes other quotes and sets request accepted.
- Revision before acceptance and post-inspection revision approval/decline.
- Notifications and read state.
- Image authorization before/after request closure.
- Pagination and filtering.
- Invalid/duplicate/unknown fields rejected.
- Catalogue public reads, active-parent filtering, model search, literal `%`/`_` handling, and area `district_id` validation.
- Catalogue importer idempotency, natural-key updates, and deactivation without deletion.

### 3.3 Database and migration tests

- Fresh database upgrades to head successfully.
- `alembic check` detects no model drift.
- One accepted quote per request enforced under concurrency.
- One open quote per business/request enforced.
- One active owner per business enforced.
- Device model/custom label XOR constraint.
- Non-negative amounts, duration range, expiry rules.
- Append-only history tables reject app-role update/delete.
- Seed commands are idempotent.
- Anonymization/deletion rules preserve required records.
- FK cascade/restrict behavior matches the schema document.

### 3.4 Security tests

Mandatory cases:

1. User A cannot read User B’s request, quote, or image.
2. Shop A cannot view or modify Shop B’s quote.
3. A consumer cannot submit a quote.
4. A shop cannot accept its own quote.
5. A shop cannot quote outside its service areas/categories.
6. A shop cannot quote its own member’s request.
7. Expired access tokens are rejected.
8. Reused revoked refresh tokens revoke the family.
9. Logout revokes the current family; logout-all and password change revoke every session.
10. Ineligible shops receive 404 for requests/images.
11. Oversized/malformed/fake-extension/bomb uploads are rejected.
12. Duplicate submissions do not create duplicate requests/quotes.
13. Concurrent acceptance attempts produce exactly one accepted quote.
14. Accepted quotes cannot be silently modified; revisions require approval.
15. Customer contact is hidden before acceptance and without consent.
16. Non-selected shop image access is revoked when the request closes.
17. Errors and logs do not expose SQL, tokens, emails, or phones.
18. Rate limits return 429 with `Retry-After`.

### 3.5 Contract and performance smoke

- Validate response schemas against generated OpenAPI.
- Optionally run Schemathesis against the API schema.
- Smoke-test seeded list/detail endpoints.
- Verify request-size, pagination, upload, and body limits, including chunked/understated-length streams (`tests/unit/test_middleware.py`), staging `/docs`/`/openapi.json`/`/redoc` `404`s, absence of CORS headers for cross-origin callers, and security headers (`tests/integration/test_health.py`).
- Verify acceptance/locking behavior with concurrent clients.

## 4. Flutter testing

### Unit

- JSON serialization/deserialization and enum mapping.
- Money/date/area formatting.
- Validators, including custom device labels, passwords, and quote amounts.
- Problem-details to user-failure mapping.
- Token/session state rules.
- Catalogue page parsing and public-request options.

### Repository

Use mock Dio/HTTP clients.

- Success and field errors.
- Timeout, offline, 401, 403, 404, 409, 429, 500.
- Malformed and unexpected response bodies.
- Image upload success/failure and retry.
- Refresh flow and single-flight behavior.

### BLoC/Cubit

- Auth restore/login/logout/refresh failure.
- Catalogue loading, failure/retry, brand/model search, selection, request races, and unlisted-device fallback.
- Request wizard steps, validation, draft resume.
- Image add/remove/upload failure.
- Quote comparison and sorting.
- Acceptance confirmation and contact consent.
- Revision approval/decline.
- Pending/suspended shop states.
- No duplicate submit while in flight.

### Widget

- Login/registration field errors and loading.
- Device picker/search.
- Catalogue selection flow, summary, unlisted device, and load retry.
- Photo picker states.
- Quote cards and part-quality info sheet.
- Acceptance confirmation sheet.
- Empty, loading, error, and retry states.
- 200% text scale and small screen layouts.
- Android tap-target, labeled-target, and WCAG text-contrast guidelines across primary screens, forms, and sheets.
- Status communicated by text, not colour alone.

### Navigation

- Unauthenticated redirect to login.
- Authenticated deep-link handling without exposing tokens.
- Shop pending/approved guards.
- Back-stack behavior after logout.
- Expired-session redirect.
- Acceptance deep link still enforces server authorization.

### Integration

Maintain one or two `integration_test` flows against a seeded test API:

- Consumer: register → draft → photos → submit → view quote → accept.
- Shop: pending → approved → inbox → quote → revision.

Emulator integration tests may run in a separate CI workflow or locally; do not block fast PR checks on them.

## 5. Test environments and data

- PostgreSQL service container in CI, matching the production major version.
- Database schema created via Alembic, not `create_all`.
- Factories/fixtures for users, businesses, catalog, requests, and quotes.
- Truncate or transaction-rollback between tests; avoid cross-test ordering.
- Inject a fixed clock for expiry tests.
- Seed deterministic catalogue fixtures.
- No production data or real personal information.
- Tests that assert logs use captured log records and verify redaction.

## 6. CI pipeline

### Backend

```bash
uv sync --frozen
ruff format --check
ruff check
mypy
alembic upgrade head
alembic check
pytest tests/unit tests/integration tests/security
pip-audit --ignore-vuln CVE-2026-137940
```

`CVE-2026-137940` is an explicit, documented exception until a fixed Pillow release exists: the advisory affects `ImageMath` divide/modulo on mode-I TIFF, while RepairQuote does not call `ImageMath` and rejects TIFF uploads (regression-tested). Remove the exception once Pillow publishes a fix.

### Flutter

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Additional:

- Build a debug APK on main/release branches.
- Keep integration tests in a separate workflow.
- Commit lockfiles.
- Run dependency review/update tooling regularly.
- Never store production secrets in CI logs.

## 7. Manual QA before pilot

- Entry-level Android device and 360×640 screen.
- Slow network, offline transition, timeout, retry.
- App kill/restart with an active draft.
- Double-tap submit; verify no duplicate.
- Session expiry during a form.
- Image permission denial, large file, unsupported format.
- 200% text scale and screen-reader pass. Automated 200% layout coverage lives in `mobile/test/widget/text_scale_test.dart` (360×640 viewport across auth, home, notifications, request, quote, and shop screens). Automated `androidTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` coverage lives in `mobile/test/widget/accessibility_test.dart` (14 widget tests across auth, home, notifications, request wizard, estimates/quote detail, shop onboarding/inbox/quote form/quote detail, accept/decline/revision sheets, and the shop withdraw dialog). Physical-device 200% visual rendering and a human TalkBack/screen-reader pass are still pending.
- Pending, active, and suspended shop states.
- Quote expiry and revision approval.
- Concurrent accept simulation.
- Backup restore and log-redaction review.
- Full journey with a real shop owner.

### Completed QA evidence (2026-12-22, physical vivo 1906 / Android 11 / 720×1544)

- **Stages 5–6 end-to-end journey:** active approved shop (`Screen replacement`, later `Battery replacement` too) viewed the eligible inbox with customer identity hidden, submitted a quote, customer compared estimates/sort controls, accepted with phone-sharing consent, shop saw accepted contact details, shop submitted a revision with reason, customer received the revision notification and approved it, and the database confirmed the expected accepted/superseded history rows and consent state.
- **New-request and revision path:** customer wizard Step 4 review submitted a second Xiaomi battery request (draft survived a picker interruption); shop inbox matched it after category update, quote form accepted labour/parts/timing/warranty/notes, and customer comparison displayed NPR 4,000, part quality, duration, and expiry. The DocumentsUI picker tiles did not respond to synthetic `adb` taps during the picker interruption; manual photo picker interaction remains part of the human pass (Stage 4 had previously uploaded and displayed a photo on the same device).
- **Offline and retry:** with the local API stopped, **My requests** showed the network error banner; tapping **Try again** while still offline left the error; after restarting the API, **Try again** refreshed the token and loaded requests (`200`) with the banner cleared.
- **Slow network/timeout:** through a local delaying TCP proxy, 2.5-second latency showed the `Signing in...` button state at 0.7 s and loaded Home by 5.7 s; a 25-second delayed response exceeded the 20-second receive timeout and surfaced the retry banner rather than hanging indefinitely.
- **Release APK:** release build fails with no signing properties, refuses debug-signing fallback, and builds/verifies with operator-supplied properties outside the repository. The signed test APK (v2 signature, non-debuggable, production `APP_ENV`, placeholder HTTPS URL) installed and launched to the welcome screen on the vivo 1906. It is not a distributable artifact because its API host is a placeholder.
- **Accessibility guidelines (2026-12-25, widget tests):** 14 tests run `androidTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` across primary screens, modals, and scrolled content; all pass. The contrast audit found the welcome eyebrow text at 3.47:1 on the primary panel (below WCAG AA 4.5:1 for 11 px text); switched it to `AppColors.accentOnPrimary` (`#FFD98A`), measured at 4.74:1.
- **Not yet verified manually:** TalkBack audio pass, on-device 200% text rendering, manual gallery permission denial/large file/unsupported format and 3-photo limit, upload failure/remove, draft cancellation, double-tap submit, session expiry during a form, manual authorized-matrix review with real operators, off-host backup restoration, and the 3–5 shop pilot window (plan: [pilot_plan.md](../development/pilot_plan.md)).

## 8. Coverage and review

- High branch coverage for authorization policies and quote state transitions.
- High coverage for authentication, uploads, request lifecycle, and acceptance.
- Do not use a single global coverage number as a quality claim.
- Review tests for meaningful assertions, not just execution.
- Add a regression test for every security or correctness bug.

## 9. Status

Stages 1–6 are implemented and executed locally against PostgreSQL 16.16 and Flutter 3.50.3; Stage 7 hardening and device QA checks are complete locally, with production credentials and pilot operations remaining. Counts below are cumulative test-suite sizes, not a coverage claim.

| Stage | Backend (`pytest`) | Mobile (`flutter test`) | Focus added |
|---|---|---|---|
| 1 — Foundations | 25 | 14 | Configuration, Dio factory, secure storage, health/readiness, Problem Details, body limits, security headers |
| 2 — Authentication | 68 | 50 | Password hashing, JWT claims/expiry, refresh rotation/reuse/family revocation, suspension, lockout, throttling, profile updates, password change, auth routing guards |
| 3 — Public catalogue | 88 | 77 | Catalogue filtering/sorting/pagination, inactive rows, literal-wildcard search, importer idempotency and deactivation, catalogue cubit races, unlisted-device fallback, selection flow |
| 4 — Requests and images | 110 | 101 | Partial drafts, client-UUID idempotency, submit/cancel transitions, lazy 14-day expiry, owner-only 404 scoping, image validation/re-encode/metadata stripping, upload limits/throttles, wizard, draft resume, photo upload/retry, request list/detail |
| 5 — Shop onboarding and inbox | 117 | 154 | Pending business creation with active owner, one owned business per user, profile/categories/service-area replacement and edit locks after closure, HTTP status immutability and no admin endpoints, CLI approval/suspension/closure/admin changes with structured logs, 403 non-active inbox, eligibility by area/category/status/expiry and own-member exclusion, privacy-safe shop detail and images retaining 404 for ineligible callers, `/auth/me` shop summary |
| 6 — Quotes and notifications | 131 | 263 | Quote submission/validation/privacy, comparison visibility, withdrawal, acceptance closing other quotes and revoking non-selected access, consent/account-phone `422`, accepted-shop request/image access, revision of submitted and accepted quotes with the five-row lineage cap and approve/decline, request/quote lazy and CLI expiry, append-only history runtime-role denial, owner-scoped notifications and read state, shared `quote-mutation` throttle, Flutter quote/notification API parsing, failure mapping, cubits, comparison sorting, acceptance/consent and revision sheets, shop estimate form/history/detail, unread badge/inbox/mark-read flows |
| 7 — Hardening | 141 | 288 | Pure ASGI body-size middleware enforcing declared and streamed JSON/multipart limits with `413` Problem Details, invalid/understated `Content-Length` cases, staging docs/OpenAPI `404`, no CORS headers, `Permissions-Policy`, 11 widget tests at 360×640 and 200% text scale across auth, home, notifications, request/quote, and shop screens, 14 accessibility-guideline widget tests (Android tap targets, labels, WCAG text contrast) across screens/modals/scrolled content, welcome eyebrow contrast fix (`3.47:1` → `4.74:1`); physical-device Stages 5–6 smoke, offline retry, slow-network, and signed release APK install/launch verified manually |

Backend checks (`ruff format --check`, `ruff check`, `mypy app tests`, `pytest` — 141 passed, `alembic check` — no drift at `0006_quotes`, `pip-audit --ignore-vuln CVE-2026-137940` — no other known vulnerabilities; the ignored Pillow advisory is not reachable because `ImageMath` is unused and TIFF uploads are rejected) and mobile checks (`dart format`, `flutter analyze`, `flutter test` — 288 passed, debug APK build) pass locally. GitHub Actions run #4 on `61d184e`, the hardening commit `82445d7` (run `50829491123`), and the release-signing/pilot-plan commit `fa2af7d` (run `51614073070`) completed with Backend and Mobile jobs green. Docker Compose database startup remains unverified locally (Docker is unavailable on the development machine); backups were drilled against a Homebrew PostgreSQL 16.16 cluster using the `postgresql@16` client binaries.

Physical-device QA evidence is recorded in section 7: the Stage 4 debug APK passed registration, catalogue selection, photo upload/display, draft resume, submit, detail, and list checks on a physical vivo 1906 (Android 11); during Stage 7 the same class of device verified the complete Stages 5–6 shop/request/quote/comparison/acceptance/consent/revision/notification journey, a second wizard-created request through shop quote submission and customer comparison, offline retry after backend restart, slow-network loading and timeout behavior, and install/launch of the signed release APK (v2 signature, non-debuggable, placeholder HTTPS API). Release signing is enforced by `mobile/android/app/build.gradle.kts` from an operator-supplied properties file outside Git; the locally generated QA keystore is outside the repository and placeholder release APK is not distributable. The pilot plan and aggregate metrics SQL (`infra/sql/pilot_metrics.sql`) were tested against the local development database. Automated accessibility-guideline tests (`mobile/test/widget/accessibility_test.dart`) pass locally and caught/fixed the welcome eyebrow contrast; human TalkBack/on-device 200% verification remains. Remaining: production release keystore and real HTTPS APK distribution, human TalkBack/on-device 200% pass, manual upload/picker/session/duplicate-submit edge cases, end-of-Stage-6 human authorization-matrix and state-machine review, off-host backup scheduling/restore drill, and the 3–5 shop/four-week pilot measured per [pilot_plan.md](../development/pilot_plan.md).
