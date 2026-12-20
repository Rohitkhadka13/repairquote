# RepairQuote — Planned Repository and Code Structure

- **Status:** Stages 1–6 implemented locally and pushed to GitHub; trees remain the target layout with actual Stage 6 modules noted
- **Last updated:** 2026-12-20
- **Important:** The trees show the target layout; feature files are added as their stages land. Quote and notification modules, shop pages, private image handling inside `repair_requests`, and the expiry CLI now exist.

## 1. Monorepo layout

```text
repairquote/
├── mobile/                     # Flutter Android app
├── backend/                    # FastAPI modular monolith
├── docs/                       # Product, architecture, API, security, testing
├── infra/                      # Docker Compose, proxy config, operational scripts
├── .github/workflows/          # CI
├── README.md
├── Makefile                    # local command shortcuts
├── .editorconfig
└── .gitignore
```

Do not create folders merely to match a diagram. Add application folders when their first real file exists.

## 2. Flutter structure

```text
mobile/
├── android/
├── assets/
│   ├── fonts/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── bootstrap.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/
│   │   │   ├── app_router.dart
│   │   │   ├── route_names.dart
│   │   │   └── route_guards.dart
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── app_colors.dart
│   │   │   ├── app_typography.dart
│   │   │   └── app_spacing.dart
│   │   └── config/app_config.dart
│   ├── core/
│   │   ├── network/
│   │   │   ├── dio_factory.dart
│   │   │   ├── api_client.dart
│   │   │   ├── api_endpoints.dart
│   │   │   ├── problem_details.dart
│   │   │   └── interceptors/
│   │   ├── storage/secure_storage.dart
│   │   ├── di/injection.dart
│   │   ├── errors/
│   │   ├── validators/
│   │   ├── formatters/
│   │   └── widgets/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── catalog/
│   │   ├── repair_requests/
│   │   ├── quotes/
│   │   ├── shop/
│   │   ├── profile/
│   │   └── notifications/
│   └── shared/
│       ├── enums/
│       ├── models/
│       └── widgets/
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
├── integration_test/
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

### Flutter layer rules

- **Presentation:** pages, widgets, BLoC/Cubit, loading/empty/error/success states.
- **Application:** orchestration inside BLoC/Cubit; no API or database implementation.
- **Domain:** entities, repository contracts, state enums, money/date rules. Add only where useful.
- **Data:** Dio clients, Freezed DTOs with `json_serializable`, repository implementations, error mapping.
- **Core:** network, auth refresh, secure storage, DI, shared failures, validators.
- **Shared:** design-system widgets and cross-feature types.

### Deliberate deviations

- No separate `consumer/` vertical. Consumer screens live in `repair_requests`, `quotes`, `catalog`, and `profile`.
- No use-case class for trivial operations. Add orchestration only when it improves testability or enforces a rule.
- Use one set of Freezed models where API and domain shapes are identical; add view models only where presentation differs.
- Access token in memory; only refresh token in secure storage.
- No disk caching of private request photos without a logout-clearing strategy.
- Bottom navigation only where the consumer/shop experience needs it; do not force a dashboard onto the consumer.

## 3. Backend structure

```text
backend/
├── app/
│   ├── main.py
│   ├── cli/
│   │   ├── import_catalog.py
│   │   ├── manage_business.py
│   │   └── expire_quotes.py
│   ├── core/
│   │   ├── config.py
│   │   ├── security.py
│   │   ├── exceptions.py
│   │   ├── problem_details.py
│   │   ├── logging.py
│   │   ├── middleware.py
│   │   └── rate_limit.py
│   ├── db/
│   │   ├── session.py
│   │   └── base.py
│   ├── api/
│   │   ├── dependencies.py
│   │   ├── router.py
│   │   └── v1/router.py
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── router.py
│   │   │   ├── schemas.py
│   │   │   ├── models.py
│   │   │   ├── service.py
│   │   │   ├── repository.py
│   │   │   ├── policies.py
│   │   │   └── dependencies.py
│   │   ├── users/
│   │   ├── catalog/
│   │   ├── businesses/
│   │   ├── repair_requests/   # includes private image upload/storage pipeline
│   │   ├── quotes/            # includes shared expiry/lifecycle layer
│   │   └── notifications/
│   └── utils/
├── alembic/
│   ├── versions/
│   └── env.py
├── fixtures/
├── tests/
│   ├── factories/
│   ├── unit/
│   ├── integration/
│   └── security/
├── scripts/
├── pyproject.toml
├── alembic.ini
├── Dockerfile
├── .env.example
└── README.md
```

### Backend layer rules

```text
router → service/policy → repository/model/database
                ↘ domain exceptions
core ← shared infrastructure; no feature imports
```

- Routers: HTTP binding, status codes, response models, dependencies. No SQL.
- Services: transactions, authorization calls, business rules, state transitions.
- Policies: object/function authorization functions, unit-tested.
- Repositories: scoped query composition, added where they reduce duplication or enforce ownership.
- Models: SQLAlchemy mappings and constraints.
- Core: config, JWT/password primitives, error mapping, logging, middleware, rate limits.
- CLI: operator-only commands; no HTTP admin API.

Do not duplicate feature code in top-level `schemas/` or `services/` dumping grounds. Shared code lives in `core/` only when it is genuinely cross-cutting.

## 4. Infrastructure target

```text
infra/
├── docker-compose.yml
├── reverse-proxy/              # TLS and request limits when deployed
├── db/                         # role/bootstrap SQL
└── backup/                     # backup and restore scripts/runbooks
```

- Compose PostgreSQL binds to `127.0.0.1` only.
- Runtime DB role separate from migration role.
- Private upload volume outside the web root.
- No secrets committed; `.env.example` only.

## 5. Creation order for Stage 1

1. Root repository files and `Makefile`.
2. `backend/pyproject.toml`, FastAPI skeleton, config, logging, errors, health endpoints.
3. `infra/docker-compose.yml` and database role bootstrap.
4. Alembic environment and initial baseline.
5. `mobile/` Flutter project, theme, router, DI, secure storage skeleton.
6. CI workflows; `main` is pushed to GitHub, but remote workflow results have not yet been confirmed.
7. Update setup documentation with tested commands.

## 6. Naming

- Dart files: `snake_case.dart`; types: `UpperCamelCase`.
- Python modules: `snake_case.py`; classes: `UpperCamelCase`; functions/variables: `snake_case`.
- API JSON fields: `snake_case`.
- Database tables/columns: `snake_case`.
- Environment variables: `UPPER_SNAKE_CASE`.
- Route names: stable and centralized in Flutter.
- Feature names aligned across API, database, and mobile where practical.
