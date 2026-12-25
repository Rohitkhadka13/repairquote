# RepairQuote — Local Setup

- **Status:** Stage 7 in progress; Stages 1–6 implemented and pushed to GitHub, hardening/backup/dependency/200% text-scale and automated accessibility-guideline checks, physical-device Stages 5–6 smoke and offline/slow-network QA, release-signing pipeline, signed release APK verification, and the pilot onboarding/measurement plan are complete locally; remote CI run `51614073070` on `fa2af7d` green; production keystore, remaining manual/off-host/pilot tasks pending
- **Last updated:** 2026-12-24
- **Platforms:** macOS or Linux for development; Android app and PostgreSQL-backed API

## 1. Prerequisites

| Tool | Tested version | Notes |
|---|---|---|
| Flutter / Dart | 3.50.3 / 3.14.3 | Stable channel; Android toolchain configured |
| Android SDK | 36–37 | `flutter doctor` must pass the Android checks |
| Python | 3.13 | Installed automatically by `uv` from `backend/.python-version` |
| uv | 0.13.14+ | Python dependency and virtualenv management |
| JDK | HotSpot 21/22 | Tested with Oracle JDK 22.0.1 for release builds; see [Android signing](#8-android-signing) |
| PostgreSQL | 16+ | Docker Compose is the documented default; a local server works too |
| Docker + Compose | Current | Required only for the Compose database path |
| Git | Current | |

No iOS, web, or desktop targets are configured. Xcode/simulators are not required.

## 2. Repository

```bash
git clone <repository-url> repairquote
cd repairquote
```

Copy the two local environment files:

```bash
cp .env.example .env
cp backend/.env.example backend/.env
```

Both files contain development-only values. `.env` supplies the Compose owner password; `backend/.env` supplies the runtime and migration database URLs. Neither file is committed. Production credentials are injected by the deployment environment.

## 3. Database

### Docker Compose (default)

```bash
docker compose --env-file .env -f infra/docker-compose.yml up -d db
```

The first start creates:

| Role / database | Purpose |
|---|---|
| `repairquote_owner` | Compose superuser and database owner; not used by the app |
| `repairquote_migrator` | Alembic migrations |
| `repairquote_app` | Runtime DML only |
| `repairquote` | Development database |
| `repairquote_test` | Integration-test database |

Initialization runs only on a fresh volume. To recreate it deliberately:

```bash
docker compose --env-file .env -f infra/docker-compose.yml down -v
docker compose --env-file .env -f infra/docker-compose.yml up -d db
```

`down -v` destroys the local database.

### Local PostgreSQL fallback

When Docker is unavailable, install PostgreSQL 16 and run a temporary cluster:

```bash
brew install postgresql@16
PGBIN=/opt/homebrew/opt/postgresql@16/bin
PAGEDATA="$PWD/backend/.local/pgdata"
mkdir -p "$PAGEDATA"
"$PGBIN/initdb" -D "$PAGEDATA" -U postgres --auth=trust --encoding=UTF8 --locale=C
"$PGBIN/pg_ctl" -D "$PAGEDATA" -o "-p 5432 -k /tmp" -l "$PAGEDATA/server.log" start

psql -h 127.0.0.1 -U postgres -d postgres \
  -c "CREATE ROLE repairquote_owner LOGIN SUPERUSER PASSWORD 'repairquote_dev_owner';"
psql -h 127.0.0.1 -U postgres -d postgres \
  -c "CREATE DATABASE repairquote OWNER repairquote_owner;"
psql -h 127.0.0.1 -U repairquote_owner -d repairquote \
  -v ON_ERROR_STOP=1 -f infra/db/init/001_roles.sql
```

Stop it with `"$PGBIN/pg_ctl" -D "$PAGEDATA" stop`. `backend/.local/` is ignored by Git.

## 4. Backend

```bash
cd backend
uv sync --frozen
uv run alembic upgrade head
uv run uvicorn app.main:app --reload --no-access-log
```

`uv` installs Python 3.13 if needed and creates `.venv`. The API listens on `http://127.0.0.1:8000`.

```bash
curl http://127.0.0.1:8000/healthz
curl http://127.0.0.1:8000/readyz
```

Expected: both return `200`; `/readyz` checks `SELECT 1` as the runtime role. OpenAPI docs are available at `/docs` only in development and test environments.

Uploaded request photos are written under `IMAGE_STORAGE_DIR`, which defaults to `backend/var/private-images` when the API runs from `backend/`. It must stay outside any public web root and is ignored by Git. Keep it writable by the API process; image directories are created `0700` and files `0600`.

Backend checks:

```bash
uv run ruff format --check .
uv run ruff check .
uv run mypy app tests
uv run pytest
uv run pip-audit --ignore-vuln CVE-2026-137940
```

Integration tests require the test database. They never fall back to SQLite.

`CVE-2026-137940` is an upstream Pillow advisory (published 2026-12-22) affecting `ImageMath` divide/modulo over crafted mode-I TIFF images through Pillow `13.0.0`; no fixed PyPI release was available at verification time. RepairQuote imports only `Image`/`ImageOps`, allows only JPEG/PNG/WebP uploads (TIFF is rejected with `unsupported-format`, asserted in `tests/integration/test_repair_request_images.py`), and never calls `ImageMath`. The audit exception stays explicit in `setup.md`, CI, and docs until a fixed Pillow release is adopted, then must be removed.

## 5. Flutter

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

- `10.0.2.2` reaches the host from the Android emulator.
- For a physical device, use the host's LAN address or an HTTPS tunnel.
- Debug builds permit cleartext HTTP for local development only.
- Release builds reject a non-HTTPS API URL at startup.
- `APP_ENV` can be supplied with `--dart-define` (`development`, `staging`, `production`).

Flutter checks:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

## 6. Migrations and seed data

```bash
cd backend
uv run alembic revision --autogenerate -m "describe change"
uv run alembic upgrade head
uv run alembic check
```

### Catalogue import

The catalogue fixture is `backend/seeds/catalog/v1.json`. Apply it after migrations:

```bash
cd backend
uv run python -m app.cli.import_catalog --dry-run
uv run python -m app.cli.import_catalog
```

The first real import of fixture `1.0.0` reports 13 brands, 47 models, 9 repair categories, 3 districts, and 24 areas created. Running it again reports zero changes. The importer is idempotent and transactional:

- Natural keys: brand/category slug, district name, and model/area names within their parent.
- Present rows are created, updated, or reactivated.
- Rows missing from the fixture are set `is_active = false`; they are never deleted.
- `--dry-run` applies inside a transaction and rolls back, so it validates without changing data.

From the repository root, `make catalog-dry-run` and `make catalog-import` wrap the same commands. The fixture is curated data, not fake market activity. Never create fake shops, quotes, reviews, or market statistics.

### Business onboarding and operator CLI

A signed-in mobile user can create a shop from the home screen's shop card; the shop starts `pending` and has no inbox access. Approve it with the server CLI before the shop inbox becomes available:

```bash
cd backend

# List shops (optional: --status pending|active|suspended|closed, --limit, --offset)
uv run python -m app.cli.manage_business list
uv run python -m app.cli.manage_business list --status pending

# First promote an existing account to platform admin (CLI/DB access only)
uv run python -m app.cli.manage_business promote-admin ops@example.com

# Business status commands require --operator-email of an active platform admin
uv run python -m app.cli.manage_business approve <BUSINESS_ID> --operator-email ops@example.com
uv run python -m app.cli.manage_business suspend <BUSINESS_ID> --operator-email ops@example.com --reason "Document review"
uv run python -m app.cli.manage_business close <BUSINESS_ID> --operator-email ops@example.com --reason "Owner requested closure"

# Remove platform admin access
uv run python -m app.cli.manage_business demote-admin ops@example.com
```

- `list` supports optional `--status pending|active|suspended|closed`, `--limit` (1–200), and `--offset`.
- Status values are `pending`, `active`, `suspended`, and `closed`. Only the CLI changes them; there are no HTTP admin endpoints and clients cannot send status or approval fields.
- `approve` activates `pending` or `suspended` shops and records approval metadata (`approved_at`, `approved_by_user_id`); approving an already active shop is a no-op, and a `closed` shop cannot be approved. `suspend` requires `--reason` and applies only to an active shop. `close` requires `--reason`, applies to any non-closed shop, and is terminal. `approve`/`suspend`/`close` require an active platform-admin operator account.
- `promote-admin` and `demote-admin` are CLI/DB-only operations; there are no HTTP endpoints for changing admin status.
- Status and admin changes emit structured `business_status_changed` / `platform_admin_changed` logs without customer data.
- Stage 5 adds migration `0005_businesses`; `uv run alembic upgrade head` applies it.
- Stage 6 adds migration `0006_quotes` (quotes, append-only quote/request status history, notifications); `uv run alembic upgrade head` applies it. Restart the local uvicorn process after pulling Stage 6 so the quote, notification, and expiry endpoints and authorization rules are live.

### Quote and request expiry job

Quote and request expiry is enforced lazily on API reads/transitions and persisted by an idempotent CLI job that uses the same lifecycle layer:

```bash
cd backend
uv run python -m app.cli.expire_quotes
```

Expected output (counts vary and may be zero): `Expired N repair requests and N estimates.` The command can be run manually or from cron/systemd. Submitted requests expire 14 days after submission and any open quotes close with history and notifications. Submitted quotes expire at their own `expires_at` (standalone quote expiry records history without a notification). Accepted requests and accepted quotes do not expire. Repair request/quote expiry persistence is CLI/API-only; there are no HTTP admin endpoints.

Rules:

- Review every generated migration; autogenerate is not authoritative.
- Use the migrator role only for migrations.
- Back up before production migrations.
- Catalogue changes are seed/CLI-only. Do not add catalogue write endpoints.

## 7. Environment variables

Backend (see `backend/.env.example`):

| Variable | Purpose |
|---|---|
| `APP_ENV` | `development`, `test`, `staging`, or `production` |
| `APP_NAME`, `APP_VERSION` | Service metadata |
| `LOG_LEVEL` | Standard logging level |
| `DATABASE_URL` | Runtime `repairquote_app` connection |
| `MIGRATION_DATABASE_URL` | Alembic `repairquote_migrator` connection |
| `JWT_SECRET` | At least 32 characters; production rejects dev/test placeholders |
| `JWT_ISSUER`, `JWT_AUDIENCE` | Access-token issuer and audience validation |
| `ACCESS_TOKEN_TTL_SECONDS`, `REFRESH_TOKEN_TTL_DAYS` | Session lifetimes |
| `DATABASE_POOL_SIZE`, `DATABASE_MAX_OVERFLOW` | Bounded connection pool |
| `DATABASE_CONNECT_TIMEOUT_SECONDS` | Database connection timeout |
| `MAX_REQUEST_BODY_BYTES` | Declared JSON body-size limit (default 1 MiB) |
| `MAX_IMAGE_UPLOAD_BYTES` | Streaming per-image cap for request photo uploads (default 8 MiB) |
| `MAX_MULTIPART_BODY_BYTES` | Multipart body allowance for one image plus overhead (default 8,650,752 bytes) |
| `IMAGE_STORAGE_DIR` | Private image directory outside any public web root (default `var/private-images`, relative to the backend working directory); created on demand |

Flutter:

| Variable | Purpose |
|---|---|
| `API_BASE_URL` | Absolute API URL, including `/api/v1` |
| `APP_ENV` | Named environment; defaults to `development` |

Never commit real `.env` files, signing keys, or production secrets.

## 8. Android signing

The application ID is `com.repairquote.app`. Release builds are configured by `mobile/android/app/build.gradle.kts` to read signing credentials from a properties file **outside version control**:

- `REPAIRQUOTE_KEY_PROPERTIES` environment variable pointing at the properties file, or
- the ignored `mobile/android/key.properties` file.

A release task fails during Gradle configuration if neither file exists, or if `storeFile`, `storePassword`, `keyAlias`, or `keyPassword` is missing. Release builds never fall back to debug signing. Never commit keystores, `key.properties`, passwords, or debug-signed pilot builds.

### Generate the keystore (once, operator machine)

```bash
KEYDIR="$HOME/.config/repairquote/android"
mkdir -p -m 700 "$KEYDIR"
keytool -genkeypair -v -storetype PKCS12 \
  -keystore "$KEYDIR/repairquote-release.jks" \
  -alias repairquote-release \
  -keyalg RSA -keysize 4096 -validity 10000
chmod 600 "$KEYDIR/repairquote-release.jks"
```

Answer the certificate prompts with real operator details and store the keystore password, key password, and a backup of the `.jks` file in the operator password manager/offline vault. Losing the keystore prevents updating an already installed app with the same application ID.

Create the properties file with owner-only permissions:

```bash
cat > "$KEYDIR/key.properties" <<'EOF'
storeFile=/absolute/path/to/repairquote-release.jks
storePassword=<keystore password>
keyAlias=repairquote-release
keyPassword=<key password>
EOF
chmod 600 "$KEYDIR/key.properties"
```

`storeFile` can be absolute or relative to the properties file's directory. `git check-ignore -v mobile/android/key.properties` must confirm any in-repo fallback path is ignored.

### JDK requirement

Release lint runs through Android Gradle Plugin 9.3.1 and needs a HotSpot JDK 21 or newer. Tested locally with Oracle JDK 22.0.1:

```bash
flutter config --jdk-dir="/Library/Java/JavaVirtualMachines/jdk-22.jdk/Contents/Home"
```

The Android Studio bundled JBR 17 failed release lint with a `java.util.List.removeLast()` crash, and IBM Semeru 21 (OpenJ9 VM) failed with `Flight Recorder is not supported on this VM`. Debug builds still work with the default JDK.

### Build and verify the release APK

Release builds require an HTTPS API URL; HTTP URLs are rejected at app startup. Build with the real production/pilot endpoint:

```bash
cd mobile
REPAIRQUOTE_KEY_PROPERTIES="$HOME/.config/repairquote/android/key.properties" \
flutter build apk --release \
  --dart-define=API_BASE_URL=https://api.example.org/api/v1 \
  --dart-define=APP_ENV=production
```

Verify signature, manifest, and checksum before distribution:

```bash
BT="$HOME/Library/Android/sdk/build-tools/36.0.0"
"$BT/apksigner" verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk
"$BT/aapt2" dump badging build/app/outputs/flutter-apk/app-release.apk | grep -E "^package:|targetSdkVersion"
shasum -a 256 build/app/outputs/flutter-apk/app-release.apk
```

Expected: `apksigner` verifies the APK with the operator certificate, the package is `com.repairquote.app`, and `adb shell run-as com.repairquote.app id` fails because the release build is not debuggable. Record `versionName`/`versionCode`, commit, API environment, date, and SHA-256 in the distribution log outside Git.

A local QA build made with a disposable outside-repo QA keystore, a placeholder `https://api.repairquote.invalid/api/v1` URL, and `APP_ENV=production` confirmed the pipeline and installed/launched on a physical vivo 1906 (Android 11); that placeholder build is **not** distributable because it cannot reach a real API. Replace the URL and use the production keystore for pilot distribution.

### Pilot installation instructions

1. Send the signed APK and its SHA-256 through the agreed pilot channel; do not publish debug builds.
2. On the Android phone, allow installing unknown apps for the file manager/browser used to open the APK, verify the checksum, and install. If a debug build with a different signature is installed, uninstall `com.repairquote.app` first (this clears app data), or keep the same release keystore for upgrades.
3. Launch RepairQuote, create an account or sign in, and confirm the API is reachable over HTTPS. Report the version code and checksum with any support request.
4. The pilot uses direct APK distribution; Google Play signing/upload is not configured.

## 9. Backups and restore

Encrypted PostgreSQL and image backups use `infra/backup/backup.sh` and `infra/backup/restore.sh`; see [infra/backup/README.md](../../infra/backup/README.md) for the runbook, passphrase handling, refusal guards, and the PostgreSQL 16 client `PATH` requirement. Backup artifacts, dumps, and passphrase files must stay outside the repository. A local restore drill passed on 2026-12-21; scheduling, off-host copies, and production key custody remain operator tasks. The pilot onboarding and weekly measurement plan is in [pilot_plan.md](pilot_plan.md); aggregate-report SQL lives in `infra/sql/pilot_metrics.sql`.

## 10. Common failures

- **Emulator cannot reach localhost:** use `10.0.2.2`.
- **Database authentication failure:** verify the role passwords in `backend/.env` and the initialized volume.
- **Migration fails:** confirm `MIGRATION_DATABASE_URL`, migrator privileges, and migration order.
- **Cleartext HTTP blocked on a physical device:** use a debug tunnel or HTTPS; release builds are HTTPS-only.
- **Gradle download times out:** retry with a stable network. The wrapper pins Gradle 9.5.0.
- **Release lint crashes on `java.util.List.removeLast()` or `Flight Recorder is not supported on this VM`:** use a HotSpot JDK 21/22 for `flutter build apk --release` (see section 8), not the Android Studio JBR 17 or an OpenJ9/Semeru JDK.
- **Release build fails with “Release signing requires …”:** set `REPAIRQUOTE_KEY_PROPERTIES` to a readable `0600` properties file outside the repository or create ignored `mobile/android/key.properties`; verify the `storeFile` keystore exists. Release builds intentionally never fall back to debug keys.
- **Flutter plugin conflict:** inspect `flutter pub deps` and resolve deliberately; do not blindly upgrade mid-stage.
- **Image upload returns 5xx or images fail to load:** confirm `IMAGE_STORAGE_DIR` exists or can be created, is writable by the API process, and is not served directly by a web server.

## 11. CI

`.github/workflows/ci.yml` runs backend formatting, linting, typing, migrations, drift check, tests, and `pip-audit` against PostgreSQL 16, plus Flutter format, analyze, tests, and a debug APK build on `main`.

GitHub Actions runs for `61d184e` (run #4) and the Stage 7 hardening commit `82445d7` (run `50829491123`) completed with both Backend and Mobile jobs green. Local checks are recorded in the [development log](development_log.md); after pushing new commits, confirm the new remote run completes successfully before claiming CI green.
