# Backup and Restore Runbook

- **Status:** scripts and local restore drill implemented; off-host scheduling and production key custody remain operator tasks
- **Last updated:** 2026-12-21

## What is protected

- **PostgreSQL** — custom-format `pg_dump` containing schema, data, status histories, roles/grants (roles must exist on the target cluster), and `alembic_version`.
- **Private images** — compressed tar of `IMAGE_STORAGE_DIR` (outside any web root).
- **Encryption** — each artifact is encrypted with OpenSSL AES-256-CBC (PBKDF2, 200,000 iterations) using a passphrase from a `0600` file outside the repository. A SHA-256 sidecar is written next to every `.enc` file and checked before restore when present.

Backups contain PII (accounts, requests, quotes, images) and customer/shop data. They must stay encrypted, be readable only by the operator, and be copied to access-controlled off-host storage. Never commit dumps, passphrase files, or backup directories to Git.

## Prerequisites

- PostgreSQL 16 client tools: `pg_dump`, `pg_restore`, `psql` (use client tools matching the server major version; newer clients can emit settings the older server rejects). On macOS with Homebrew, put the PostgreSQL 16 binaries first if `libpq` is linked globally:

  ```bash
  export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"
  ```

- `openssl`, `tar`, and `sha256sum` or `shasum`.
- A dedicated backup passphrase file outside the repository:

  ```bash
  install -m 600 /dev/null /private/path/repairquote-backup.pass
  openssl rand -base64 48 > /private/path/repairquote-backup.pass
  chmod 600 /private/path/repairquote-backup.pass
  ```

  Store a copy in the operator's password manager or secret vault. Without it, backups cannot be restored.
- A private backup directory outside the repository (the script enforces `0700` and creates `0600` artifacts):

  ```bash
  mkdir -p -m 700 /private/backups/repairquote
  ```

- A PostgreSQL login permitted to read the database. Prefer a dedicated least-privilege backup role or the owner role on a private network; use `.pgpass`/`PGPASSFILE` or an environment file with `0600` permissions. Do not place credentials on shared command lines or in shell history.
- For restore, an existing **fresh scratch database** on the target cluster. `pg_restore` does not create the database.

## Backup

Use a restricted environment file (mode `0600`, loaded by the scheduler or shell; not committed):

```bash
BACKUP_DATABASE_URL=postgresql://repairquote_backup:<secret>@127.0.0.1:5432/repairquote
BACKUP_DIR=/private/backups/repairquote
BACKUP_ENCRYPTION_PASSPHRASE_FILE=/private/path/repairquote-backup.pass
BACKUP_IMAGES_DIR=/private/repairquote/private-images
```

Run:

```bash
infra/backup/backup.sh
```

Outputs (UTC timestamped, with `.sha256` sidecars):

- `repairquote-db-<timestamp>.dump.enc`
- `repairquote-images-<timestamp>.tar.gz.enc` (when `BACKUP_IMAGES_DIR` is set)

The script uses `umask 077`, encrypts only after `pg_dump` succeeds, and removes the plaintext dump from its temporary directory on exit. It does **not** copy artifacts off-host; synchronize the encrypted files and checksums to access-controlled storage after a successful run.

### Scheduling

- Run nightly through cron/systemd or the hosting scheduler using the restricted environment file.
- Example cron entry (05:00 UTC daily):

  ```cron
  0 5 * * * /srv/repairquote/infra/backup/backup.sh >> /var/log/repairquote-backup.log 2>&1
  ```

- Prune older encrypted artifacts only after confirming the run completed and a recent restore has been verified. A reasonable pilot policy is 30 daily copies plus 12 monthly copies.
- Copy artifacts to a different failure domain (off-host/offline) with access controls and encryption at rest.

## Restore drill (monthly, or before any production restore)

Restore into a **new scratch database**, never directly over the live database:

```bash
export PGPASSWORD='<owner or admin password for the scratch cluster>'
createdb -h 127.0.0.1 -p 5432 -U repairquote_owner repairquote_restore_drill

BACKUP_FILE=/private/backups/repairquote/repairquote-db-<timestamp>.dump.enc \
BACKUP_ENCRYPTION_PASSPHRASE_FILE=/private/path/repairquote-backup.pass \
RESTORE_DATABASE_URL=postgresql://repairquote_owner:<secret>@127.0.0.1:5432/repairquote_restore_drill \
BACKUP_IMAGES_FILE=/private/backups/repairquote/repairquote-images-<timestamp>.tar.gz.enc \
RESTORE_IMAGES_DIR=/private/restore-drill-images \
  infra/backup/restore.sh
```

Then verify before dropping the scratch database:

1. The restore script exits zero and prints the restored `alembic_version`.
2. Row counts for key tables (`users`, `repair_requests`, `repair_request_images`, `businesses`, `quotes`, `quote_status_history`, `repair_request_status_history`, `notifications`) match the source snapshot (allowing expected live-write differences).
3. `alembic check` (or `uv run alembic upgrade head`) against the scratch database reports no drift.
4. Image file count and a sample checksum match the source image directory; directory modes are `0700` and file modes `0600`.
5. Record the drill date, backup timestamp, operator, and result in the operations log. Then drop the scratch database and delete the decrypted temporary files (the restore script cleans its temp directory automatically).

`ALLOW_RESTORE_OVERWRITE=1` enables `pg_restore --clean --if-exists` for unusual recovery cases; it is not the normal drill path. `ALLOW_IMAGES_MERGE=1` allows extraction into a non-empty image directory; leave it unset during drills.

## Safety rules

- Back up before applying migrations or upgrading PostgreSQL.
- Verify the checksum before restore; investigate any mismatch instead of forcing restore.
- Never restore production data over a target containing newer data without an explicit incident decision and a fresh backup of that target.
- Restrict `BACKUP_DIR`, passphrase files, and logs to the operator account; do not echo connection URLs in shared logs.
- Rotate the backup passphrase by re-encrypting existing artifacts or starting a new key generation with retained older keys.

## Troubleshooting

- `pg_restore: error: could not execute query: ERROR: unrecognized configuration parameter "transaction_timeout"` — a newer client tool emitted a setting that PostgreSQL 16 does not support. Run the scripts with PostgreSQL 16 `pg_dump`/`pg_restore`/`psql` first in `PATH`.
- `restore: target database public schema is not empty` — create a fresh scratch database; do not reuse one from a previous drill unless you deliberately set `ALLOW_RESTORE_OVERWRITE=1`.
- `checksum mismatch` — the encrypted artifact or its `.sha256` sidecar changed in transit or storage. Do not force a restore; choose another copy and investigate.
- `BACKUP_ENCRYPTION_PASSPHRASE_FILE must not be accessible by group or others` — run `chmod 600` on the passphrase file; both scripts also reject missing or empty passphrase files.

## Last local verification

- **2026-12-21:** Local PostgreSQL 16.16 on macOS (Homebrew `postgresql@16` tools; the globally linked libpq 18 tools failed on `transaction_timeout` and are documented above).
  - Schema/image drill: encrypted custom-format dump from the migrated `repairquote_test` database (`0006_quotes`) and encrypted image archive from a sample `0700`/`0600` image directory were created with `0600` artifacts and checksums; restored into a fresh scratch database (restored `alembic_version = 0006_quotes`, 19 tables matched, runtime `repairquote_app` retained `SELECT`/`INSERT` on `quote_status_history` and had no `UPDATE`/`DELETE`) and an empty image directory (contents matched, directory modes `0700`, file modes `0600`).
  - Data drill: encrypted dump of the local development database at `0005_businesses` restored into a fresh scratch database with all 15 table row counts matching (103 total rows, including catalogue seeds, an account/session, a request, and an image row); `alembic upgrade head` on the restored scratch database then advanced it to `0006_quotes` with 19 tables and the history-table grants intact.
  - Refusal checks passed for a non-empty target database, tampered checksum, and group-readable passphrase file (all exited nonzero with clear messages).
  - No backup artifacts or credentials were written into the repository.
