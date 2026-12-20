# RepairQuote — API Contracts and Conventions

- **Status:** Stages 1–6 implemented locally; quotes, revisions, acceptance, contact consent, accepted-shop access, notifications, and the expiry CLI are included; Stage 7 next
- **Last updated:** 2026-12-19
- **Base path:** `/api/v1`
- **Source of truth at implementation:** generated OpenAPI schema from FastAPI
- **Transport:** HTTPS only in deployment; JSON except image upload/download

## 1. General conventions

- JSON keys use `snake_case`.
- Public identifiers are UUID strings.
- Timestamps are ISO-8601 UTC with an explicit `Z`/offset.
- Money fields are integer Nepalese rupees (`*_npr`).
- Retention/display: backend stores UTC; Flutter displays Asia/Kathmandu (UTC+05:45).
- Resource responses are returned directly, without an unnecessary envelope.
- Collections use `{ "items": [...], "total": n, "limit": n, "offset": n }`.
- Default page limit is 20; maximum is 50.
- Clients must not send `user_id`, role, ownership, status, accepted totals, or actor identity. The server derives them.
- Input models reject unknown fields (`extra="forbid"`).
- Responses use role-specific schemas; never expose password hashes, refresh-token hashes, admin flags to other users, competitor quotes, or customer contact before consent.
- Unauthorized access to an object returns **404**, not a confirmation that it exists.
- `201 Created` includes a `Location` header where applicable.
- `204 No Content` for successful deletions/logouts with no body.
- All protected endpoints require `Authorization: Bearer <access_token>`.
- The server returns `X-Request-ID`; clients may send a correlation ID but must not treat it as authentication.

## 2. Error contract

Use `application/problem+json` (RFC 9457):

```json
{
  "type": "urn:repairquote:error:quote-not-acceptable",
  "title": "Quote cannot be accepted",
  "status": 409,
  "detail": "This quote is no longer available.",
  "instance": "/api/v1/quotes/8d.../accept",
  "request_id": "req_01...",
  "errors": [
    { "field": "phone", "code": "required_for_consent", "message": "Add a phone number or decline contact sharing." }
  ]
}
```

- `detail` is safe for the end user.
- Validation errors include a field-level `errors` array; other errors may omit it.
- Do not return SQL, stack traces, internal class names, file paths, or upstream exception messages.
- `500` uses a generic detail and a request ID.
- `429` includes `Retry-After`.
- Error type URIs are stable application identifiers, not external links.

| Status | Use |
|---|---|
| 400 | Malformed request that is not a validation error |
| 401 | Missing/invalid/expired authentication |
| 403 | Authenticated but lacking the required function-level capability (for example, consumer calling a shop-only endpoint, or a pending/suspended/closed shop calling the inbox) |
| 404 | Object absent or not accessible to this actor (for example, an ineligible request or image for a shop) |
| 409 | State conflict, duplicate transition, expiry, already accepted |
| 413 | Body/file too large |
| 415 | Unsupported media type |
| 422 | Schema/field validation |
| 429 | Rate limit/throttle |
| 500 | Unexpected server failure |
| 503 | Dependency unavailable/readiness failure |

## 3. Endpoint inventory

### Authentication and users

| Method | Path | Access | Purpose |
|---|---|---|---|
| POST | `/auth/register` | Public | Create consumer account and issue token pair |
| POST | `/auth/login` | Public | Authenticate and issue token pair |
| POST | `/auth/refresh` | Refresh token | Rotate refresh token; issue new access token |
| POST | `/auth/logout` | Refresh token | Revoke current session family |
| POST | `/auth/logout-all` | Authenticated | Revoke all user sessions |
| GET | `/auth/me` | Authenticated | Current user and shop summary |
| PATCH | `/users/me` | Authenticated | Update name/phone only |
| POST | `/users/me/change-password` | Authenticated | Change password; revoke every session, including the current one |
| POST | `/auth/password-reset/request` | Public | Planned once email sender exists |
| POST | `/auth/password-reset/confirm` | Public | Planned once email sender exists |
| POST | `/auth/email-verification/request` | Authenticated | Planned |
| POST | `/auth/email-verification/confirm` | Public | Planned |

**Registration body:** `full_name`, `email`, `password`, optional `phone`.
**Login body:** `email`, `password`.
**Token response:**

```json
{
  "access_token": "...",
  "token_type": "bearer",
  "expires_in": 900,
  "refresh_token": "...",
  "refresh_expires_in": 2592000,
  "user": { "id": "...", "full_name": "...", "email": "...", "phone": null }
}
```

The refresh token appears only in auth responses, never in user/profile responses or logs.

**Current user (`GET /auth/me`):**

```json
{
  "user": { "id": "…", "full_name": "…", "email": "…", "phone": null, "status": "active", "email_verified_at": null, "created_at": "…" },
  "shop": { "id": "…", "name": "Himalayan Phone Care", "status": "pending" }
}
```

`shop` is the summary of the user's actively owned business, regardless of business status, or `null` when the user has no active owner membership. It never exposes another user's data or business contact details.

### Catalogue

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/catalog/brands?limit=&offset=` | Public | Active device brands |
| GET | `/catalog/models?brand_id=&q=&limit=&offset=` | Public | Search active models |
| GET | `/catalog/repair-categories?limit=&offset=` | Public | Active repair categories |
| GET | `/catalog/districts?limit=&offset=` | Public | Active districts |
| GET | `/catalog/areas?district_id=&limit=&offset=` | Public | Active areas in a district |

Catalogue reads are public and need no `Authorization` header. The mobile client deliberately skips access-token attachment and refresh handling for these calls, so an expired session cannot turn a public catalogue read into a forced sign-out.

All catalogue collections use the standard `{items,total,limit,offset}` envelope. `limit` defaults to 20 and is capped at 50; `offset` must be non-negative.

**Brand row:** `id`, `name`, `slug`.

```json
{
  "items": [{ "id": "…", "name": "Samsung", "slug": "samsung" }],
  "total": 13,
  "limit": 20,
  "offset": 0
}
```

**Model row:** `id`, `brand_id`, `brand_name`, `name`, optional `release_year`. The flat brand fields avoid an extra lookup in clients. `q` is a case-insensitive substring search capped at 80 characters; `%` and `_` are matched literally.

**Repair category row:** `id`, `name`, `slug`, optional `description`.

**District row:** `id`, `name`.

**Area row:** `id`, `district_id`, `name`.

Rules:

- Only active rows are returned. Models also require an active brand; areas require an active district.
- `/catalog/areas` requires a `district_id` UUID. An unknown or inactive district returns an empty page, not `404`.
- Invalid UUIDs, `limit` outside 1–50, negative offsets, or a `q` longer than 80 characters return `422`.
- Catalogue endpoints share a limit of 240 requests/minute/IP and return `429` with `Retry-After` when exhausted.
- Catalogue writes are CLI/seed-only. There are no create, update, or delete endpoints. Rows removed from a fixture are deactivated, never deleted while referenced.

### Businesses and shop profile

| Method | Path | Access | Purpose |
|---|---|---|---|
| POST | `/businesses` | Authenticated | Create pending business + owner membership + primary location |
| GET | `/businesses/{id}` | Authenticated with quote relationship | Public-safe shop profile for a customer who has a quote from it |
| GET | `/shop/business` | Shop owner | Own business, status, location, categories, service areas |
| PATCH | `/shop/business` | Shop owner | Update profile/location; status is immutable |
| PUT | `/shop/business/categories` | Shop owner | Replace opted-in repair categories |
| PUT | `/shop/business/service-areas` | Shop owner | Replace served areas |

**Create business body:**

```json
{
  "name": "Himalayan Phone Care",
  "description": "Screen and battery repairs in Baneshwor.",
  "phone": "9812345678",
  "area_id": "…",
  "address_line": "Near Baneshwor Chowk",
  "landmark": "Opposite the bank",
  "service_area_ids": ["…", "…"],
  "repair_category_ids": ["…", "…"]
}
```

- `name`, `phone`, and `area_id` are required. `service_area_ids` and `repair_category_ids` default to empty lists.
- A business belongs to the caller through an active `owner` membership. Creating a second business for the same active owner returns `409`.
- Duplicate IDs in `service_area_ids` and `repair_category_ids` are ignored. The primary `area_id` is automatically included in `service_areas` even if omitted from `service_area_ids`.
- `phone` is normalized to E.164 (Nepal mobile numbers use `+977` by default). Areas must be active and belong to an active district; categories must be active. Invalid or inactive selections return `422` field errors.
- New businesses always start `pending`, with `approved_at: null`; client-supplied status, owner, or approval fields are rejected by `extra="forbid"`.

**Business response:**

```json
{
  "id": "…",
  "name": "Himalayan Phone Care",
  "description": "Screen and battery repairs in Baneshwor.",
  "phone": "+9779812345678",
  "status": "pending",
  "location": {
    "id": "…",
    "area": { "id": "…", "district_id": "…", "district_name": "Kathmandu", "name": "Thamel" },
    "address_line": "Near Baneshwor Chowk",
    "landmark": "Opposite the bank",
    "is_primary": true
  },
  "service_areas": [
    { "id": "…", "district_id": "…", "district_name": "Kathmandu", "name": "Thamel" }
  ],
  "repair_categories": [
    { "id": "…", "name": "Screen replacement", "slug": "screen-replacement" }
  ],
  "created_at": "2026-02-01T09:00:00Z",
  "updated_at": "2026-02-01T09:00:00Z",
  "approved_at": null
}
```

- `description`, `address_line`, and `landmark` are trimmed, non-blank when present, and bounded (1,000 / 200 / 120 characters).
- `PATCH /shop/business` accepts any non-empty subset of `name`, `description`, `phone`, `area_id`, `address_line`, and `landmark`. Omitted fields are unchanged; explicitly sending `null` clears `description`, `address_line`, or `landmark`. `name`, `phone`, and `area_id` cannot be null. Changing `area_id` moves the primary location and adds the new area to `service_areas` without removing previous service areas.
- `PUT /shop/business/categories` accepts `{ "repair_category_ids": [...] }` and replaces the list. `PUT /shop/business/service-areas` accepts `{ "service_area_ids": [...] }` and replaces the list; it must include the primary location's area or returns `422` with field `service_area_ids`.
- Profile, categories, and service areas are editable while the business is `pending`, `active`, or `suspended`. A `closed` business returns `409`. All four shop-profile endpoints return `404` when the caller has no actively owned business; only the active owner membership grants access.
- Since Stage 6, `GET /businesses/{id}` is available to an authenticated customer who has at least one quote (in any status) from that business on one of their own requests; all other callers receive `404`. It returns `PublicBusinessResponse`: `id`, `name`, `description`, `phone`, `primary_area`, `service_areas`, `repair_categories`, and `created_at`. It omits business status, approval metadata, owner details, and exact street address/landmark. The customer must be able to contact a shop whose estimate they are comparing or have accepted; shops serving that customer still see no customer identity before the customer's own consent.
- Business status is one of `pending`, `active`, `suspended`, or `closed`. Status is never accepted over HTTP. Operators use the server CLI only:
  `uv run python -m app.cli.manage_business list|approve|suspend|close|promote-admin|demote-admin` (documented in Setup).
- `pending` and `suspended` businesses cannot access the shop inbox, request detail, or quote-writing endpoints. Only an `active` business can read eligible requests.
- Active means manually reviewed, not legally verified. UI and API must not describe a shop as verified.

**Business status transitions (operator CLI only):**

| From | To | Command | Rules |
|---|---|---|---|
| `pending` | `active` | `approve` | Operator must be an active platform admin; sets `approved_at` and `approved_by_user_id` |
| `active` | `active` | `approve` | Idempotent no-op |
| `suspended` | `active` | `approve` | Re-approval allowed; updates approval metadata |
| `active` | `suspended` | `suspend` | Requires non-blank `--reason` |
| any non-closed | `closed` | `close` | Requires non-blank `--reason` |
| `closed` | `active` | `approve` | `409`; closure is terminal |

### Repair requests — consumer

| Method | Path | Access | Purpose |
|---|---|---|---|
| POST | `/repair-requests` | Consumer | Create or idempotently return a draft with `client_request_id` |
| GET | `/repair-requests?status=&limit=&offset=` | Consumer | Own requests; lazily expires overdue submitted requests |
| GET | `/repair-requests/{id}` | Owner | Request detail |
| PATCH | `/repair-requests/{id}` | Owner, draft only | Partially edit device/category/description/area |
| POST | `/repair-requests/{id}/submit` | Owner, draft | Validate and submit; safe to retry |
| POST | `/repair-requests/{id}/cancel` | Owner, draft or submitted | Cancel; safe to retry |
| POST | `/repair-requests/{id}/images` | Owner, draft | Multipart image upload |
| DELETE | `/repair-requests/{id}/images/{image_id}` | Owner, draft | Remove image |
| GET | `/repair-requests/{id}/images/{image_id}` | Owner; eligible active shop (Stage 5) | Stream private image |
| GET | `/repair-requests/{id}/quotes` | Owner | Current estimates for comparison (`submitted`/`accepted`) |

**Create draft body:**

```json
{
  "client_request_id": "7c1f0f95-7f75-4ad7-a8dc-8f4f5ecf3d61",
  "device_model_id": "…"
}
```

- `client_request_id` and exactly one of `device_model_id` or `custom_device_label` are required.
- `repair_category_id`, `description`, and `area_id` are optional on create so the wizard can save the device first and collect photos before submission. They must be present at submit time.
- The first create returns `201`; replaying the same `client_request_id` for the same user returns the existing row with `200`, including a concurrent retry.
- A device model must be active and belong to an active brand. A custom label is trimmed, non-blank, and at most 120 characters.
- Unknown fields, client-supplied ownership/status, or both device choices return `422`.

**PATCH draft body:** send any subset of `device_model_id`, `custom_device_label`, `repair_category_id`, `description`, and `area_id`. Omitted fields are unchanged; explicitly sending `null` clears an optional category, description, or area. Only one device choice may be supplied, and neither device field may be null. Editing a non-draft returns `409`.

**Request response:**

```json
{
  "id": "…",
  "client_request_id": "…",
  "status": "draft",
  "device_model": {
    "id": "…", "brand_id": "…", "brand_name": "Samsung",
    "name": "Galaxy A15", "release_year": 2023
  },
  "custom_device_label": null,
  "repair_category": { "id": "…", "name": "Screen replacement", "slug": "screen-replacement" },
  "description": "Cracked screen on the top-right corner.",
  "area": { "id": "…", "district_id": "…", "district_name": "Kathmandu", "name": "Thamel" },
  "images": [
    {
      "id": "…", "content_type": "image/jpeg", "byte_size": 184320,
      "width": 1600, "height": 1200,
      "created_at": "2026-02-01T09:00:00Z",
      "url": "/api/v1/repair-requests/…/images/…"
    }
  ],
  "image_count": 1,
  "created_at": "2026-02-01T09:00:00Z",
  "updated_at": "2026-02-01T09:00:00Z",
  "submitted_at": null,
  "cancelled_at": null,
  "expired_at": null,
  "expires_at": null
}
```

`images` is ordered by position, and `image_count` matches its length. `expires_at` is `submitted_at + 14 days`, so it is null for a draft and remains the original deadline after acceptance.

**State rules:**

- `draft → submitted` or `draft → cancelled`.
- `submitted → accepted` (through quote acceptance, Stage 6), `submitted → cancelled`, or `submitted → expired`.
- `accepted`, `cancelled`, and `expired` are terminal in normal API use. Duplicate submit/cancel requests return the current row instead of conflicting.
- Submit requires a device, repair category, non-blank description, and area. Missing fields return `422` with a field error.
- Submitted requests older than 14 days are lazily transitioned to `expired` on owner reads, shop reads/transitions, quote operations, and by `uv run python -m app.cli.expire_quotes`. Expiry closes every open quote on the request with status history, notifies each affected shop with `request_expired` (titled “Request expired”), and notifies the customer with `request_expired`. Accepting an estimate requires the request to still be `submitted` (or `accepted` with a pending revision).
- Cancelling a `submitted` request closes every open submitted quote as `closed` with history and notifies each affected shop with `request_cancelled` (“Request cancelled”). Cancelling an `accepted` request returns `409`.
- Every request transition (draft creation, submit, cancel, accept, expiry) is appended to `repair_request_status_history`; there is no HTTP request-history endpoint in the MVP.
- Draft cleanup (7 days) and terminal image retention (90 days) are documented but deferred to a scheduled job.
- Any request or image owned by another user returns `404`.

**Image upload:** one multipart `file` per request; JPEG/PNG/WebP verified by decoded content; maximum 3 images per request; 8 MB per image; 8,650,752-byte multipart body cap. The server applies EXIF orientation, flattens transparency onto white, bounds the longest edge to 1600 px, re-encodes as JPEG quality 82, strips EXIF/GPS/XMP/ICC, and stores the bytes under a random server key outside the web root. Upload returns `201` with the image row. Uploading a fourth image returns `422`; an unsupported/malformed image returns `415`; an oversized body returns `413`; a non-draft request returns `409`.

**Image download:** returns `image/jpeg` with `X-Content-Type-Options: nosniff` (global middleware), `Cache-Control: private, no-store`, and `Content-Disposition: inline`. The request owner can always read the request's images. Since Stage 5, an active business can also read images on an eligible open, unexpired submitted request (matching service area and repair category, excluding requests created by any member of that business). Since Stage 6, the active business owning the accepted quote on an `accepted` request can also read its images. Pending, suspended, closed, ineligible, non-selected, and unrelated callers receive `404`; once another estimate is accepted, the request cancelled, or the request expired, non-selected shops lose image access. Missing files and inaccessible images return `404`.

**Throttles:** request creation 5/day/user, image upload 20/hour/user, image reads 120/hour/user. These limits are per process in the MVP and return `429` with `Retry-After`.

### Quotes — consumer

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/repair-requests/{id}/quotes` | Request owner | Current estimates for comparison (`submitted`/`accepted`) |
| GET | `/quotes/{id}` | Request owner or active owning shop | Role-filtered estimate detail; customer reads record `viewed_at` |
| POST | `/quotes/{id}/accept` | Request owner | Accept an initial estimate or approve a pending revision |
| POST | `/quotes/{id}/decline` | Request owner | Decline a submitted estimate or pending revision |
| GET | `/quotes/{id}/history` | Request owner or active owning shop | Append-only status history |

**Comparison list:** `GET /repair-requests/{request_id}/quotes` is owner-only (`404` for other users). It returns only `submitted` and `accepted` estimates, newest first (`created_at` descending, then `id`), with the standard page envelope (`limit` default 20, maximum 50; non-negative `offset`). A pending revision appears beside the still-accepted estimate it would replace; declined, withdrawn, expired, superseded, and closed estimates are excluded. Overdue requests and submitted estimates are lazily expired first.

**Quote detail:** `GET /quotes/{quote_id}` returns `CustomerQuoteResponse` when called by the request owner, and `ShopQuoteResponse` when called by an active business that owns the quote. Unrelated callers receive `404`; a non-active owning business also receives `404` on detail because shop access requires an active business. Only a customer read records `viewed_at` (first read only); shop reads and list calls do not. The endpoint never reveals whether an inaccessible estimate exists.

**Customer quote response fields:** `id`, `repair_request_id`, `request_status`, `status`, `revision_no`, `supersedes_quote` (`{id, revision_no, status, total_cost_npr}` or `null`), `revision_reason`, `business` (`{id, name, phone, primary_area}`), `labour_cost_npr`, `parts_cost_npr`, `total_cost_npr`, `part_quality`, `estimated_days_min`, `estimated_days_max`, `expires_at`, `warranty_days`, `warranty_text`, `notes`, `conditions`, `viewed_at`, `accepted_at`, `declined_at`, `withdrawn_at`, `share_phone`, `contact_share_consent_at`, `created_at`, `updated_at`. `revision_reason` is the reason recorded when the revision was created. No competitor quotes or shop-internal data are exposed.

**Accept body:**

```json
{ "share_phone": true }
```

- `share_phone` defaults to `false`. Accepting an initial estimate requires the request to be `submitted` and the quote `submitted` and unexpired. If `share_phone` is true and the authenticated customer has no phone number on their account, the server returns `422` with `errors: [{field: "phone", code: "required_for_consent", ...}]`; the customer may add a phone in profile or accept without sharing.
- On initial acceptance the server records `accepted_at`, `share_phone`, and `contact_share_consent_at` (when sharing), transitions the request to `accepted`, appends both status histories, closes every other submitted estimate on the request as `closed`, notifies each non-selected shop with `quote_declined` (“Estimate not selected”), and notifies all active members of the accepted shop with `quote_accepted` (“Estimate accepted”, including `total_cost_npr`).
- Accepting a pending revision requires the request to be `accepted`, the revision to be `submitted` and linked through `supersedes_quote_id` to the currently accepted estimate of the same business, and both quote and request to be unexpired. In one transaction the old accepted estimate becomes `superseded`, the revision becomes `accepted`, and request status stays `accepted`. Phone-sharing choice and `contact_share_consent_at` carry over from the old accepted estimate (the request body is not used to change consent); the shop members receive `quote_accepted` titled “Revision approved”.
- Repeated acceptance of the already-accepted estimate on an accepted request is idempotent and returns it. Any other unusable state (request/quote expired, request cancelled/expired, estimate declined/withdrawn/closed/superseded, another estimate already accepted, or a revision that no longer matches the accepted estimate) returns `409` with `type: "urn:repairquote:error:quote-not-acceptable"` and title “Estimate cannot be accepted”. Row locks and the unique accepted-quote index resolve concurrent acceptance attempts so at most one succeeds.
- Calling accept as the owning shop returns `403`; unrelated callers receive `404`.

**Decline body:**

```json
{ "reason": "Found a better option nearby." }
```

- `reason` is optional; when present it is trimmed, non-blank, and at most 500 characters.
- Declining a submitted estimate on an open request marks it `declined` with `declined_at`, records the customer reason (or `null` when omitted), notifies active members of that shop with `quote_declined` (“Estimate declined”), and leaves the request open and other estimates untouched.
- Declining a pending revision on an accepted request marks only the revision `declined`, notifies the shop with `quote_declined` (“Revision declined”), and leaves the previously accepted estimate active. When `reason` is omitted, history records “Revision declined by the customer.”
- Repeating decline on an already-declined estimate is idempotent. Declining an estimate that is expired or not submitted (or a non-revision estimate on an accepted request) returns `409` `urn:repairquote:error:quote-not-acceptable`. Owning shop gets `403`; unrelated callers `404`.
- The decline response is the updated `CustomerQuoteResponse`.

**History:** `GET /quotes/{quote_id}/history` (and `GET /shop/quotes/{quote_id}/history`) is available to the request owner or the active owning business; a matching but non-active owned business receives `403`, unrelated callers `404`. Items are ordered oldest first (`created_at`, `id`), with `limit` default 20/max 50 and non-negative `offset`. Each item contains `id`, `from_status`, `to_status`, `actor` (`customer`, `shop`, or `system`), `reason`, and `created_at`. Actor identity is role-safe: it never exposes a user ID or name, and null internal actors map to `system`.

### Shop inbox and quotes

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/shop/repair-requests?limit=&offset=` | Active shop | Eligible, open submitted requests (Stage 5) |
| GET | `/shop/repair-requests/{id}` | Eligible active shop, or accepted shop | Privacy-safe request detail |
| POST | `/shop/repair-requests/{id}/quotes` | Eligible active shop | Submit an estimate |
| GET | `/shop/quotes?limit=&offset=` | Active shop | Own estimate history |
| GET | `/shop/quotes/{id}` | Active owning shop | Own estimate; customer contact only when accepted with consent |
| POST | `/shop/quotes/{id}/withdraw` | Active owning shop | Withdraw a submitted estimate |
| POST | `/shop/quotes/{id}/revisions` | Active owning shop | Submit a revision |
| GET | `/shop/quotes/{id}/history` | Active owning shop | Own estimate status history |

**Shop inbox and request rules:**

- The caller must have an actively owned business with status `active`. A user with no owned business, or a `pending`, `suspended`, or `closed` business, receives `403`.
- Eligible requests are `submitted`, not older than 14 days, in one of the business's `service_areas`, with a `repair_category` in the business's opted-in categories, and not created by any user who is a member of the business (any member row, active or not).
- `GET /shop/repair-requests` returns the standard page envelope (`limit` default 20, maximum 50, non-negative `offset`), newest `submitted_at` first. Overdue submitted requests are lazily transitioned to `expired` before the query.
- `GET /shop/repair-requests/{id}` returns the request when it is eligible as above, or, since Stage 6, when the request is `accepted` and the caller's active business owns the accepted estimate. It returns `404` when the request is absent, closed/cancelled/expired, outside the shop's area or category, created by a business member, or otherwise ineligible. Non-active shops receive `403` on inbox endpoints. The request detail stays privacy-safe for the accepted shop: it includes device, category, description, area, timestamps, and private image URLs, but never customer identity, contact details, `client_request_id`, or exact customer address. Customer contact is shown only through the accepted quote response when consent permits.

**Shop request response:**

```json
{
  "id": "…",
  "status": "submitted",
  "device_model": {
    "id": "…", "brand_id": "…", "brand_name": "Samsung",
    "name": "Galaxy A15", "release_year": 2023
  },
  "custom_device_label": null,
  "repair_category": { "id": "…", "name": "Screen replacement", "slug": "screen-replacement" },
  "description": "Cracked screen on the top-right corner.",
  "area": { "id": "…", "district_id": "…", "district_name": "Kathmandu", "name": "Thamel" },
  "images": [
    {
      "id": "…", "content_type": "image/jpeg", "byte_size": 184320,
      "width": 1600, "height": 1200,
      "created_at": "2026-02-01T09:00:00Z",
      "url": "/api/v1/repair-requests/…/images/…"
    }
  ],
  "image_count": 1,
  "submitted_at": "2026-02-01T10:00:00Z",
  "expires_at": "2026-02-15T10:00:00Z"
}
```

Images in shop responses are fetched through the authenticated `/repair-requests/{id}/images/{image_id}` endpoint; the owner, an eligible active shop while the request is open, and the active shop owning the accepted estimate can read them. Non-selected, ineligible, non-active, and unrelated callers receive `404`.

**Quote body (submission and revision):**

```json
{
  "labour_cost_npr": 1500,
  "parts_cost_npr": 8000,
  "part_quality": "aftermarket",
  "estimated_days_min": 1,
  "estimated_days_max": 2,
  "expires_in_days": 7,
  "warranty_days": 30,
  "warranty_text": "Covers manufacturing defects only.",
  "notes": "Screen and digitizer replacement.",
  "conditions": "Final price may change after inspection."
}
```

- `labour_cost_npr` and `parts_cost_npr` are required integers from `0` to `1,000,000,000`; their sum must fit a signed 32-bit integer (`2,147,483,647`). The server computes and stores `total_cost_npr = labour_cost_npr + parts_cost_npr`; client-supplied totals, status, business, request, revision number, expiry time, and timestamps are rejected (`extra="forbid"`).
- `part_quality` is required and one of `original_service_pack`, `refurbished`, `aftermarket`, `compatible`, or `unspecified`.
- `estimated_days_min` and `estimated_days_max` are integers 1–365 with `estimated_days_max >= estimated_days_min`.
- `expires_in_days` is 1–30; the server computes `expires_at = now + expires_in_days` when the estimate or revision is created.
- `warranty_days` is optional 0–3650. `warranty_text` (max 500), `notes` (max 1,000), and `conditions` (max 1,000) are optional; when present they are trimmed, non-blank, and length-bounded.
- **Revision body** adds mandatory `reason` (trimmed, non-blank, 1–500 characters). The reason is stored on the new revision's creation history and on the superseded submitted quote's history when applicable.

**Shop quote operations:**

- `POST /shop/repair-requests/{request_id}/quotes` requires an active eligible business for an open, unexpired request. It creates a `submitted` estimate with revision 1 (or the next revision number for a fresh estimate after a prior chain ended without a successor), records `null → submitted` history, notifies the customer with `quote_submitted` including `total_cost_npr`, and returns `201` with `Location: /api/v1/shop/quotes/{quote_id}` and `ShopQuoteResponse`. Another current `submitted` estimate from the same business/request returns `409` (enforced by the `ux_quotes_open_per_shop` partial unique index and pre-check).
- `GET /shop/quotes` lists the active shop's own estimates across all statuses, newest first (`created_at` desc, `id`), standard page envelope. Overdue submitted estimates for the business are lazily expired first. It never includes another shop's estimates.
- `GET /shop/quotes/{quote_id}` is active-owning-business scoped: callers without an active owned business receive `403` from the active-business guard, and other businesses/absent IDs receive `404`. Overdue request/quote expiry is applied before returning.
- `POST /shop/quotes/{quote_id}/withdraw` changes a `submitted` estimate to `withdrawn`, sets `withdrawn_at`, appends history with reason “Withdrawn by the shop.”, and notifies the customer with `quote_withdrawn`. Repeating withdraw on an already-withdrawn estimate is idempotent. Any other status returns `409`; an expired request/quote returns `409`. Accepted estimates cannot be withdrawn.
- `POST /shop/quotes/{quote_id}/revisions` accepts the quote body plus `reason`. It applies to a `submitted` estimate on a `submitted` request or an `accepted` estimate on an `accepted` request; other statuses return `409`.
  - Revising a **submitted** estimate marks it `superseded` immediately (history records the reason), freeing the one-open-quote slot, and inserts the new `submitted` revision linked by `supersedes_quote_id` in the same transaction. The revision number is the next integer for that request/business.
  - Revising an **accepted** estimate leaves the accepted estimate active and inserts a `submitted` revision that awaits explicit customer approval. The customer comparison list shows both; the shop list shows both.
  - The revision lineage is capped at five quote rows (initial estimate plus up to four revisions). Attempting another revision returns `409`. Customer approval/decline semantics are described in the consumer quote section above.
  - The request returns `201` with `Location` pointing at the new estimate and notifies the customer with `quote_revised` including `total_cost_npr`.
- `GET /shop/quotes/{quote_id}/history` returns the same history contract as the consumer endpoint for the active owning shop.

**`ShopQuoteResponse` fields:** `id`, `repair_request_id`, `request` (privacy-safe summary: `id`, `status`, `device_model`, `custom_device_label`, `repair_category`, `area`, `submitted_at`, `expires_at`; no description, photos, customer identity, or address), `status`, `revision_no`, `supersedes_quote`, `revision_reason`, `labour_cost_npr`, `parts_cost_npr`, `total_cost_npr`, `part_quality`, `estimated_days_min`, `estimated_days_max`, `expires_at`, `warranty_days`, `warranty_text`, `notes`, `conditions`, `viewed_at`, `accepted_at`, `declined_at`, `withdrawn_at`, `share_phone`, `contact_share_consent_at`, `created_at`, `updated_at`, and `customer_contact`.

**Customer contact privacy:** `customer_contact` is `{"full_name": "...", "phone": "..."}` only when the estimate is currently `accepted`, `share_phone` is true, `contact_share_consent_at` is non-null, and the customer's account still has a phone number. In every other state—submitted, pending revision, declined, withdrawn, expired, superseded (including the old accepted estimate after a revision is approved), or closed—it is `null`. The customer's name and phone are never present anywhere else in shop request/inbox/quote schemas. A shop never sees whether a non-selected customer had a phone.

**Mutation throttle:** quote submission and revision share a 10/day per-shop budget (keyed to the user-scoped `quote-mutation` limiter; because the MVP permits one actively owned business per user this is one shop's budget). Validation failures and duplicate/conflicting submissions also consume the budget. Exceeding it returns `429` with `Retry-After`.

### Notifications

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/notifications?limit=&offset=` | Authenticated | Own in-app notifications with unread count |
| POST | `/notifications/{id}/read` | Owner | Mark one notification read |
| POST | `/notifications/read-all` | Authenticated | Mark all own unread notifications read |

- `GET /notifications` is owner-scoped; other users' notifications are never visible. Items are newest first (`created_at` desc, `id`), with `limit` default 20/max 50 and non-negative `offset`. The envelope is `{items, total, limit, offset, unread_count}` where `unread_count` counts all unread rows for the caller, not just the current page.
- A notification row has `id`, `type`, `title`, `body`, `data` (JSON object), `read_at` (nullable), and `created_at`. `data` contains only entity IDs and integer amounts (for example `request_id`, `quote_id`, `total_cost_npr`); it never contains names, emails, phone numbers, or message text.
- `POST /notifications/{id}/read` marks an owned unread notification read and returns the notification; repeating it is idempotent. A missing or other user's ID returns `404`.
- `POST /notifications/read-all` updates only the caller's unread rows and returns `{"marked_read": n}`.
- Notification types and recipients (all created in the same transaction as the business transition):
  - `quote_submitted` → request owner; “New estimate received”; data includes `request_id`, `quote_id`, `total_cost_npr`.
  - `quote_accepted` → every active member of the accepted business; “Estimate accepted” (initial) or “Revision approved” (revision); data includes `request_id`, `quote_id`, `total_cost_npr`.
  - `quote_declined` → every active member of the declined business; “Estimate declined” or “Revision declined”; data includes `request_id`, `quote_id`. On initial acceptance, every non-selected shop with a `submitted` estimate also receives `quote_declined` titled “Estimate not selected”.
  - `quote_revised` → request owner; “Revised estimate received”; data includes `request_id`, `quote_id`, `total_cost_npr`.
  - `quote_withdrawn` → request owner; “Estimate withdrawn”; data includes `request_id`, `quote_id`.
  - `request_cancelled` → every active member of each shop with an open estimate when the customer cancels a `submitted` request; “Request cancelled”; data includes `request_id`, `quote_id`.
  - `request_expired` → request owner (“Request expired”, data `request_id`) and every active member of each shop whose open estimate closes because the request expired (“Request expired”, data `request_id`, `quote_id`).
- A submitted estimate expiring on its own deadline is persisted as `expired` with history but does not generate a notification. In-app only: no email, SMS, or push in the MVP. `app.cli.expire_quotes` and lazy expiry use the same lifecycle functions so notifications and history are identical.

### Health

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/healthz` | Public | Process liveness |
| GET | `/readyz` | Public | Database readiness |

No HTTP admin endpoints in the MVP. Administration, request/quote expiry persistence, catalogue seeding, and business approval use protected server CLIs. `uv run python -m app.cli.expire_quotes` is idempotent and persists overdue request expiry (14 days, which closes open estimates with notifications) and submitted-estimate expiry (`expires_at`); it can be run manually or from cron.

## 4. Request state transitions

| From | To | Actor | Notes |
|---|---|---|---|
| — | `draft` | Owner | Created with client UUID; history recorded |
| `draft` | `submitted` | Owner | Server validates completeness; history recorded |
| `draft` | `cancelled` | Owner | Draft cancellation; history recorded |
| `submitted` | `accepted` | Owner | Triggered by initial quote acceptance transaction; history recorded |
| `submitted` | `cancelled` | Owner | Open submitted quotes close as `closed`; affected shops notified; history recorded |
| `submitted` | `expired` | System | 14 days after submission; lazy on reads/transitions and persisted by `app.cli.expire_quotes`; open quotes close with notifications; history recorded |
| `accepted` | — | — | Terminal in MVP; support handles exceptions |
| `cancelled` / `expired` | — | — | Terminal |

Every request transition appends a row to `repair_request_status_history`. There is no HTTP endpoint for request status history in the MVP.

## 5. Quote state transitions

| From | To | Actor | Notes |
|---|---|---|---|
| — | `submitted` | Eligible active shop | One current `submitted` quote per business/request; server computes total and expiry |
| `submitted` | `accepted` | Request owner | Initial acceptance: unexpired; closes other submitted quotes as `closed`; notifies accepted and non-selected shops |
| `submitted` | `declined` | Request owner | Initial decline; other quotes remain, request stays open; idempotent |
| `submitted` | `withdrawn` | Owning active shop | Before acceptance; idempotent; customer notified |
| `submitted` | `superseded` | Owning active shop via revision | Revising a submitted quote replaces it immediately in the same transaction |
| `submitted` | `expired` | System | Past `expires_at`; enforced lazily on quote/request operations and persisted by `app.cli.expire_quotes`; no notification |
| `submitted` | `closed` | System | Another quote was accepted, the request was cancelled, or the request expired |
| `submitted` | `declined` (pending revision) | Request owner | Declining a revision of an accepted quote; old accepted quote stays active; shop notified |
| `accepted` | `superseded` | System after customer approves revision | Old accepted quote replaced atomically by the approved revision |
| `accepted` | — | — | Otherwise retained; cannot be withdrawn, declined, or replaced without explicit customer revision approval |

Rules:

- `viewed_at` is a timestamp set only when the request owner reads the customer quote detail; it is not a status and is not set by lists or shop reads.
- No quote draft state.
- Submitted amounts/terms are immutable. Changes require a new revision row; client-supplied totals/status/timestamps/ownership are rejected.
- One `submitted` quote per business/request and one `accepted` quote per request are enforced by partial unique indexes (`ux_quotes_open_per_shop`, `ux_quotes_accepted_per_request`). The unique successor index prevents more than one current submitted revision per quote.
- A revision of an accepted quote does not take effect until explicit customer approval; approval copies the old accepted quote's `share_phone` and `contact_share_consent_at`. Declining leaves the old accepted quote active.
- Revision `reason` is mandatory (trimmed 1–500 characters). The revision lineage is capped at five rows (initial + four revisions); exceeding it returns `409`.
- Acceptance and revision approval lock request and quote rows, run in one transaction, use the unique indexes as race backstops, and append both quote and request history.
- Repeated accept of the same accepted quote by the same owner is idempotent; conflicting or unusable acceptance returns `409` `urn:repairquote:error:quote-not-acceptable`.
- Expiry is checked on quote/request reads and transitions and persisted idempotently by the CLI expiry job using the same lifecycle layer; closing due to request expiry writes history and notifications in the same transaction.
- `share_phone = true` requires a recorded `contact_share_consent_at` (database check constraint) and a customer account phone (otherwise `422` field `phone` code `required_for_consent`). Contact is revealed to the shop only while that quote is `accepted`, consent is recorded, and the account still has a phone.

## 6. Authorization summary

| Endpoint group | Consumer | Shop owner | Admin |
|---|---|---|---|
| Own requests/quotes | Yes; compare current estimates, accept/decline, view own quote history | Own consumer records; own business estimates and history | No |
| Other requests | No | Eligible open requests while active; accepted request for the accepted shop | Support-only, logged |
| Images | Own request (always) | Eligible open requests while active; accepted request for the accepted shop; `404` otherwise | Support-only |
| Competitor quotes | No | No | No routine access |
| Shop inbox | No | Active, eligible business only; accepted shop can open its accepted request detail | No |
| Shop profile/categories/areas | No | Own business only, not after closure | No |
| Shop public profile (`GET /businesses/{id}`) | Only with a quote relationship from that shop | Own business via `/shop/business` | No |
| Submit/withdraw/revise quote | No | Own active business only, eligibility and state checks | No |
| Accept/decline/revision approval | Own request only (`403` for owning shop, `404` unrelated) | No | No |
| Business status | No | Not editable over HTTP; read own status | CLI only |
| Admin promotion and expiry job | No | No | CLI only |

Stages 5–6 are implemented locally. Inaccessibility or no relationship returns `404`; missing function-level capability (non-active/no shop on shop tools, owning shop attempting customer accept/decline) returns `403`. Customer identity/contact stays hidden from shops until the customer accepts that shop's estimate and consents to share a phone; non-selected shops lose open-request/detail/image access once the request closes.

## 7. Rate limits (initial)

| Group | Limit |
|---|---|
| Login | 5/min/IP + 10/hour/account |
| Registration | 3/hour/IP |
| Refresh | 30/min/IP |
| Request creation | 5/day/user |
| Quote submission/revision | 10/day/shop (shared user-scoped `quote-mutation` budget; failed/duplicate attempts also consume it) |
| Image upload | 20/hour/user |
| Image read | 120/hour/user |
| General authenticated | 120/min/IP |

## 8. Versioning and documentation

- `/api/v1` is the initial version.
- Additive response fields are allowed; breaking changes require a new version.
- Deprecations must be documented and announced.
- FastAPI-generated OpenAPI is the definitive endpoint/schema reference; this document records conventions and business rules.
- Production docs are disabled or protected.
- Hidden endpoints are not allowed; every route must appear in inventory and tests.
