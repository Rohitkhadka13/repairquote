# RepairQuote — API Contracts and Conventions

- **Status:** Stage 4 repair requests and private images implemented
- **Last updated:** 2026-12-14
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
| 403 | Authenticated but lacking the required function-level capability (for example, consumer calling a shop-only endpoint) |
| 404 | Object absent or not accessible to this actor |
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
| GET | `/businesses/{id}` | Authenticated with quote relationship | Business profile for a customer who has a quote from it |
| GET | `/shop/business` | Shop owner | Own business, status, location, categories, service areas |
| PATCH | `/shop/business` | Shop owner | Update profile/location; status is immutable |
| PUT | `/shop/business/categories` | Shop owner | Replace opted-in repair categories |
| PUT | `/shop/business/service-areas` | Shop owner | Replace served areas |

A newly created business is `pending`; inbox and quote endpoints remain inaccessible until active.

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
| GET | `/repair-requests/{id}/images/{image_id}` | Owner (Stage 4) | Stream private image |
| GET | `/repair-requests/{id}/quotes` | Owner | Current quotes for comparison (Stage 6) |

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
- `submitted → accepted` (Stage 6), `submitted → cancelled`, or `submitted → expired`.
- `accepted`, `cancelled`, and `expired` are terminal. Duplicate submit/cancel requests return the current row instead of conflicting.
- Submit requires a device, repair category, non-blank description, and area. Missing fields return `422` with a field error.
- Submitted requests older than 14 days are lazily transitioned to `expired` on owner reads and transitions. Draft cleanup (7 days) and terminal image retention (90 days) are documented but deferred to a scheduled job.
- Any request or image owned by another user returns `404`.

**Image upload:** one multipart `file` per request; JPEG/PNG/WebP verified by decoded content; maximum 3 images per request; 8 MB per image; 8,650,752-byte multipart body cap. The server applies EXIF orientation, flattens transparency onto white, bounds the longest edge to 1600 px, re-encodes as JPEG quality 82, strips EXIF/GPS/XMP/ICC, and stores the bytes under a random server key outside the web root. Upload returns `201` with the image row. Uploading a fourth image returns `422`; an unsupported/malformed image returns `415`; an oversized body returns `413`; a non-draft request returns `409`.

**Image download:** returns `image/jpeg` with `X-Content-Type-Options: nosniff` (global middleware), `Cache-Control: private, no-store`, and `Content-Disposition: inline`. Stage 4 authorizes the request owner only; eligible and accepted shops are added with Stage 5/6 authorization. Missing files and inaccessible images return `404`.

**Throttles:** request creation 5/day/user, image upload 20/hour/user, image reads 120/hour/user. These limits are per process in the MVP and return `429` with `Retry-After`.

### Quotes — consumer

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/quotes/{id}` | Request owner or owning shop | Role-filtered quote detail |
| POST | `/quotes/{id}/accept` | Request owner | Accept submitted, unexpired quote |
| POST | `/quotes/{id}/decline` | Request owner | Decline one quote |
| GET | `/quotes/{id}/history` | Request owner or owning shop | Status history |

**Accept body:**

```json
{ "share_phone": true }
```

If `share_phone` is true, the user must have a phone number. Consent and timestamp are recorded. The response includes selected shop contact information and the request’s accepted state.

**Decline body:** optional `reason` within a safe limit.

### Shop inbox and quotes

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/shop/repair-requests?limit=&offset=` | Active shop | Eligible, open requests |
| GET | `/shop/repair-requests/{id}` | Eligible active shop | Request detail without customer identity |
| POST | `/shop/repair-requests/{id}/quotes` | Eligible active shop | Submit quote |
| GET | `/shop/quotes?limit=&offset=` | Active shop | Own quote history |
| GET | `/shop/quotes/{id}` | Owning shop | Own quote; customer contact only if accepted + consent |
| POST | `/shop/quotes/{id}/withdraw` | Owning shop | Withdraw submitted quote |
| POST | `/shop/quotes/{id}/revisions` | Owning shop | Submit revision |
| GET | `/shop/quotes/{id}/history` | Owning shop | Own quote history |

**Quote body:**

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

- `expires_in_days` is 1–30; server computes `expires_at`.
- `total_cost_npr` is server-generated.
- Part quality is required: `original_service_pack`, `refurbished`, `aftermarket`, `compatible`, or `unspecified`.

**Revision body:** same quote fields plus mandatory `reason`.

### Notifications

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/notifications?limit=&offset=` | Authenticated | Own in-app notifications |
| POST | `/notifications/{id}/read` | Owner | Mark one read |
| POST | `/notifications/read-all` | Authenticated | Mark all read |

### Health

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/healthz` | Public | Process liveness |
| GET | `/readyz` | Public | Database readiness |

No HTTP admin endpoints in the MVP. Administration uses a protected server CLI.

## 4. Request state transitions

| From | To | Actor | Notes |
|---|---|---|---|
| — | `draft` | Owner | Created with client UUID |
| `draft` | `submitted` | Owner | Server validates completeness |
| `draft` | `cancelled` | Owner | Draft cancellation |
| `submitted` | `accepted` | Owner | Triggered by quote acceptance transaction |
| `submitted` | `cancelled` | Owner | Open quotes close |
| `submitted` | `expired` | System | 14 days after submission |
| `accepted` | — | — | Terminal in MVP; support handles exceptions |
| `cancelled` / `expired` | — | — | Terminal |

## 5. Quote state transitions

| From | To | Actor | Notes |
|---|---|---|---|
| — | `submitted` | Eligible shop | One open quote per business/request |
| `submitted` | `accepted` | Request owner | Unexpired; closes other submitted quotes as `closed` |
| `submitted` | `declined` | Request owner | Other quotes remain |
| `submitted` | `withdrawn` | Owning shop | Before acceptance |
| `submitted` | `superseded` | Owning shop via revision | Revision replaces it |
| `submitted` | `expired` | System | Expiry enforced on accept; nightly persistence |
| `submitted` | `closed` | System | Another quote accepted or request cancelled |
| `accepted` | `superseded` | System after revision approval | Old accepted quote replaced atomically |
| `accepted` | `closed` | Support only | Not exposed in MVP API |

Rules:

- `viewed_at` is a timestamp, not a status.
- No quote draft state.
- No mutation of submitted amounts/terms.
- One accepted quote per request, enforced by a partial unique index.
- A revision of an accepted quote does not take effect until customer approval.
- Revision reason is mandatory.
- Revision chain length is capped.
- Acceptance and revision approval use row locks and transactions.
- Repeated accept of the same quote by the same owner is idempotent; a conflicting accept returns 409.

## 6. Authorization summary

| Endpoint group | Consumer | Shop owner | Admin |
|---|---|---|---|
| Own requests/quotes | Yes | Own consumer records | No |
| Other requests | No | Eligible open requests only | Support-only, logged |
| Images | Own request | Eligible open requests; accepted request | Support-only |
| Competitor quotes | No | No | No routine access |
| Shop inbox | No | Active, eligible business | No |
| Accept/decline | Own request only | No | No |
| Business status | No | Read-only | CLI |
| Admin promotion | No | No | CLI |

## 7. Rate limits (initial)

| Group | Limit |
|---|---|
| Login | 5/min/IP + 10/hour/account |
| Registration | 3/hour/IP |
| Refresh | 30/min/IP |
| Request creation | 5/day/user |
| Quote submission/revision | 10/day/shop |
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
