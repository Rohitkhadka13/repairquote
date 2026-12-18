# RepairQuote — Database Schema and Data Rules

- **Status:** Stages 1–5 implemented locally; business onboarding, membership, locations, service areas, and categories included
- **Last updated:** 2026-12-18
- **Database:** PostgreSQL 16+
- **Migration tool:** Alembic

## 1. Principles

- Normalize operational data; use lookup tables for catalogue and locations.
- Enforce critical invariants in both the service layer and database.
- Retain requests, quotes, and audit history; anonymize users rather than hard-deleting them.
- Use UUID primary keys for user-facing entities and `timestamptz` in UTC.
- Store money as integer Nepalese rupees in the MVP.
- Never store raw refresh tokens, passwords, image bytes, or secrets in the primary database.
- No Row-Level Security in the MVP; use scoped queries, centralized policies, and least-privilege roles.

## 2. ER diagram

```mermaid
erDiagram
    USERS ||--o{ REFRESH_TOKENS : owns
    USERS ||--o{ BUSINESS_MEMBERS : joins
    USERS ||--o{ REPAIR_REQUESTS : creates
    USERS ||--o{ QUOTES : creates
    USERS ||--o{ NOTIFICATIONS : receives

    BUSINESSES ||--o{ BUSINESS_MEMBERS : has
    BUSINESSES ||--o{ BUSINESS_LOCATIONS : has
    BUSINESSES ||--o{ BUSINESS_SERVICE_AREAS : serves
    BUSINESSES ||--o{ BUSINESS_REPAIR_CATEGORIES : offers
    BUSINESSES ||--o{ QUOTES : submits

    DISTRICTS ||--o{ AREAS : contains
    AREAS ||--o{ BUSINESS_LOCATIONS : located_in
    AREAS ||--o{ BUSINESS_SERVICE_AREAS : served_area
    AREAS ||--o{ REPAIR_REQUESTS : located_in

    DEVICE_BRANDS ||--o{ DEVICE_MODELS : has
    DEVICE_MODELS ||--o{ REPAIR_REQUESTS : about
    REPAIR_CATEGORIES ||--o{ REPAIR_REQUESTS : categorized
    REPAIR_CATEGORIES ||--o{ BUSINESS_REPAIR_CATEGORIES : offered

    REPAIR_REQUESTS ||--o{ REPAIR_REQUEST_IMAGES : includes
    REPAIR_REQUESTS ||--o{ QUOTES : receives

    QUOTES ||--o{ QUOTE_STATUS_HISTORY : logs
    QUOTES ||--o{ QUOTES : superseded_by
```

## 3. Tables

### users

| Column | Type / rule |
|---|---|
| `id` | UUID PK, `gen_random_uuid()` |
| `email` | text, lowercase-normalized, nullable only after anonymization; unique among non-null values |
| `password_hash` | text, nullable after account deletion/anonymization |
| `full_name` | varchar(120) |
| `phone` | varchar(20), optional, E.164-normalized when provided |
| `status` | `active` or `suspended` |
| `is_platform_admin` | boolean, default false; CLI-set only |
| `email_verified_at` | timestamptz, nullable |
| `failed_login_count` | smallint, default 0 |
| `locked_until` | timestamptz, nullable |
| `last_login_at` | timestamptz, nullable |
| `created_at`, `updated_at` | timestamptz |
| `deleted_at` | timestamptz, nullable; anonymization marker |

No separate `user_profiles` table in the MVP. Add it only if profile data grows enough to justify a split.

### refresh_tokens

| Column | Type / rule |
|---|---|
| `id` | UUID PK |
| `user_id` | FK users, `ON DELETE CASCADE` |
| `token_hash` | char(64), unique; SHA-256 of raw token |
| `family_id` | UUID; all rotations in a session family share it |
| `issued_at`, `expires_at` | timestamptz |
| `revoked_at` | timestamptz, nullable |
| `replaced_by_id` | UUID FK refresh_tokens, nullable |
| `platform` | varchar(40), optional client label |

Raw refresh tokens are never stored.

### districts and areas

| Table | Columns and constraints |
|---|---|
| `districts` | `id` UUID PK, `name` varchar(80) unique and non-blank, `is_active` boolean default true, `sort_order` smallint ≥ 0, timestamps |
| `areas` | `id` UUID PK, `district_id` FK districts `ON DELETE RESTRICT`, `name` varchar(120) non-blank, unique `(district_id, name)`, `is_active`, `sort_order` ≥ 0, timestamps |

Areas are curated; there is no GPS or precise customer address in the MVP. The importer uses district names and area names within a district as natural keys.

### device_brands and device_models

| Table | Columns and constraints |
|---|---|
| `device_brands` | `id` UUID PK, `name` varchar(80) unique and non-blank, `slug` varchar(80) unique and non-blank, `is_active`, `sort_order` ≥ 0, timestamps |
| `device_models` | `id` UUID PK, `brand_id` FK device_brands `ON DELETE RESTRICT`, `name` varchar(120) non-blank, optional `release_year` smallint constrained to 1990–2100, `is_active`, `sort_order` ≥ 0, unique `(brand_id, name)`, timestamps |

Device rows are deactivated, not deleted while referenced. No device images are stored in the MVP. The importer uses brand slugs and model names within a brand as natural keys.

### repair_categories

| Column | Type / rule |
|---|---|
| `id` | UUID PK |
| `name` | varchar(80), unique and non-blank |
| `slug` | varchar(80), unique and non-blank; lowercase letters, digits, single hyphens |
| `description` | varchar(500), optional |
| `is_active` | boolean, default true |
| `sort_order` | smallint ≥ 0 |
| `created_at`, `updated_at` | timestamptz |

Categories are used both by repair requests and by shop category opt-ins. The importer uses the slug as the natural key.

### Catalogue seed and import

- `backend/seeds/catalog/v1.json` is the versioned, curated Nepal catalogue.
- Fixture validation rejects empty sections, blank values, duplicate names/slugs, unsafe slugs, and release years outside 1990–2100. Unknown JSON fields are rejected.
- The current `1.0.0` fixture contains 13 brands, 47 models, 9 repair categories, 3 districts, and 24 areas.
- `uv run python -m app.cli.import_catalog` creates and updates rows by natural key, reactivates rows present in the fixture, and sets `is_active = false` on rows that disappear. It never deletes catalogue rows.
- The import is idempotent and transactional; `--dry-run` applies the changes and rolls them back.
- Catalogue administration has no API. The schema is created by migration `0003_catalog`.

### businesses

Created by migration `0005_businesses`.

| Column | Type / rule |
|---|---|
| `id` | UUID PK, `gen_random_uuid()` |
| `name` | varchar(120), non-blank after trimming |
| `description` | varchar(1000), nullable; non-blank and ≤ 1,000 characters when present |
| `phone` | varchar(20), non-blank; E.164 normalized by the service |
| `status` | `pending` (default), `active`, `suspended`, `closed` |
| `created_by_user_id` | FK users, restrict |
| `approved_by_user_id` | FK users, nullable, restrict |
| `approved_at` | timestamptz, nullable |
| `created_at`, `updated_at` | timestamptz |
| index | `ix_businesses_status` on `status` |

Constraints: `status` is limited to the four values; `status = 'active'` requires non-null `approved_at` and `approved_by_user_id`. New businesses start `pending`. Only the operator CLI changes status; HTTP requests never accept status or approval fields. Active means manually reviewed, not legally verified. The UI must not call it “verified.”

### business_members

- UUID PK; `business_id` FK businesses `ON DELETE CASCADE`; `user_id` FK users `ON DELETE RESTRICT`; `role` is `owner` or `staff` (default `owner`); `status` is `active` or `inactive` (default `active`); `created_at`, `updated_at`.
- Unique `(business_id, user_id)`.
- Partial unique index `ux_business_members_active_owner_business` on `(business_id) WHERE role = 'owner' AND status = 'active'`: one active owner per business.
- Partial unique index `ux_business_members_active_owner_user` on `(user_id) WHERE role = 'owner' AND status = 'active'`: one actively owned business per user in the MVP.
- `BusinessService.create` also rejects a second creation with `409` before relying on the index.
- Schema can support staff later; there is no staff invitation or staff API in the MVP.

### business_locations

- UUID PK; `business_id` FK businesses `ON DELETE CASCADE`; `area_id` FK areas `ON DELETE RESTRICT`; optional `address_line` varchar(200) and `landmark` varchar(120); `is_primary` boolean default true; timestamps.
- `address_line` and `landmark` must be non-blank within their length bounds when present.
- Partial unique index `ux_business_locations_primary` on `(business_id) WHERE is_primary = true`: one primary location per business.
- MVP onboarding creates one primary location; there is no multi-location API, GPS, or precise customer address.

### business_service_areas

- `(business_id, area_id)` composite PK; `business_id` FK businesses `ON DELETE CASCADE`; `area_id` FK areas `ON DELETE RESTRICT`; `created_at`.
- Determines which request areas the shop can see and quote. The primary location's area is automatically included at creation and must remain included when service areas are replaced.
- Only active areas in active districts are accepted by the API.

### business_repair_categories

- `(business_id, repair_category_id)` composite PK; `business_id` FK businesses `ON DELETE CASCADE`; `repair_category_id` FK repair_categories `ON DELETE RESTRICT`; `created_at`.
- Determines which repair categories the shop can see and quote. Only active repair categories are accepted by the API.

### repair_requests

Created by migration `0004_repair_requests`.

| Column | Type / rule |
|---|---|
| `id` | UUID PK |
| `consumer_user_id` | FK users, restrict |
| `client_request_id` | UUID, supplied by the client; unique `(consumer_user_id, client_request_id)` |
| `device_model_id` | FK device_models, nullable, restrict |
| `custom_device_label` | varchar(120), nullable |
| `repair_category_id` | FK repair_categories, nullable, restrict |
| `description` | varchar(2000), nullable |
| `area_id` | FK areas, nullable, restrict |
| `status` | `draft`, `submitted`, `accepted`, `cancelled`, `expired` |
| `created_at`, `updated_at` | timestamptz |
| `submitted_at`, `cancelled_at`, `expired_at` | timestamptz, nullable |

Constraints:

- `CHECK (num_nonnulls(device_model_id, custom_device_label) = 1)`.
- `custom_device_label`, when present, is non-blank and at most 120 characters.
- `description`, when present, is non-blank and at most 2,000 characters.
- `status` is limited to the five documented values.
- `status = 'submitted'` requires `submitted_at`.
- `submitted`, `accepted`, and `expired` rows require non-null category, description, and area. Incomplete rows can therefore exist only as drafts or cancelled drafts.
- Unique `(consumer_user_id, client_request_id)` makes creation retries idempotent, including concurrent retries.
- No `accepted_quote_id` column; the accepted quote is found through the quote partial unique index, avoiding circular FKs.
- Indexes: `(consumer_user_id, created_at)` for owner lists and `(status, submitted_at)` for expiry sweeps.
- Submitted requests expire after 14 days if unaccepted; expiry is applied lazily by owner reads/transitions. Draft cleanup after 7 days is documented but no scheduled cleanup job exists yet.

### repair_request_images

Created by migration `0004_repair_requests`.

| Column | Type / rule |
|---|---|
| `id` | UUID PK |
| `request_id` | FK repair_requests, `ON DELETE CASCADE` for deliberate retention cleanup |
| `storage_key` | varchar(255), unique; generated as `{request_uuid}/{random_hex}.jpg` |
| `content_type` | `image/jpeg` only after server re-encoding |
| `byte_size` | integer > 0 |
| `width`, `height` | smallint > 0, bounded to 1600 px on the longest edge |
| `sha256` | char(64), hash of the stored JPEG |
| `position` | smallint 1–3; unique `(request_id, position)` |
| `created_at` | timestamptz |

- The application enforces a maximum of three images per request and uploads only while the request is a draft.
- No original filename is stored or trusted.
- Binary files live outside PostgreSQL in private local storage; the database stores metadata only.
- Files are written atomically with mode `0600` under a `0700` directory outside any web root.
- The request owner can always read the request's images. Since Stage 5, an active business can read images for an eligible open, unexpired submitted request matching its service areas and repair categories, excluding requests created by any member of the business; ineligible or non-active callers receive `404`. Accepted-shop access is planned for Stage 6.

### quotes

| Column | Type / rule |
|---|---|
| `id` | UUID PK |
| `repair_request_id` | FK requests, restrict |
| `business_id` | FK businesses, restrict |
| `created_by_user_id` | FK users, restrict |
| `revision_no` | integer >= 1; unique `(repair_request_id, business_id, revision_no)` |
| `supersedes_quote_id` | UUID FK quotes, nullable; unique when not null |
| `status` | `submitted`, `accepted`, `declined`, `withdrawn`, `expired`, `superseded`, `closed` |
| `labour_cost_npr` | integer >= 0 |
| `parts_cost_npr` | integer >= 0 |
| `total_cost_npr` | generated stored: labour + parts |
| `part_quality` | `original_service_pack`, `refurbished`, `aftermarket`, `compatible`, `unspecified` |
| `estimated_days_min` | smallint >= 1 |
| `estimated_days_max` | smallint >= min, both required |
| `expires_at` | timestamptz |
| `warranty_days` | smallint, nullable, >= 0 |
| `warranty_text` | varchar(500), optional |
| `notes` | varchar(1000), optional |
| `conditions` | varchar(1000), optional |
| `viewed_at` | timestamptz, nullable |
| `accepted_at` | timestamptz, nullable |
| `declined_at`, `withdrawn_at` | timestamptz, nullable |
| `share_phone` | boolean, default false; meaningful after acceptance |
| `contact_share_consent_at` | timestamptz, nullable |
| `created_at`, `updated_at` | timestamptz |

Critical indexes:

```sql
-- One open quote per business/request
CREATE UNIQUE INDEX ux_quotes_open_per_shop
  ON quotes (repair_request_id, business_id)
  WHERE status = 'submitted';

-- One accepted quote per request
CREATE UNIQUE INDEX ux_quotes_accepted_per_request
  ON quotes (repair_request_id)
  WHERE status = 'accepted';

-- A quote can have at most one successor
CREATE UNIQUE INDEX ux_quotes_single_successor
  ON quotes (supersedes_quote_id)
  WHERE supersedes_quote_id IS NOT NULL;
```

Constraints:

- Amounts are non-negative; total generated by PostgreSQL.
- `estimated_days_max >= estimated_days_min`.
- `expires_at` must be after submission/creation in service validation.
- No client-supplied total.
- A revision cannot reference itself.
- Accepted quotes do not “expire” after acceptance; expiry enforcement applies to submitted quotes.
- No quote draft state in the MVP.

### quote_status_history

- UUID PK, quote FK, from_status nullable, to_status, actor_user_id nullable (null = system), reason varchar(500), created_at.
- Append-only; app role has `INSERT`/`SELECT` only.

### repair_request_status_history

Planned, not yet implemented. The current schema stores status and transition timestamps on `repair_requests`; append-only history will be added with the quote lifecycle when audit requirements are implemented. Do not claim request status history exists before that migration lands.

### notifications

- UUID PK, user FK (`ON DELETE CASCADE`), type, title, body, JSON data, read_at nullable, created_at.
- Types: quote submitted, quote accepted, quote declined, quote revised, quote withdrawn, request cancelled, request expired.
- In-app only; no email/push in the MVP.

## 4. Data ownership and access

- Repair requests belong to the consumer who created them.
- Quotes belong to the business that submitted them, but visibility is governed by request ownership and business eligibility.
- Shop members see only their own business records. An active business can read only eligible open requests and images: matching service area and repair category, submitted and unexpired, excluding requests created by any member of that business. Its API views omit customer identity, contact details, and exact address.
- Business status (`pending`, `active`, `suspended`, `closed`) is changed only by the operator CLI; no table stores an HTTP-editable status. Approval sets `approved_at` and `approved_by_user_id`; closure is terminal.
- Operators have no routine need to view photos or customer contact data; any support access must be logged and justified.
- Non-selected shops lose access when a request closes.
- Customer contact is returned to a shop only when the quote is accepted and `share_phone = true` with consent recorded (Stage 6).

## 5. Cascades and deletion

| Relationship | Behaviour |
|---|---|
| users → refresh_tokens | Cascade |
| users → notifications | Cascade |
| users → requests/quotes/businesses | Restrict; anonymize user instead |
| requests → images | Cascade only for deliberate retention cleanup |
| requests → quotes/history | Restrict |
| quotes → history | Restrict/Cascade only for controlled cleanup; no normal hard delete |
| businesses → members/locations/service areas/categories | Cascade for join rows and child records; no deletion API in MVP |
| businesses → quotes/requests | Restrict; close business instead of deleting |
| catalogue → requests | Restrict; deactivate instead |

## 6. Retention and anonymization

- Abandoned drafts and images: target deletion after 7 days; no scheduled cleanup job exists yet.
- Cancelled/expired request images: target deletion after 90 days; no scheduled cleanup job exists yet.
- Overdue submitted requests: lazily transitioned to `expired` after 14 days on owner reads/transitions.
- Deactivated users: revoke refresh tokens, null password hash, anonymize name/email/phone; retain de-identified request/quote records.
- Expired refresh tokens: cleanup after the reuse-detection window.
- Notifications: delete or archive after 90 days.
- Logs: 30 days initially.
- Exact legal retention periods require local legal review.

## 7. Migration strategy

- Every schema change is an Alembic revision.
- Never edit production schemas manually.
- Migrations run with a dedicated migrator role, not the runtime role.
- Back up before migrations.
- CI applies migrations to a fresh PostgreSQL database and checks for model drift.
- Data migrations are explicit, tested, and reversible where practical.
- Extensions and role/bootstrap SQL are documented separately from app migrations.

## 8. RLS decision

RLS is deferred. The application must enforce authorization regardless. If RLS is added later:

- establish a per-transaction authenticated database identity with `SET LOCAL`;
- add and test policies for every tenant-scoped table;
- verify behaviour through pooled connections;
- keep service-layer policies as defence in depth.
