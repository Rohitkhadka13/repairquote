# RepairQuote — Security Design and Threat Model

- **Status:** Stages 1–6 implemented locally; Stage 7 hardening, device QA, accessibility-guideline tests, release-signing pipeline, and pilot plan complete locally; remote CI on `fa2af7d` green; production keystore/off-host backup custody, human TalkBack/authorization review, and pilot remaining
- **Last updated:** 2026-12-24
- **Scope:** MVP Android app, FastAPI API, PostgreSQL, private image storage, operator CLI

## 1. Security goals

1. Only the right user and business can access a request, quote, or image.
2. Customers cannot grant themselves shop or administrator authority.
3. Shops cannot alter another shop’s quote or silently change accepted prices.
4. Sessions can be revoked and token theft has a bounded impact.
5. Customer identity and photos remain private until sharing is intended.
6. Uploaded files cannot execute, exhaust the server, or leak metadata.
7. Errors and logs do not expose secrets or personal data.
8. The database and backups are not reachable with excessive privilege or from the public internet.
9. Abuse, spam, and scraping are constrained and observable.
10. The product never claims verification or guarantees it does not provide.

## 2. Assets and trust boundaries

**Assets:** passwords and sessions; email/phone; request descriptions and photos; quote prices and terms; business ownership/admin authority; database and backups; customer trust and availability.

**Trust boundaries:**

- Android app ↔ API over HTTPS.
- API ↔ PostgreSQL.
- API ↔ private image storage.
- Operator CLI ↔ database.
- Shop viewer ↔ customer-submitted photos.
- CI/secrets ↔ deployment environment.

**Assumptions:**

- Android OS and network are not guaranteed secure.
- TLS is terminated by a trusted reverse proxy.
- Shops are manually reviewed but not legally verified.
- No payment data is handled.
- The operator host is maintained and access-controlled.

## 3. Authentication

- Email + password, optional phone. Phone is not an authentication factor in MVP.
- Passwords hashed with Argon2id; 64 MiB memory, 3 iterations, parallelism 4, 32-byte hash, 16-byte salt. Hashes are upgraded on successful login when parameters change.
- Minimum 10 characters, maximum 128; no composition rules; password-manager support.
- Generic login errors; dummy hash verification for unknown accounts; progressive account lockout at 5 failures (5 minutes), 10 failures (30 minutes), and 15 failures (24 hours).
- Access token: HS256 JWT, 15 minutes, claims `sub`, `jti`, `typ`, `iss`, `aud`, `iat`, `exp`. No email, role, phone, or admin flag.
- Refresh token: 32+ random bytes, only SHA-256 hash stored; 30-day absolute lifetime; rotation on refresh; session-family reuse detection revokes the family.
- Logout revokes the current family; logout-all revokes every family; password change revokes every session, including the one that made the change, so the client must sign in again.
- Access token is held in memory on mobile; refresh token in `flutter_secure_storage`.
- All protected requests load the user and account status from the database; suspension takes effect immediately even if an access token is still valid.
- Password reset (once email is configured): single-use hashed token, short expiry, generic response, session revocation after reset.
- Email verification: non-blocking initially; required before enabling email-dependent recovery in production.
- Administrator accounts are promoted only by CLI; no API path can set `is_platform_admin`.

## 4. Authorization

- Server-side policy functions cover every object and action.
- Roles are database-derived: active user, active business membership, active business, platform admin.
- A user may be both consumer and shop owner.
- Shops can access only eligible requests and their own quotes.
- A business cannot quote a request created by its own member, and own-member requests are excluded from its inbox and image access.
- Shop inbox and image visibility requires an `active` business with a matching service area and repair category on a `submitted`, unexpired request. `pending`, `suspended`, and `closed` businesses cannot use the inbox; ineligible objects return `404`.
- Business status and operator approval are server/CLI-controlled. HTTP schemas forbid status, approval, owner, and admin fields; only the operator CLI can approve, suspend, close, or change admin status.
- The request owner can accept or decline quotes on their own request and approve/decline pending revisions. The owning shop receives `403` for accept/decline; unrelated callers receive `404`.
- Only the owning active shop can submit, withdraw, or revise its quotes. Shop errors distinguish missing capability (`403`: no owned business or non-active business on shop tools) from object-level denial (`404`: absent, another shop's quote, or ineligible request/image). `GET /shop/quotes/{id}` requires an active owning business; `GET /quotes/{id}/history` and related quote endpoints keep unrelated callers at `404`.
- Quote visibility is role-filtered: a customer sees only current (`submitted`/`accepted`) quotes on their own request via the comparison list and any quote of their own via detail/history; a shop sees only its own quotes, including its quote history, and a privacy-safe request summary without description, photos, or customer identity.
- Customer identity and shop contact rules:
  - `GET /businesses/{id}` returns a public-safe business profile only to an authenticated customer with an existing quote relationship from that business on their own request; it omits business status, approval metadata, owner info, and exact street address/landmark.
  - A shop receives customer name and phone only through `customer_contact` on a quote that is currently `accepted`, has `share_phone = true`, has a recorded `contact_share_consent_at`, and whose customer account still has a phone. In every other quote status, and for pending revisions, `customer_contact` is null. Shop request/inbox/detail views never include customer identity, phone, or exact address.
  - Customers accepting without phone sharing still select the shop, but no contact is revealed. Requesting phone sharing without an account phone returns `422` with field `phone`, code `required_for_consent`. Revision approval copies the accepted quote's consent state; it does not allow changing consent implicitly.
- Accepted-shop image access: the active business owning the accepted quote on an `accepted` request can read request images. Non-selected shops, ineligible shops, and non-active shops receive `404` once the request closes; the owner retains access.
- Business status and operator approval are server/CLI-controlled. HTTP schemas forbid status, approval, owner, admin, total, and actor fields; only the operator CLI approves, suspends, closes, changes admin status, or runs the expiry job.
- Object-level unauthorized access returns 404; function-level missing capability may return 403.
- Input schemas forbid unknown fields and never accept role, ownership, status, totals, or user IDs from clients.
- Output schemas are role-specific.
- UI hiding is not a security control.
- The public catalogue exposes curated, non-personal reference data only. It is read-only over HTTP; changes require database access through the seed/CLI path.
- Catalogue search input is length-bounded and escapes `%` and `_` so wildcard-heavy queries cannot bypass intended matching or amplify scans.

### Authorization matrix

| Action | Consumer owner | Eligible shop | Accepted shop | Admin |
|---|---|---|---|---|
| View request | Yes | Open + eligible | Yes | Support-only, logged |
| View images | Yes | Open + eligible | Yes | Support-only, logged |
| Create quote | No | Yes | No | No |
| See competitor quotes | Yes | No | No | No |
| Accept/decline | Yes | No | No | No |
| Withdraw/revision | No | Withdraw/revise own submitted quote only | Revise own accepted quote (customer approval; withdraw not allowed) | No |
| Approve revision | Yes | No | No | No |
| Change business status | No | No | No | CLI only |

**Stages 5–6 note:** request images are accessible to the consumer owner; to an eligible active business for an open, unexpired submitted request matching its service areas and repair categories (own-member requests excluded, Stage 5); and to the active business owning the accepted quote on an accepted request (Stage 6). Pending, suspended, closed, ineligible, non-selected, and unrelated callers receive `404`. Inbox endpoints return `403` for a user with no owned business or a non-active business; object-level ineligibility returns `404` and never confirms that a request exists. `GET /shop/repair-requests/{id}` also serves the active accepted shop for its accepted request without exposing customer contact. Quote acceptance/decline by the request owner is allowed; the owning shop gets `403` and unrelated callers `404`. `GET /quotes/{id}` returns a role-specific schema and records `viewed_at` only on customer reads. `GET /quotes/{id}/history` and `GET /shop/quotes/{id}/history` expose only role-safe actors (`customer`, `shop`, `system`), not user IDs.

## 5. API security

### OWASP API Top 10 mapping

| Risk | Controls |
|---|---|
| API1 BOLA | Scoped queries, policy functions, 404s, IDOR tests |
| API2 Broken auth | Argon2id, short JWT, rotating hashed refresh tokens, throttling, revocation |
| API3 Property-level auth | Explicit input/output schemas, `extra=forbid`, no client-owned fields |
| API4 Resource consumption | Rate limits, body/upload limits, pagination max 50, DB timeouts |
| API5 Function-level auth | Separate consumer/shop dependencies, admin CLI only, DB-derived roles |
| API6 Sensitive flows | Manual shop approval, quote/revision limits, acceptance transaction |
| API7 SSRF | No server-side fetching of user URLs in MVP |
| API8 Misconfiguration | Env validation, CORS off by default, headers, TLS, docs disabled in production |
| API9 Inventory | `/api/v1`, generated OpenAPI, no hidden admin endpoints |
| API10 Third parties | Minimal dependencies, lockfiles, audits, no AI/maps/SMS integrations |

### Rate limits (initial)

| Scope | Limit |
|---|---|
| Login | 5/min/IP + progressive account lockout |
| Registration | 3/hour/IP |
| Refresh | 30/min/IP |
| Draft/request creation | 5/day/user |
| Quote/revision (shared `quote-mutation` budget) | 10/day/shop; failed/duplicate attempts also consume it |
| Image upload | 20/hour/user |
| Image reads | 120/hour/user |
| General authenticated | 120/min/IP |
| Public catalogue | 240/min/IP |

Per-IP and per-user request limits are per-process in the MVP; production also applies proxy-level limits or shared storage. Account lockout state persists in PostgreSQL.

### Request bounds

- General JSON body: 1 MB.
- Multipart body: 8,650,752 bytes, with a separate streaming cap of 8 MB per image and a maximum of 3 images per request.
- Body limits are enforced for both the declared `Content-Length` header and streamed request chunks; invalid `Content-Length` returns `400`, and declared or chunked/understated-length bodies above the JSON or multipart cap return `413` (`urn:repairquote:error:request-too-large`) with `Connection: close`.
- Image input: decoded JPEG/PNG/WebP, at most 40 megapixels and 12,000 px on either edge; output bounded to 1600 px on the longest edge as JPEG quality 82.
- Description: 2,000 characters.
- Notes/conditions: 1,000 characters each.
- Pagination: default 20, maximum 50.
- Quote expiry: 1–30 days.
- Quote revision lineage cap: five rows (initial estimate plus up to four revisions).
- Quote costs: each 0–1,000,000,000 NPR; combined total capped at signed 32-bit max (2,147,483,647); totals are server-generated.
- Revision reason: mandatory, trimmed non-blank, 1–500 characters; decline reason optional, trimmed non-blank, at most 500 characters.

### Headers, CORS, errors

- HTTPS with HSTS in deployment.
- `X-Content-Type-Options: nosniff`.
- Frame denial (`X-Frame-Options: DENY`), `Referrer-Policy: no-referrer`, `Permissions-Policy: camera=(), microphone=(), geolocation=()`.
- No wildcard CORS and no CORS headers by default. Mobile clients do not need CORS; add an explicit allowlist only for a future web client.
- OpenAPI docs (`/docs`, `/redoc`, `/openapi.json`) are served only in development/test; staging and production return `404` Problem Details (integration-tested for staging).
- RFC 9457 Problem Details with safe messages.
- Generic 500 response plus correlation ID.
- 401 for invalid auth; 403 for missing function-level role; 404 for inaccessible objects.
- `Retry-After` on 429.

### Logging and audit

- Structured logs with request ID, method, path, status, duration, actor UUID where authenticated.
- Do not log passwords, tokens, Authorization headers, request bodies, query search text, email, phone, image data, or storage paths.
- Append-only `quote_status_history` and `repair_request_status_history` are the business audit trail for every quote/request status change. Both runtime and migration code append through the service layer; there are no update/delete endpoints.
- Quote lifecycle events (`quote_submitted`, `quote_revised`, `quote_withdrawn`, `quote_accepted`, `quote_declined`) and conflicts log identifiers only (`quote_id`, `request_id`, `business_id`, `supersedes_quote_id`, `revision`, constraint name); no customer identity, contact details, or free-text terms.
- Operator approvals, suspensions, closures, catalogue changes, and admin promotion/demotion are logged. Business status events include `business_id`, operator `user_id`, `previous_status`, `new_status`, and optional `reason`; never customer data. Logs use an explicit extra-field allowlist.
- Security events: repeated login failures, repeated 403/404 on protected objects, upload rejection spikes, refresh-token reuse.
- No external APM in the MVP; optional free error tracking must be scrubbed and consented.

### Idempotency and concurrency

- Unique client request UUID prevents duplicate drafts on retries.
- One submitted quote per business/request, one accepted quote per request, and at most one current submitted successor per quote are enforced by partial unique indexes.
- Submit/withdraw/accept/decline/revision approval are state-aware and safe to retry where specified. Revision of a submitted quote releases the one-open-quote slot and inserts the successor in one transaction; revision of an accepted quote stays pending until customer approval, which atomically moves old accepted → superseded and new → accepted, copying consent fields.
- Customer acceptance/decline and revision approval use request and quote row locks, with the unique accepted-quote index as the race backstop; conflicts return `409` `urn:repairquote:error:quote-not-acceptable` or a generic safe conflict.
- Expiry is lazy on reads/transitions and persisted by idempotent CLI `app.cli.expire_quotes` using the same locked lifecycle layer; concurrent lazy expiry and CLI runs stay idempotent.
- No automatic mobile retries for non-idempotent requests.

## 6. Database security

- Roles: owner, migrator, runtime app; runtime cannot alter schema or role permissions.
- Audit/history tables (`quote_status_history`, `repair_request_status_history`): the runtime app role can `SELECT`/`INSERT`; the `0006_quotes` migration revokes `UPDATE, DELETE, TRUNCATE` from `repairquote_app` inside a guarded `DO` block and grants only `SELECT, INSERT` when the role exists. Database tests verify write attempts are denied. The runtime role still cannot alter schema or role permissions.
- No superuser connection from the API.
- PostgreSQL is localhost-only in development and private in production.
- TLS in production; verify certificates where supported.
- Parameterized ORM queries only.
- Separate development, staging, and production credentials/databases.
- Nightly encrypted database and image-volume backups; monthly restore test. `infra/backup/backup.sh` and `infra/backup/restore.sh` (runbook in `infra/backup/README.md`) implement OpenSSL AES-256-CBC/PBKDF2 (200,000 iterations) encryption, `0600` passphrase files, `0700` directories, `0600` artifacts, SHA-256 sidecars, and restore guards against non-empty targets and checksum mismatches. Both a schema/image drill at `0006_quotes` and a data drill at `0005_businesses` upgraded to `0006_quotes` passed locally; off-host scheduling and production key custody remain operator tasks.
- **Android release signing:** `mobile/android/app/build.gradle.kts` requires operator-supplied `key.properties` via `REPAIRQUOTE_KEY_PROPERTIES` or ignored `mobile/android/key.properties` containing `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`. Release tasks fail at configuration when credentials are absent and never fall back to debug signing. Keystore and properties files live outside Git with `0600` permissions and password-manager custody; release builds require HTTPS (`API_BASE_URL`). A disposable QA key built a v2-signed, non-debuggable release APK that installed on a physical device; the production keystore and real HTTPS endpoint remain operator tasks before distribution.
- Backups contain PII and are access-controlled; dumps, artifacts, and passphrase files must stay outside the repository.
- Migrations are backed up and reviewed; no manual production schema edits.
- Retention and anonymization are enforced by jobs and documented.
- RLS deferred; revisit when multi-tenant/regulatory pressure justifies it. App-layer policies remain mandatory regardless.

## 7. Image upload security

1. Owner-only upload to a draft; non-draft or non-owner requests return `409`/`404`.
2. Maximum 3 images, 8 MB streaming cap per image, and a 8,650,752-byte multipart body cap.
3. Allow only JPEG/PNG/WebP verified from decoded content, never filename or client content type.
4. Reject SVG, GIF, HEIC, PDF, archives, malformed files, and images over 40 megapixels or 12,000 px per edge.
5. Pillow decompression-bomb limits protect against pixel bombs; EXIF orientation is applied before resizing.
6. Re-encode as JPEG quality 82 with metadata stripped (EXIF/GPS/XMP/ICC); bound the longest edge to 1600 px and flatten alpha onto white.
7. Random server-generated storage keys `{request_uuid}/{uuid4_hex}.jpg`; private storage outside the web root, directories `0700`, files written atomically with mode `0600`.
8. Serve only through the authenticated owner-scoped endpoint as `image/jpeg`, with global `nosniff`, `Cache-Control: private, no-store`, and inline disposition.
9. Since Stage 5, images are readable by the request owner; by an eligible active business whose service areas and repair categories match an open, unexpired submitted request, excluding requests created by any member of that business; and, since Stage 6, by the active business owning the accepted quote on an `accepted` request. Pending/suspended/closed shops, ineligible/non-selected requests, missing files, and all other callers receive `404`. Non-selected shops lose access as soon as another quote is accepted, the request is cancelled, or the request expires. Admin/support access has no routine API path and must be logged if added.
10. Delete drafts/orphans after 7 days; terminal request images after 90 days. These cleanup jobs are specified but not yet scheduled. Overdue submitted requests expire lazily after 14 days and overdue submitted quotes expire lazily at `expires_at`; `app.cli.expire_quotes` persists both idempotently.
11. No antivirus in MVP; document residual risk.
12. No OCR/AI; warn users about visible personal information. The mobile picker compresses before upload and the server re-encodes again.

## 8. Privacy and legal

- Collect the minimum: account identity, optional phone, device/category/description, area, photos, quotes.
- No IMEI, serial number, national ID, exact address, or payment data.
- Area-level locality only; exact meeting details are exchanged directly between customer and selected shop.
- Customer identity and contact details are hidden from shops until acceptance and explicit phone-sharing consent (Stage 6). Eligible shops see only the area, device, repair category, description, and photos; accepted shops reopen the same privacy-safe request detail. Customer name and phone appear only in the accepted quote's `customer_contact` when `share_phone` is true, `contact_share_consent_at` is recorded, and the account still has a phone. Accepting without sharing, declining, withdrawing, expiration, or supersession all keep contact hidden; revising an accepted quote produces a pending revision whose contact view stays null until approval (approval copies the old consent). Whether a non-selected customer has a phone is never revealed.
- Business contact is shown to a customer only in the context of estimates they received: `GET /businesses/{id}` requires an existing quote relationship on their own request and returns a public-safe profile without business status, approval metadata, or exact street address.
- Since Stage 5, eligible active shops can view photos on open requests matching their service areas and repair categories. The mobile shop inbox and detail screens display a privacy note explaining that customer identity, phone, email, and exact address are hidden; shop schemas omit those fields entirely. Tests prove ineligible, own-member, pending, suspended, and closed shop images return `404`, and that customer identity is absent from shop responses.
- Account deletion triggers anonymization and session revocation while retaining de-identified operational records.
- Nepal’s data-protection framework is evolving; obtain local legal review before public launch.
- Publish privacy policy, terms, estimate disclaimer, and shop terms before the pilot expands beyond invited users.

## 9. Threat model

| Threat | Severity | Mitigation | Residual risk |
|---|---|---|---|
| IDOR on requests/quotes/images | Critical | Scoped queries, policies, 404s, IDOR tests | Missed policy in new code |
| Role escalation to shop/admin | Critical | DB-derived roles, no client status fields, CLI-only admin | Operator credential compromise |
| Silent quote/price change | High | Immutable quotes, revisions, customer approval, history | Offline pressure |
| Token theft/replay | High | Short access token, rotating hashed refresh, family revocation, secure storage | Compromised device |
| Credential stuffing/brute force | High | Argon2id, generic errors, throttles | No MFA |
| Shop scraping photos/contact | High | Area-only data, hidden contact, access revocation, manual approval, limits | Screenshots/manual copying |
| Malicious upload | High | Content validation, re-encode, private non-executable storage, image-only serving | No antivirus |
| Spam requests/mass quotes | Medium | Rate limits, manual approval, blocking process | No phone verification/CAPTCHA |
| Fake shop/fraudulent quote | High | Manual approval, terms, audit, no verification claim | No legal identity check |
| Resource exhaustion | Medium | Body/upload/pagination limits, rate limits, timeouts | No WAF/DDoS service |
| DB/backup compromise | Critical | Least privilege, private network, TLS, encrypted backups, restore tests | Host compromise |
| Error/log leakage | Medium | Generic errors, redacted logs, correlation IDs | Operator log access |
| Supply-chain compromise | High | Lockfiles, minimal packages, CI audits, review | Upstream compromise |
| Password-reset takeover | High | Hashed single-use tokens, expiry, generic responses, session revocation | Email account compromise |
| Physical repair/privacy risk | High | Customer safety guidance, consent, terms | Shop conduct outside platform |

**Out of scope:** payments, escrow, repair quality, warranty enforcement, device diagnosis, disputes, legal identity verification.

## 10. Incident response (MVP)

1. Disable the affected account/business or revoke all sessions.
2. Preserve relevant logs and audit history; restrict access.
3. Rotate JWT/database/email/operator secrets if compromise is suspected.
4. Patch the root cause and add a regression test.
5. Restore from backup if integrity is lost; verify restoration.
6. Assess notification obligations with legal guidance.
7. Write a post-incident review without customer PII.

## 11. Go-live security checklist

- [ ] Authorization matrix reviewed and IDOR tests pass.
- [ ] Token rotation/reuse/logout tests pass.
- [ ] Upload validation, re-encode, EXIF stripping, and access tests pass.
- [x] Rate limits and body limits verified (declared and streamed JSON/multipart caps covered by unit/integration tests).
- [x] Release signing credentials stay outside Git; release builds fail without properties and reject debug-signing fallback (`flutter build apk --release` verified with an outside-repo QA key and placeholder HTTPS API URL).
- [ ] Production/pilot release keystore, password-manager custody, and signed APK built with the real HTTPS API endpoint distributed.
- [ ] Error responses and logs contain no secrets/PII.
- [ ] Production secrets are injected, not committed.
- [ ] Database roles verified; app cannot alter schema or audit history.
- [x] Backups encrypted and a restore has been demonstrated locally (off-host scheduling and production key custody still required).
- [ ] HTTPS, HSTS, CORS, and docs exposure verified (CORS absence and staging docs `404`s are integration-tested; TLS/HSTS termination is deployment verification).
- [x] Dependency audit reviewed (`pip-audit --ignore-vuln CVE-2026-137940` passes with 1 ignored). Pillow `13.0.0` is the latest release and has no fix yet for CVE-2026-137940 (advisory published 2026-12-22; `ImageMath` divide/modulo on crafted mode-I TIFF). RepairQuote does not import/call `ImageMath`, accepts only JPEG/PNG/WebP, and rejects TIFF with `unsupported-format` (regression-tested); remove the ignore once a fixed Pillow release is adopted. Remote CI audit step applies the same explicit ignore.
- [ ] Privacy policy, terms, and estimate disclaimers published.
- [ ] Manual abuse/support process documented.
- [x] Automated accessibility guidelines verified (`mobile/test/widget/accessibility_test.dart`: Android tap-target, labeled-target, and WCAG text-contrast checks across primary screens, forms, sheets, and dialogs; welcome eyebrow contrast raised to 4.74:1).
- [ ] Human screen-reader (TalkBack) and physical-device 200% visual pass completed; human end-of-Stage-6 authorization-matrix and quote state-machine review signed off.
- [ ] Pilot onboarding/measurement completed per [pilot plan](../development/pilot_plan.md) (3–5 shops, 20–30 requests over four weeks, weekly aggregate metrics from `infra/sql/pilot_metrics.sql`, incident log).
