# RepairQuote — System Design

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10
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
| Flutter app | Consumer/shop UI, navigation, state, form validation, secure session handling, image compression, authenticated image rendering |
| FastAPI API | HTTP contracts, authentication, authorization, validation, business rules, transactions, image processing, error mapping |
| PostgreSQL | Durable relational data, constraints, transactions, quote uniqueness, status history, notifications |
| Private image storage | Re-encoded customer photos, inaccessible without API authorization |
| Operator CLI | Catalogue seeding, business approval/suspension, expiry processing, admin bootstrap, basic reports |
| CI | Formatting, linting, type checks, migrations, tests, dependency audits, APK build |
| Reverse proxy (deployment) | TLS, request limits, basic rate limiting, static error pages |

## 4. Module boundaries

Planned backend modules:

- `auth`
- `users`
- `catalog`
- `businesses`
- `repair_requests`
- `uploads`
- `quotes`
- `notifications`
- `admin_cli`

Dependency direction:

```text
router → service/policy → repository/model/database
                ↘ domain exceptions
core ← available to all; no feature-specific dependencies
```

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
- Cron/system timer for nightly expiry, image retention, and backups.
- Android signed APK distributed directly to pilot users.

Why one API worker: in-process rate limits and maintenance jobs are predictable. Scale horizontally only after moving rate limiting and maintenance coordination to shared infrastructure.

Production constraints:

- Database and image storage are not publicly accessible.
- Runtime database role cannot run migrations.
- API secrets injected through the environment.
- HTTPS required.
- OpenAPI/docs disabled or protected in production.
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
2. Server enforces 5 drafts/requests per user per day.
3. Client uploads up to three images to the draft; server validates, re-encodes, strips metadata, stores privately, and records metadata.
4. Submit validates device-or-custom-label XOR, category, area, description, ownership, and draft status.
5. Request becomes `submitted` with a 14-day expiry.
6. Eligible shop inbox query uses active business, service areas, repair categories, request status, own-member exclusion, and expiry.
7. Customers can cancel before acceptance; open quotes close and history is recorded.
8. Draft cleanup removes abandoned drafts and images after 7 days.

### 6.3 Image access

1. Request images are served only through an authenticated API endpoint.
2. Policy allows the owner; an active eligible shop while the request is open; the accepted shop; and an administrator.
3. All others receive 404.
4. Response is server-typed JPEG with `nosniff` and private/no-store caching.
5. Non-selected shop access ends when the request closes.

### 6.4 Quote submission and comparison

1. Shop must be active and eligible by area/category.
2. Server validates state, amounts, quality, duration, expiry, and warranty.
3. Server computes total; client-supplied totals are rejected or ignored.
4. One submitted quote per business/request is enforced by a partial unique index.
5. Customer sees all current quotes for their request; shops see only their own.
6. Viewing sets `viewed_at`; it is not a lifecycle status.

### 6.5 Quote acceptance

Executed in one database transaction:

1. Lock request and quote rows.
2. Verify request owner, request `submitted`, quote `submitted`, unexpired, and belonging to request.
3. Record acceptance and optional contact consent.
4. Set request to `accepted`.
5. Set all other submitted quotes to `closed` with history.
6. Commit.
7. Unique accepted-quote constraint resolves races; one request wins, the other gets 409.

### 6.6 Revisions

- A revision is a new immutable quote row with `supersedes_quote_id`.
- Revising a submitted quote supersedes it immediately.
- Revising an accepted quote creates a submitted revision while the old quote remains accepted.
- Customer approval moves old accepted → superseded and new → accepted in one transaction.
- Customer decline leaves the old accepted quote active and the revision declined.
- Revision reason is mandatory; chain length is capped.

### 6.7 Expiry and notifications

- Quote expiry is checked on read and acceptance, then persisted by a nightly CLI job.
- Request expiry is 14 days; accepted requests are exempt.
- In-app notifications are written for quote submitted, accepted, declined, revised, withdrawn, request cancelled, and request expired.
- No Celery/Redis; the CLI job is idempotent and can be run manually.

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
