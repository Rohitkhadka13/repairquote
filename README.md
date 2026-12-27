# RepairQuote

RepairQuote helps smartphone owners in Nepal request indicative repair estimates from local repair shops before visiting them.

> **Status: Stage 7 — hardening complete locally, pilot onboarding/measurement plan ready.** Accounts, sessions, the seeded Nepal device/repair/area catalogue, repair requests with server-backed draft resume and private photos, pending shop onboarding, CLI-only operator approval/suspension, owner-scoped profile/categories/service areas, a privacy-safe inbox for active shops, quote submission and immutable revisions, customer comparison/sorting, acceptance with optional phone-sharing consent, accepted-shop request/image access, in-app notifications, and the idempotent expiry CLI are implemented and pushed to GitHub. Stage 7 adds declared and streamed body-size enforcement, staging docs/CORS/security-header checks, encrypted backup/restore scripts with a local restore drill, the Pillow 13.0.0 upgrade with a documented `pip-audit` exception for non-reachable CVE-2026-137940 pending a fixed release (TIFF rejected, `ImageMath` unused), a 200% text-scale widget suite, an automated Android accessibility-guideline suite (tap targets, labels, WCAG text contrast), physical-device Stages 5–6/offline/slow-network QA, a release-signing pipeline with verified signed APK build/install, and the [pilot onboarding/measurement plan](docs/development/pilot_plan.md) with aggregate `infra/sql/pilot_metrics.sql`. Remote CI is green on code commit `865d349` (run `51805458056`). Remaining operator/human tasks: production keystore and real HTTPS pilot APK distribution, TalkBack listening pass, human authorization review, off-host backup scheduling/restore drill, and the 3–5 shop/four-week pilot.

## Product promise

Know the estimated repair cost before visiting multiple repair shops.

Estimates are not guaranteed final prices. A physical inspection may change the price, and customers must approve any additional cost before work proceeds. RepairQuote does not verify shops, certify parts, guarantee repairs, process payments, or provide warranties in the MVP.

## Screenshots

Captured from the Android app on a physical 720×1544 device at 100% font scale against the local development backend. Every name, email (`@example.com`), phone number, shop, request, estimate, and photo is synthetic pilot data; no real customer details, credentials, or personal photos are included. Open the [full screenshot gallery](docs/screenshots/README.md) for every customer, shop-owner, authentication, and sign-out screen.

### Authentication and sign-out

| Welcome | Sign in | Create account |
|---|---|---|
| <img src="docs/screenshots/auth/01-welcome.png" width="230" alt="Signed-out welcome page"><br>Signed-out landing page | <img src="docs/screenshots/auth/02-login.png" width="230" alt="Sign-in form"><br>Email and password sign-in | <img src="docs/screenshots/auth/03-register.png" width="230" alt="Create account form"><br>Registration with optional phone number |

| Customer account | Shop owner account | Sign out everywhere |
|---|---|---|
| <img src="docs/screenshots/customer/02-home-account-sign-out.png" width="230" alt="Customer account section with sign-out buttons"><br>Account details, Sign out, and Sign out of all devices | <img src="docs/screenshots/shop/02-owner-home-account.png" width="230" alt="Shop owner account section with sign-out buttons"><br>Same sign-out controls for shop owners | <img src="docs/screenshots/auth/04-sign-out-all-dialog.png" width="230" alt="Sign out everywhere confirmation dialog"><br>Confirmation before ending every session |

### Customer app

| Home | Request wizard | Request detail with photos |
|---|---|---|
| <img src="docs/screenshots/customer/01-home.png" width="230" alt="Customer home"><br>Home with latest request and new-request action | <img src="docs/screenshots/customer/20-wizard-problem-filled.png" width="230" alt="Request wizard problem step"><br>Problem description and private photo upload | <img src="docs/screenshots/customer/04-request-detail-top.png" width="230" alt="Request detail with private photos"><br>Request details and synthetic photo previews |

| Compare estimates | Estimate detail | Accept estimate |
|---|---|---|
| <img src="docs/screenshots/customer/08-compare-estimates.png" width="230" alt="Estimate comparison sorted by lowest total"><br>Compare estimates with sorting controls | <img src="docs/screenshots/customer/09-quote-detail.png" width="230" alt="Estimate detail"><br>Breakdown, part quality, validity, warranty, and notes | <img src="docs/screenshots/customer/10-accept-estimate-sheet.png" width="230" alt="Accept estimate sheet"><br>Accept with optional phone-sharing consent |

| Accepted request | Accepted estimate | Notifications |
|---|---|---|
| <img src="docs/screenshots/customer/12-accepted-request-detail.png" width="230" alt="Accepted request detail"><br>Accepted request with selected-shop notice | <img src="docs/screenshots/customer/14-accepted-quote-detail.png" width="230" alt="Accepted estimate detail"><br>Accepted estimate with sharing status and revision reason | <img src="docs/screenshots/customer/15-notifications.png" width="230" alt="Notifications list"><br>In-app notifications with unread indicators |

### Shop owner app

| Shop owner home | Set up your shop | Approved shop dashboard |
|---|---|---|
| <img src="docs/screenshots/shop/01-owner-home.png" width="230" alt="Shop owner home"><br>Home with entry to shop tools | <img src="docs/screenshots/shop/23-onboarding-form.png" width="230" alt="Shop onboarding form"><br>Onboarding before operator approval | <img src="docs/screenshots/shop/03-dashboard.png" width="230" alt="Approved shop dashboard"><br>Approved shop profile, service areas, and categories |

| Request inbox | Request details | Submit estimate |
|---|---|---|
| <img src="docs/screenshots/shop/05-request-inbox.png" width="230" alt="Shop request inbox"><br>Matching open requests with customer identity hidden | <img src="docs/screenshots/shop/06-request-detail.png" width="230" alt="Shop request detail"><br>Privacy-safe request details and current estimate | <img src="docs/screenshots/shop/10-quote-form-filled-costs.png" width="230" alt="Estimate form with costs and part quality"><br>Costs, calculated total, and part quality |

| Your estimates | Accepted estimate and customer contact | Edit shop profile |
|---|---|---|
| <img src="docs/screenshots/shop/17-your-estimates.png" width="230" alt="Shop estimates list"><br>Submitted and accepted estimates | <img src="docs/screenshots/shop/19-quote-detail-accepted-contact-history.png" width="230" alt="Accepted estimate with customer contact after consent"><br>Contact details appear only after acceptance with consent | <img src="docs/screenshots/shop/22-edit-profile-categories.png" width="230" alt="Edit shop profile repair categories"><br>Service areas, repair categories, and Save changes |

## Quick start

Prerequisites: Flutter 3.50.3+, Android SDK, Python 3.13 via `uv`, Docker with Compose, and Git.

```bash
git clone <repository-url> repairquote
cd repairquote

cp .env.example .env
cp backend/.env.example backend/.env

docker compose --env-file .env -f infra/docker-compose.yml up -d db

cd backend
uv sync --frozen
uv run alembic upgrade head
uv run python -m app.cli.import_catalog
uv run uvicorn app.main:app --reload --no-access-log
```

In another terminal:

```bash
curl http://127.0.0.1:8000/healthz
curl http://127.0.0.1:8000/readyz
curl 'http://127.0.0.1:8000/api/v1/catalog/brands?limit=5'
curl 'http://127.0.0.1:8000/api/v1/catalog/models?q=galaxy&limit=5'

cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

`10.0.2.2` reaches the host from the Android emulator. Use the development machine's LAN address or a tunnel for a physical device. Debug builds allow cleartext HTTP for local development; release builds require HTTPS.

Full instructions: [Setup](docs/development/setup.md).

## Checks

```bash
make backend-lint      # Ruff format check, Ruff, mypy
make backend-test      # pytest against PostgreSQL
make catalog-dry-run   # validate the catalogue fixture without committing
make catalog-import    # create/update/deactivate catalogue rows
make mobile-check      # dart format check, flutter analyze, flutter test
make mobile-build      # debug APK
make check             # backend and mobile checks
```

## Locked MVP decisions

- One Flutter Android app with consumer and shop-owner experiences.
- Requests are broadcast to approved shops serving the request's area and repair category.
- Shops must be manually approved before quoting.
- Email + password authentication; phone is optional.
- English-first UI with internationalization scaffolding.
- FastAPI modular monolith and PostgreSQL.
- Quote changes are immutable revisions with explicit customer approval.
- Customer identity and contact details remain hidden from shops until acceptance with consent.
- Administration is CLI-only in the MVP: catalogue seeding, shop approval, expiry processing, admin bootstrap.
- No AI, reviews, payments, chat, push notifications, maps, Redis, Celery, or admin UI in the MVP.

## Repository layout

```text
repairquote/
├── mobile/                   # Flutter Android app
├── backend/                  # FastAPI modular monolith and Alembic
├── docs/                     # Product, architecture, security, API, testing
├── infra/                    # Local Compose, DB bootstrap, backup/restore scripts, pilot metrics SQL
├── .github/workflows/        # CI
├── Makefile
└── .editorconfig
```

## Documentation

| Document | Purpose |
|---|---|
| [Product requirements](docs/product/product_requirements.md) | Product scope, users, requirements, metrics, non-goals |
| [User journeys](docs/product/user_journeys.md) | Consumer, shop, admin, and failure journeys |
| [Screenshots](docs/screenshots/README.md) | Full gallery of authentication, customer, and shop-owner screens on synthetic pilot data |
| [Wireframes](docs/product/wireframes.md) | Low-fidelity screen and state plan |
| [System design](docs/architecture/system_design.md) | Architecture, components, data flows, deployment |
| [Repository structure](docs/architecture/repository_structure.md) | Flutter and backend trees, layer rules |
| [Architecture decisions](docs/architecture/architecture_decisions.md) | Key decisions and trade-offs |
| [Database schema](docs/database/database_schema.md) | ER model, constraints, indexes, retention |
| [API contracts](docs/api/api_contracts.md) | Endpoints, conventions, errors, state transitions |
| [Security design](docs/security/security_design.md) | Auth, API/database/upload security, threat model |
| [Test strategy](docs/testing/test_strategy.md) | Test layers, security matrix, CI, manual QA |
| [Setup](docs/development/setup.md) | Local environment, database roles, release signing, commands |
| [Pilot plan](docs/development/pilot_plan.md) | Shop onboarding, support, four-week measurement, and exit criteria |
| [Coding standards](docs/development/coding_standards.md) | Dart, Python, API, security conventions |
| [Roadmap](docs/development/roadmap.md) | Stage tasks, estimates, acceptance gates |
| [Zero-budget assessment](docs/development/zero_budget_assessment.md) | Free-tier limits, costs, spend sequence |
| [Development log](docs/development/development_log.md) | Stage status and decisions |

## Technology

- Flutter 3.50.3 / Dart 3.14.3, BLoC, GoRouter, Dio, Freezed, json_serializable, GetIt, flutter_secure_storage, image_picker, gen-l10n
- Python 3.13, FastAPI, Pydantic v2, SQLAlchemy 2.x (sync), PostgreSQL 16, Alembic, Pillow
- pytest, Ruff, mypy, pip-audit
- Docker Compose for local PostgreSQL
- GitHub Actions for CI

## Non-negotiable security rules

- Authorize every object and action on the server.
- Never trust roles, user IDs, ownership, totals, or statuses supplied by clients.
- Store refresh tokens hashed; keep access tokens in memory on mobile.
- Validate uploads by content, limit size and pixels, strip metadata, re-encode, store privately, and serve through authenticated endpoints.
- Do not claim a shop or part is verified without evidence and a real process.
- Do not commit secrets, production data, or customer photos.

## Development stages

Stages 1–6 are implemented and pushed to GitHub, and Stage 7 hardening plus the pilot plan are complete locally. Stage 4 adds repair requests and private image upload; Stage 5 adds pending shop onboarding, CLI-only approval/suspension/closure, owner-scoped profile/category/service-area editing, and the eligible-request inbox with privacy-safe request views and eligible-shop photo access; Stage 6 adds quote submission, immutable revisions with explicit customer approval, customer comparison/sorting, acceptance with optional phone-sharing consent, accepted-shop request/image access, in-app notifications with unread badges, and the idempotent expiry CLI (`uv run python -m app.cli.expire_quotes`). Stage 7 adds streamed/declared body caps, staging docs/CORS/header tests, encrypted backup/restore under [`infra/backup`](infra/backup/README.md) with a completed local restore drill, the Pillow 13.0.0 upgrade with a documented non-reachable CVE-2026-137940 audit exception pending a fixed release, 200% text-scale widget coverage, automated Android accessibility-guideline coverage (tap targets, labels, WCAG text contrast), physical-device Stages 5–6/offline/slow-network/200% text QA, release signing with signed APK verification, and the [pilot plan](docs/development/pilot_plan.md); remote CI on `865d349` is green. Production signing credentials/distribution, human screen-reader/authorization gates, off-host backups, and the 3–5 shop pilot remain. See the [roadmap](docs/development/roadmap.md) and [development log](docs/development/development_log.md).
