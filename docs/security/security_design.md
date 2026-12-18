# RepairQuote — Security Design and Threat Model

- **Status:** Stages 1–5 implemented locally; shop onboarding, operator approval, and the eligible-request inbox included
- **Last updated:** 2026-12-18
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
- Only the request owner can accept/decline and approve revisions.
- Only the owning shop can withdraw/revise.
- Customer contact is hidden until acceptance with explicit consent.
- Non-selected shops lose request/image access when the request closes.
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
| Withdraw/revision | No | Own quote only | Own accepted quote | No |
| Approve revision | Yes | No | No | No |
| Change business status | No | No | No | CLI only |

**Stage 5 note:** request images are accessible to the consumer owner and, since Stage 5, to an eligible active business for an open, unexpired submitted request matching its service areas and repair categories (own-member requests excluded). Pending, suspended, closed, ineligible, and unrelated callers receive `404`. The accepted-shop image column above is the target policy for Stage 6 and is not implemented yet. Inbox endpoints return `403` for a user with no owned business or a non-active business; object-level ineligibility returns `404` and never confirms that a request exists.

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
| Quote/revision | 10/day/shop |
| Image upload | 20/hour/user |
| Image reads | 120/hour/user |
| General authenticated | 120/min/IP |
| Public catalogue | 240/min/IP |

Per-IP and per-user request limits are per-process in the MVP; production also applies proxy-level limits or shared storage. Account lockout state persists in PostgreSQL.

### Request bounds

- General JSON body: 1 MB.
- Multipart body: 8,650,752 bytes, with a separate streaming cap of 8 MB per image and a maximum of 3 images per request.
- Image input: decoded JPEG/PNG/WebP, at most 40 megapixels and 12,000 px on either edge; output bounded to 1600 px on the longest edge as JPEG quality 82.
- Description: 2,000 characters.
- Notes/conditions: 1,000 characters each.
- Pagination: default 20, maximum 50.
- Quote expiry: 1–30 days.
- Revision chain cap, proposed at five.

### Headers, CORS, errors

- HTTPS with HSTS in deployment.
- `X-Content-Type-Options: nosniff`.
- Frame denial and strict referrer policy where relevant.
- No wildcard CORS. Mobile clients do not need CORS; add an explicit allowlist only for a future web client.
- RFC 9457 Problem Details with safe messages.
- Generic 500 response plus correlation ID.
- 401 for invalid auth; 403 for missing function-level role; 404 for inaccessible objects.
- `Retry-After` on 429.

### Logging and audit

- Structured logs with request ID, method, path, status, duration, actor UUID where authenticated.
- Do not log passwords, tokens, Authorization headers, request bodies, query search text, email, phone, image data, or storage paths.
- Append-only quote/request status histories are the target business audit trail. Repair requests currently store current status plus transition timestamps; append-only history tables are still pending.
- Operator approvals, suspensions, closures, catalogue changes, and admin promotion/demotion are logged. Business status events include `business_id`, operator `user_id`, `previous_status`, `new_status`, and optional `reason`; never customer data. Logs use an explicit extra-field allowlist.
- Security events: repeated login failures, repeated 403/404 on protected objects, upload rejection spikes, refresh-token reuse.
- No external APM in the MVP; optional free error tracking must be scrubbed and consented.

### Idempotency and concurrency

- Unique client request UUID prevents duplicate drafts on retries.
- One open quote per business/request; one accepted quote per request.
- Submit/accept/withdraw are state-aware and safe to retry.
- Acceptance uses row locks and a unique partial index as the race backstop.
- No automatic mobile retries for non-idempotent requests.

## 6. Database security

- Roles: owner, migrator, runtime app; runtime cannot alter schema or role permissions.
- Audit/history tables (when added): app role can `INSERT`/`SELECT`, not `UPDATE`/`DELETE`.
- No superuser connection from the API.
- PostgreSQL is localhost-only in development and private in production.
- TLS in production; verify certificates where supported.
- Parameterized ORM queries only.
- Separate development, staging, and production credentials/databases.
- Nightly encrypted database and image-volume backups; monthly restore test.
- Backups contain PII and are access-controlled.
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
9. Since Stage 5, images are readable by the request owner or by an eligible active business whose service areas and repair categories match an open, unexpired submitted request, excluding requests created by any member of that business. Pending/suspended/closed shops, ineligible requests, missing files, and all other callers receive `404`. Accepted-shop access remains a Stage 6 policy; admin/support access has no routine API path and must be logged if added.
10. Delete drafts/orphans after 7 days; terminal request images after 90 days. These cleanup jobs are specified but not yet scheduled; overdue submitted requests expire lazily after 14 days.
11. No antivirus in MVP; document residual risk.
12. No OCR/AI; warn users about visible personal information. The mobile picker compresses before upload and the server re-encodes again.

## 8. Privacy and legal

- Collect the minimum: account identity, optional phone, device/category/description, area, photos, quotes.
- No IMEI, serial number, national ID, exact address, or payment data.
- Area-level locality only; exact meeting details are exchanged directly between customer and selected shop.
- Customer identity and contact details are hidden from shops until acceptance and explicit consent (Stage 6); eligible shops see only the area, device, repair category, description, and photos.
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
- [ ] Rate limits and body limits verified.
- [ ] Error responses and logs contain no secrets/PII.
- [ ] Production secrets are injected, not committed.
- [ ] Database roles verified; app cannot alter schema or audit history.
- [ ] Backups encrypted and a restore has been demonstrated.
- [ ] HTTPS, HSTS, CORS, and docs exposure verified.
- [ ] Dependency audit reviewed.
- [ ] Privacy policy, terms, and estimate disclaimers published.
- [ ] Manual abuse/support process documented.
