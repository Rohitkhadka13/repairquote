# Architecture Decisions

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10

Each decision records the choice, rationale, consequences, and alternatives. Status values: accepted, proposed, superseded.

## AD-001 — Monorepo

**Status:** Accepted

Use one repository with `mobile/`, `backend/`, `docs/`, `infra/`, and CI workflows.

**Why:** One small team, shared contracts, atomic documentation/code changes, simple CI and review.

**Consequences:** Path-scoped CI jobs; no cross-project hidden coupling; mobile and backend versioning stay coordinated.

**Alternatives:** Separate repositories. Rejected for MVP overhead.

## AD-002 — Modular monolith

**Status:** Accepted

Deploy one FastAPI application with feature modules, not microservices.

**Why:** Small workload, transaction-heavy quote flows, zero-budget operations, ease of debugging and testing.

**Consequences:** Enforce module boundaries by review and import discipline. Scale by process/DB upgrades before splitting services.

**Alternatives:** Microservices, serverless functions. Rejected for unnecessary operational cost.

## AD-003 — Synchronous SQLAlchemy 2.x

**Status:** Accepted

Use synchronous SQLAlchemy with psycopg 3 and synchronous FastAPI endpoints.

**Why:** The database workload is small; sync code avoids async session leaks, lazy-load surprises, and complex test setup. FastAPI runs sync endpoints in a thread pool.

**Consequences:** Do not mix async DB sessions carelessly. Long-running work moves to CLI jobs. Revisit only with measured need.

**Alternatives:** Async SQLAlchemy/asyncpg. Deferred.

## AD-004 — JWT access + rotating opaque refresh tokens

**Status:** Accepted

15-minute HS256 access JWT; 30-day opaque refresh token stored only as a SHA-256 hash, with rotation and family reuse detection.

**Why:** Native-mobile-friendly, short exposure window, revocable sessions, no cookie/CSRF surface in the MVP.

**Consequences:** Client must implement single-flight refresh. Reuse or lost-rotation responses may force login. Access tokens remain valid until expiry after suspension (max 15 minutes); protected endpoints also check user status on every request.

**Alternatives:** Server sessions only; long-lived JWTs; cookies. Cookies deferred until a web client exists.

## AD-005 — Immutable quote revisions

**Status:** Accepted

Submitted quotes are never edited. Changes create a new quote row linked by `supersedes_quote_id`; accepted quotes require customer approval for revisions.

**Why:** Auditability, trust, and protection against silent price changes.

**Consequences:** More rows and state handling; no cheap typo editing. Revisions need clear UI and a reason.

**Alternatives:** Mutable quote plus history. Rejected because audits can diverge from current data.

## AD-006 — Integer NPR amounts

**Status:** Accepted

Store labour and parts as non-negative integer Nepalese rupees; generate the total in PostgreSQL.

**Why:** Whole-rupee estimates match the market; avoids floating-point and decimal serialization errors.

**Consequences:** Not suitable for paisa or multi-currency without migration. UI must use integer money formatting.

**Alternatives:** Numeric(12,2), minor units. Deferred.

## AD-007 — Private local image storage

**Status:** Accepted

Store validated/re-encoded images on a private local volume outside the web root, behind a storage abstraction. Serve only through authenticated API endpoints.

**Why:** Zero-cost, simple, avoids public buckets, and allows later S3/MinIO migration.

**Consequences:** Backups must include the image volume; app and storage must be co-located. No CDN/signed URLs in MVP.

**Alternatives:** S3-compatible storage now. Deferred.

## AD-008 — One Flutter app, role switch

**Status:** Accepted

Ship one Android app for consumers and shop owners. Shop capability is derived from an active business membership; routes and UI differ.

**Why:** One codebase, one APK, faster validation, no second app/web build.

**Consequences:** Shared navigation and auth state; role-specific guards and screens. Shop owners may also use consumer features.

**Alternatives:** Consumer app plus web shop dashboard; manual WhatsApp shop workflow. Deferred/rejected for MVP.

## AD-009 — Area/category broadcast to approved shops

**Status:** Accepted

Requests are visible to approved shops whose active service areas include the request area and whose repair categories include the request category.

**Why:** Best early liquidity; avoids requiring customers to know shops.

**Consequences:** Shops see request details/photos while open; mitigate with manual approval, area-only customer data, access revocation, and rate limits. Own-member requests are excluded.

**Alternatives:** Customer selects shops; operator concierge. Deferred.

## AD-010 — Manual shop approval, CLI-only administration

**Status:** Accepted

Businesses start `pending`; an operator approves/suspends via a server-side CLI. No HTTP admin API or admin UI in MVP.

**Why:** Prevents self-granted shop authority and reduces attack surface/build cost.

**Consequences:** Operator availability is required for pilot onboarding. CLI access must be protected and logged.

**Alternatives:** Self-service shop activation; admin web console. Rejected for MVP trust and scope.

## AD-011 — No RLS, Redis, Celery, AI, push, reviews in MVP

**Status:** Accepted

Authorization stays in the service/policy layer with least-privilege DB roles. Expiry uses lazy checks plus a CLI cron. Notifications are in-app. No AI/push/reviews.

**Why:** Avoid infrastructure and privacy/scope burdens that do not validate the core loop.

**Consequences:** Security relies on code discipline and tests; rate limits are per-process; revisit with a documented need.

**Alternatives:** RLS defense in depth, Redis limits, Celery, FCM, AI categorization. Deferred.

## AD-012 — English-first with i18n scaffolding

**Status:** Accepted

Ship English UI, externalize strings, and add Nepali after pilot feedback.

**Why:** Faster validation without closing the door on localization.

**Consequences:** Nepali accessibility is delayed; plan font, translation, layout, and QA work before adding it.

**Alternatives:** Bilingual launch; Nepali-first. Deferred.

## AD-013 — Lean living documentation

**Status:** Accepted

Start with a small set of high-value documents; generate OpenAPI from FastAPI; split documents only when content justifies it.

**Why:** Documentation that mirrors every proposed file becomes stale and consumes limited development time.

**Consequences:** Some requested documents are merged initially. Maintain consistency and update docs with code changes.

**Alternatives:** Create the full documentation tree immediately. Rejected as documentation debt.

## AD-014 — UUID primary keys and UTC timestamps

**Status:** Accepted

Use UUIDs for user-facing entities and `timestamptz` in UTC. Display Nepal time in the client.

**Why:** Non-sequential public identifiers, safer merges/imports, explicit timezone handling.

**Consequences:** Slightly larger indexes; debugging requires UUIDs. Nepal offset (UTC+05:45) must be handled in display and test fixtures.

**Alternatives:** Bigint IDs; local-time storage. Rejected.

## AD-015 — Server-derived roles; no role claims in JWT

**Status:** Accepted

Load user status and business membership from the database for each protected request. JWT contains identity/session claims only.

**Why:** Role changes, shop suspension, and admin revocation take effect immediately; no stale privilege claims.

**Consequences:** One or more indexed database reads per request. Acceptable at pilot scale.

**Alternatives:** Roles in JWT. Rejected for staleness and privilege-escalation risk.
