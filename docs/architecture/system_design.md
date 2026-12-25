# RepairQuote — System Design

- **Status:** Stages 1–6 implemented locally; Stage 7 hardening, device QA, accessibility-guideline tests, release-signing pipeline, and pilot plan complete locally; remote CI on `fa2af7d` green; production keystore/real HTTPS distribution, off-host backup custody, human accessibility/authorization review, and pilot remaining
- **Last updated:** 2026-12-24
- **Architecture:** Modular monolith

## 1. Goals and constraints

- One Flutter Android codebase supporting consumer and shop-owner roles.
- FastAPI backend with PostgreSQL.
- Secure object-level authorization and private image handling.
- Low operational cost; no Redis, Celery, Kubernetes, or paid integrations in the MVP.
- Deployable as one API process plus PostgreSQL and private image storage.
- Simple local development and straightforward testing.
- Ability to evolve into a web dashboard, object storage, and managed infrastructure later without rewriting the domain.

## 2. Context diagram

```mermaid
flowchart TB
    subgraph Android["Flutter Android app"]
        Consumer["Consumer experience"]
        Shop["Shop-owner experience"]
        Session["Auth, secure storage,<br/>router guards"]
    end

    Consumer --> API
    Shop --> API
    Session --> API

    API["FastAPI modular monolith<br/>/api/v1 · Bearer access JWT"]

    API --> Policy["Authentication + authorization policies"]
    Policy --> Services["Feature services<br/>auth · catalog · requests · businesses · quotes · uploads · notifications"]
    Services --> DB[("PostgreSQL 16+")]
    Services --> Images[("Private image volume<br/>outside web root")]
    API --> Logs["Structured logs + request IDs"]

    CLI["Operator CLI<br/>seed · approve · expire · promote admin"] --> DB
    CI["GitHub Actions"] --> API
```

## 3. Component responsibilities

| Component | Responsibility |
|---|---|
| Flutter app | Consumer/shop UI, navigation, state, form validation, secure session handling, image compression, authenticated image rendering, quote submission/comparison/sorting, acceptance/contact-consent sheets, revision approval/decline, shop estimate history, and in-app notification inbox with unread badge |
| FastAPI API | HTTP contracts, authentication, authorization, validation, business rules, transactions, image processing, error mapping |
| PostgreSQL | Durable relational data, constraints, transactions, quote/revision uniqueness, append-only quote and request status history, notifications |
| Private image storage | Re-encoded customer photos, inaccessible without API authorization |
| Operator CLI | Catalogue seeding/import, business approval/suspension/closure, admin promotion/demotion, request/quote expiry persistence (`app.cli.expire_quotes`), basic reports |
| CI | Formatting, linting, type checks, migrations, tests, dependency audits, APK build |
| Reverse proxy (deployment) | TLS, request limits, basic rate limiting, static error pages |

## 4. Module boundaries

Backend modules:

- `auth`
- `users`
- `catalog`
- `businesses`
- `repair_requests` (includes private image upload/storage pipeline)
- `quotes` (quote lifecycle, revisions, acceptance, expiry lifecycle shared with requests)
- `notifications`
- `admin_cli` (`app.cli.*` operator commands)

Rules:

- Routers do not contain SQL or business rules.
- Services own transactions and state transitions.
- Repositories are created where query composition or scoping justifies them; not as empty wrappers.
- Cross-module access goes through a module’s service/policy interface, not another module’s tables.
- Authorization policy functions are centralized and unit-tested.
- Shared kernel is limited to configuration, security primitives, errors, logging, database session, and time/money types.

## 5. Runtime and deployment

MVP deployment target:

- One FastAPI Uvicorn worker.
- One PostgreSQL instance.
- One private image volume/directory.
- Reverse proxy terminating TLS.
- Cron/system timer running `uv run python -m app.cli.expire_quotes` (idempotent request/quote expiry persistence); image-retention cleanup remains an operational follow-up.
- Scheduled encrypted backups of PostgreSQL and the private image directory using `infra/backup/backup.sh`, with periodic restore drills via `infra/backup/restore.sh` into a fresh scratch database (local drill passed; off-host scheduling and key custody are operator tasks).
- Android signed APK distributed directly to pilot users.

Why one API worker: in-process rate limits and maintenance jobs are predictable. Scale horizontally only after moving rate limiting and maintenance coordination to shared infrastructure.

Production constraints:

- Database and image storage are not publicly accessible.
- Runtime database role cannot run migrations.
- API secrets injected through the environment.
- HTTPS required.
- OpenAPI/docs disabled outside development/test; staging and production return `404` Problem Details.
- Request-body caps enforced on both declared `Content-Length` and streamed chunks (JSON 1 MiB, multipart 8,650,752 bytes) with `413` Problem Details.
- No production data in development.

## 6. Core flows

### 6.1 Authentication

1. Client submits email/password.
2. Server verifies Argon2id hash and account status.
3. Server issues a 15-minute access JWT and a 30-day opaque refresh token.
4. Refresh token raw value is returned once; only its SHA-256 hash is stored with a session family ID.
5. Client keeps the access token in memory and the refresh token in secure storage.
6. On 401, Dio performs a single-flight refresh, rotates the token, and retries the request once.
7. Reuse of a revoked refresh token revokes the family.
8. Logout revokes the family and clears client state and image caches.

### 6.2 Repair request

1. Client creates a draft with a client-generated UUID.
2. Server enforces 5 drafts/requests per user per day and records `null → draft` status history.
3. Client uploads up to three images to the draft; server validates, re-encodes, strips metadata, stores privately, and records metadata.
4. Submit validates device-or-custom-label XOR, category, area, description, ownership, and draft status, then appends `draft → submitted` history.
5. Request becomes `submitted` with a 14-day expiry.
6. Eligible active-shop inbox query uses active business, service areas, repair categories, request status, own-member exclusion, and expiry.
7. Customers can cancel before acceptance; cancelling a submitted request closes open quotes with history and notifications, while cancelling draft records history. Accepting a quote transitions the request to `accepted` with history.
8. Overdue submitted requests are expired lazily on reads/transitions and persisted by the idempotent expiry CLI; expiry closes open quotes with history and notifications.
9. Draft cleanup removes abandoned drafts and images after 7 days (specified; not scheduled yet).

### 6.3 Image access

1. Request images are served only through an authenticated API endpoint. All downloaded bytes are re-encoded JPEGs from private storage; `Image.network` is not used for private photos in Flutter.
2. Policy allows the owner; an eligible active shop while the request is a `submitted`, unexpired open request matching service areas and repair categories (own-member requests excluded); and, since Stage 6, the active shop owning the accepted quote on an `accepted` request.
3. All others receive `404`.
4. Response is server-typed JPEG with `nosniff` and private/no-store caching.
5. Non-selected shop access ends when another quote is accepted or the request is cancelled/expired; the accepted shop can continue loading photos from the accepted request detail.

### 6.4 Quote submission and comparison

1. Shop must own an `active` business eligible by area/category for the open request; otherwise `403` (non-active/no shop) or `404` (ineligible/absent).
2. Server validates state, integer NPR amounts, part quality, day range, expiry window, warranty/notes/conditions, and rejects unknown/extra fields (client cannot send total, status, ownership, revision number, or timestamps).
3. Server computes `total_cost_npr = labour_cost_npr + parts_cost_npr` (stored generated column) and `expires_at = now + expires_in_days` (1–30 days).
4. One current `submitted` quote per business/request is enforced by a partial unique index; resubmission while a current quote exists returns `409`.
5. Submitting and revising share a 10/day/shop mutation throttle (`quote-mutation`); validation failures and duplicates also consume it, and exhaustion returns `429` with `Retry-After`.
6. Customer sees only `submitted`/`accepted` quotes on their own request in the comparison endpoint (newest first; client sorts by newest/lowest total/fastest/expiring soon); shops see only their own quotes across all statuses.
7. Customer quote list does not set `viewed_at`; a customer quote-detail read sets it once. It is a timestamp, not a lifecycle status.
8. Submission appends quote history and notifies the request owner (`quote_submitted` with total). Shop quote responses embed a privacy-safe request summary without description, photos, or customer identity.

### 6.5 Quote acceptance

Executed in one database transaction (and the same handler distinguishes initial acceptance from revision approval):

1. Only the request owner may accept/decline; the owning shop gets `403`, unrelated callers `404`.
2. Lock request and quote rows.
3. Lazily expire an overdue request/quote first; then verify initial acceptance requires request `submitted`, quote `submitted`, unexpired, and share-phone consent has an account phone (`422` field `phone`, code `required_for_consent` otherwise).
4. Record acceptance, `accepted_at`, `share_phone`, and `contact_share_consent_at`; set request to `accepted`; append both quote and request history in the same transaction.
5. Close all other submitted quotes on the request as `closed` with history and notify their active shop members with `quote_declined` (“Estimate not selected”); notify active members of the accepting shop with `quote_accepted` including total.
6. Commit. Unique accepted-quote partial index plus row locks resolve races; one request wins, conflicting/unusable accept attempts get `409` `urn:repairquote:error:quote-not-acceptable`.
7. Repeating accept of the already-accepted quote is idempotent.

### 6.6 Revisions

- A revision is a new immutable quote row with `supersedes_quote_id` and the next `revision_no` for that request/business; `reason` is mandatory (trimmed 1–500 characters).
- Revising a `submitted` quote (on a submitted request) marks it `superseded` immediately with history and reason, releases the one-open-quote partial unique slot, and inserts the successor in the same transaction.
- Revising an accepted quote (on an accepted request) leaves the accepted quote active and creates a `submitted` revision that appears beside it in the customer comparison list awaiting explicit approval.
- Customer approval locks request and accepted quote, verifies the revision supersedes the current accepted quote of the same business, then atomically moves old `accepted → superseded` and revision `submitted → accepted`; request remains `accepted`; consent (`share_phone`, `contact_share_consent_at`) is copied from the old accepted quote; shop members get `quote_accepted` titled “Revision approved”.
- Customer decline marks only the pending revision `declined` (default history reason “Revision declined by the customer.”) and notifies the shop with “Revision declined”; the old accepted quote stays active. Declining an initial quote on an open request leaves the request open and other quotes untouched.
- Revision lineage is capped at five rows (initial + up to four revisions); the unique successor index allows at most one current `submitted` successor per quote while preserving old/declined links.
- Review rule: end-of-Stage-6 quote state-machine and authorization-matrix human review remains a required gate before pilot.

### 6.7 Expiry and notifications

- Request expiry is 14 days; accepted requests are exempt. Quote expiry is `expires_at` (1–30 days from creation); accepted quotes do not expire.
- Expiry is checked on reads/transitions (row-locked, idempotent) and persisted by the CLI job `uv run python -m app.cli.expire_quotes`, which uses the same lifecycle layer and is safe to run repeatedly from cron or manually.
- Request expiry/closure closes open submitted quotes with history and notifications in the same transaction. Standalone quote expiry records history but does not notify.
- In-app notifications are stored in PostgreSQL and written in the same transaction for: quote submitted, accepted, declined (including non-selected shops when another quote is accepted), revised, withdrawn, request cancelled, and request expired.
- Shop-targeted events fan out to every active business member; customer-targeted events go to the request owner. `data` stores identifiers and integer amounts only.
- API lists own notifications newest first with `unread_count`; mark-one-read is idempotent and owner-scoped, mark-all-read updates only the caller's unread rows. Flutter clears notification state on sign-out and shows an unread badge on signed-in app bars.
- No Celery/Redis; the CLI job is idempotent and can be run manually.

### 6.8 Customer contact and shop profile privacy

- Shop request/inbox/quote views never include customer name, phone, email, or exact address. A shop's `customer_contact` (`full_name`, `phone`) appears only on a quote that is currently `accepted`, has `share_phone = true`, has a recorded `contact_share_consent_at`, and whose customer account still has a phone; it is null in every other state.
- Accepting without phone sharing selects the shop without revealing contact. A pending revision never exposes contact. Non-selected shops never learn whether the customer had a phone.
- Customers can load a public-safe shop profile (`GET /businesses/{id}`) only for a business from which they have a quote on one of their own requests; the response excludes business status, approval/owner metadata, and exact street address/landmark.
- Flutter shop pages show a pinned privacy note and render contact only when the server returns it; customer quote details show consent status and collect phone-sharing consent in the acceptance sheet, reusing the sheet as the sole action-error surface.
- Flutter quote detail and shop quote detail tolerate secondary history/public-profile fetch failures by degrading to empty history/null profile while keeping the estimate and actions visible; failures of the primary quote fetch show retry UI.

## 7. Data and consistency

- PostgreSQL is the source of truth.
- Critical invariants are enforced by both service logic and database constraints.
- Money is integer NPR; totals are generated by the database from labour + parts.
- Timestamps are UTC `timestamptz`; UI displays Nepal time (UTC+05:45).
- UUIDs are used for user-facing entities.
- Append-only history tables record quote/request transitions.
- Idempotency:
  - unique `(consumer_user_id, client_request_id)` for drafts;
  - unique open quote per business/request;
  - unique accepted quote per request;
  - state-aware submit/accept/withdraw;
  - no automatic POST retries on mobile.

## 8. Security architecture

- Authorization is server-side and object-scoped; UI hiding is never a control.
- Roles are loaded from the database, not trusted from JWT claims.
- Access tokens are short-lived; refresh tokens rotate and are hashed at rest.
- Customer identity and contact are hidden from shops until acceptance with consent.
- Images are validated by content, re-encoded, metadata-stripped, stored privately, and served through authorization.
- RFC 9457 Problem Details for consistent, non-leaky errors.
- Request IDs correlate logs; logs exclude secrets and PII.
- Rate limits, size limits, pagination caps, and DB timeouts bound resource consumption.
- No SSRF surface: no user-supplied server-side URL fetching.
- No third-party AI, maps, SMS, or push services in the MVP.

Detailed controls: [Security design](../security/security_design.md).

## 9. Failure handling

- Network/API errors map to user-friendly failures with retry where safe.
- 401 triggers one refresh attempt; failure logs out.
- 409 conflicts explain the current state without exposing other users’ data.
- Image and request access denials return 404.
- Server errors return a generic problem response plus a request ID.
- Database transaction failures roll back cleanly.
- Upload processing failures delete temporary files.
- The app remains usable for browsing/cached session data when safe, but does not queue non-idempotent mutations offline.

## 10. Alternatives considered

| Alternative | Why not for MVP |
|---|---|
| Microservices | No scaling or team-size justification; adds operational and consistency cost |
| Serverless API | DB connection management, cold starts, local-dev complexity |
| Firebase/Supabase | Faster start but auth/data lock-in, pricing and security-model trade-offs |
| Async SQLAlchemy | No demonstrated MVP benefit; sync is simpler and easier to test |
| Redis/Celery | In-process rate limits and a CLI expiry job are sufficient |
| S3/Cloud storage | Local private volume behind a storage abstraction is cheaper; move later |
| RLS | Defense in depth later; app policies plus least privilege first |
| Separate shop app/web | One Flutter app validates both sides faster |
| Admin UI | CLI reduces attack surface and build time |
| AI-assisted diagnosis | Unreliable, privacy-sensitive, and not required to validate the marketplace |

## 11. Scale path

When justified:

1. Move images to private object storage with short-lived signed access after authorization.
2. Move rate limiting to the reverse proxy or shared store.
3. Add multiple API workers and managed PostgreSQL.
4. Add push/email notifications.
5. Add admin web UI and audit-log views.
6. Consider RLS where regulatory or multi-tenant requirements justify it.
7. Add payment/booking only after the estimate marketplace is validated.

## 12. Non-goals

Payments, escrow, reviews, chat, AI diagnosis, verified badges, repair completion tracking, maps, iOS, web dashboard, public shop directory, and automated shop ranking.
