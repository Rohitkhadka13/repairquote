#!/usr/bin/env bash
# Restores an encrypted backup produced by backup.sh into a fresh/scratch
# PostgreSQL database and optional private-image directory. Refuses to overwrite
# a database that already contains public-schema objects unless explicitly told.
#
# Required environment:
#   BACKUP_FILE
#     Encrypted database dump (*.dump.enc). Its .sha256 sidecar is verified when
#     present.
#   BACKUP_ENCRYPTION_PASSPHRASE_FILE
#     Absolute path to the matching 0600 passphrase file.
#   RESTORE_DATABASE_URL
#     postgresql:// or postgresql+psycopg:// URL for the restore target database.
#
# Optional environment:
#   BACKUP_IMAGES_FILE, RESTORE_IMAGES_DIR
#     Both must be set to restore an encrypted image archive into an empty/new
#     directory (or an existing directory when ALLOW_IMAGES_MERGE=1).
#   ALLOW_RESTORE_OVERWRITE=1
#     Allow pg_restore to clean matching objects in a non-empty target database.
#
# Requires: pg_restore, psql, openssl, tar, and sha256sum or shasum.
set -euo pipefail

die() {
  printf 'restore: %s\n' "$1" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

file_mode() {
  if stat -c '%a' "$1" >/dev/null 2>&1; then
    stat -c '%a' "$1"
  else
    stat -f '%Lp' "$1"
  fi
}

compute_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

verify_checksum() {
  local file="$1"
  local sidecar="${file}.sha256"
  [ -f "$file" ] && [ -r "$file" ] || die "backup file is not readable: $(basename "$file")"
  [ -f "$sidecar" ] || return 0
  local expected actual
  expected="$(awk 'NR == 1 {print $1}' "$sidecar")"
  actual="$(compute_sha256 "$file")"
  [ -n "$expected" ] && [ "$expected" = "$actual" ] ||
    die "checksum mismatch for $(basename "$file")"
  printf 'Checksum verified: %s\n' "$(basename "$file")"
}

[ -n "${BACKUP_FILE:-}" ] || die "BACKUP_FILE is required"
[ -n "${BACKUP_ENCRYPTION_PASSPHRASE_FILE:-}" ] || die "BACKUP_ENCRYPTION_PASSPHRASE_FILE is required"
[ -n "${RESTORE_DATABASE_URL:-}" ] || die "RESTORE_DATABASE_URL is required"

passphrase_file="$BACKUP_ENCRYPTION_PASSPHRASE_FILE"
[ -f "$passphrase_file" ] && [ -r "$passphrase_file" ] && [ -s "$passphrase_file" ] ||
  die "BACKUP_ENCRYPTION_PASSPHRASE_FILE must be a readable, non-empty regular file"
passphrase_mode="$(file_mode "$passphrase_file")"
if ((8#$passphrase_mode & 8#077)); then
  die "BACKUP_ENCRYPTION_PASSPHRASE_FILE must not be accessible by group or others (expected 0600)"
fi

database_url="$(printf '%s' "$RESTORE_DATABASE_URL" | sed -E 's#^postgresql\+psycopg://#postgresql://#')"
case "$database_url" in
  postgresql://*) ;;
  *) die "RESTORE_DATABASE_URL must start with postgresql:// or postgresql+psycopg://" ;;
esac

if [ -n "${BACKUP_IMAGES_FILE:-}" ] || [ -n "${RESTORE_IMAGES_DIR:-}" ]; then
  [ -n "${BACKUP_IMAGES_FILE:-}" ] && [ -n "${RESTORE_IMAGES_DIR:-}" ] ||
    die "set both BACKUP_IMAGES_FILE and RESTORE_IMAGES_DIR to restore images"
fi

require_command pg_restore
require_command psql
require_command openssl
require_command tar
command -v sha256sum >/dev/null 2>&1 || require_command shasum

verify_checksum "$BACKUP_FILE"
if [ -n "${BACKUP_IMAGES_FILE:-}" ]; then
  verify_checksum "$BACKUP_IMAGES_FILE"
fi

existing_objects="$(psql -X -q -A -t -v ON_ERROR_STOP=1 --no-password --dbname="$database_url" \
  -c "SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname = 'public' AND c.relkind IN ('r','p','S','v','m','f')" 2>/dev/null || true)"
[ -n "$existing_objects" ] || die "cannot connect to RESTORE_DATABASE_URL (check credentials and that the scratch database exists)"
if [ "${existing_objects:-0}" != "0" ] && [ "${ALLOW_RESTORE_OVERWRITE:-0}" != "1" ]; then
  die "target database public schema is not empty; create a fresh scratch database or set ALLOW_RESTORE_OVERWRITE=1"
fi

umask 077
workdir="$(mktemp -d "${TMPDIR:-/tmp}/repairquote-restore.XXXXXX")"
cleanup() {
  rm -rf "$workdir"
}
trap cleanup EXIT

openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 \
  -in "$BACKUP_FILE" -out "$workdir/db.dump" -pass "file:$passphrase_file"

restore_args=(--no-password --exit-on-error --single-transaction --dbname="$database_url")
if [ "${ALLOW_RESTORE_OVERWRITE:-0}" = "1" ]; then
  restore_args+=(--clean --if-exists)
fi
printf 'Restoring database...\n'
pg_restore "${restore_args[@]}" "$workdir/db.dump"

schema_version="$(psql -X -q -A -t --no-password --dbname="$database_url" \
  -c "SELECT version_num FROM alembic_version LIMIT 1" 2>/dev/null || true)"
if [ -n "$schema_version" ]; then
  printf 'Restored schema revision: %s\n' "$schema_version"
fi
printf 'Database restore completed.\n'

if [ -n "${BACKUP_IMAGES_FILE:-}" ]; then
  images_target="$RESTORE_IMAGES_DIR"
  if [ -e "$images_target" ] && [ ! -d "$images_target" ]; then
    die "RESTORE_IMAGES_DIR exists and is not a directory"
  fi
  if [ -d "$images_target" ] && [ -n "$(find "$images_target" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    if [ "${ALLOW_IMAGES_MERGE:-0}" != "1" ]; then
      die "RESTORE_IMAGES_DIR is not empty; choose an empty/new directory or set ALLOW_IMAGES_MERGE=1"
    fi
  fi
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 \
    -in "$BACKUP_IMAGES_FILE" -out "$workdir/images.tar.gz" -pass "file:$passphrase_file"
  mkdir -p "$images_target"
  chmod 700 "$images_target"
  tar -xzf "$workdir/images.tar.gz" -C "$images_target"
  find "$images_target" -type d -exec chmod 700 {} +
  find "$images_target" -type f -exec chmod 600 {} +
  printf 'Private-image restore completed: %s\n' "$images_target"
fi

printf 'Restore completed.\n'
