#!/usr/bin/env bash
# Creates an encrypted PostgreSQL custom-format dump and optional encrypted
# private-image archive. Secrets and dumps stay outside the repository.
#
# Required environment:
#   BACKUP_DATABASE_URL
#     postgresql:// or postgresql+psycopg:// URL for a role allowed to read the
#     database (or a libpq service name).
#   BACKUP_DIR
#     Private output directory outside the repository (created with 0700).
#   BACKUP_ENCRYPTION_PASSPHRASE_FILE
#     Absolute path to a 0600 file whose first line is the backup passphrase.
#
# Optional environment:
#   BACKUP_IMAGES_DIR
#     Private image storage directory to archive when set.
#   BACKUP_LABEL
#     Prefix for artifact names (default: repairquote).
#
# Requires: pg_dump, openssl, tar, and sha256sum or shasum.
set -euo pipefail

die() {
  printf 'backup: %s\n' "$1" >&2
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

write_checksum() {
  local file="$1"
  local tmp="${file}.sha256.tmp"
  printf '%s  %s\n' "$(compute_sha256 "$file")" "$(basename "$file")" >"$tmp"
  mv "$tmp" "${file}.sha256"
}

[ -n "${BACKUP_DATABASE_URL:-}" ] || die "BACKUP_DATABASE_URL is required"
[ -n "${BACKUP_DIR:-}" ] || die "BACKUP_DIR is required"
[ -n "${BACKUP_ENCRYPTION_PASSPHRASE_FILE:-}" ] || die "BACKUP_ENCRYPTION_PASSPHRASE_FILE is required"

passphrase_file="$BACKUP_ENCRYPTION_PASSPHRASE_FILE"
[ -f "$passphrase_file" ] && [ -r "$passphrase_file" ] && [ -s "$passphrase_file" ] ||
  die "BACKUP_ENCRYPTION_PASSPHRASE_FILE must be a readable, non-empty regular file"
passphrase_mode="$(file_mode "$passphrase_file")"
if ((8#$passphrase_mode & 8#077)); then
  die "BACKUP_ENCRYPTION_PASSPHRASE_FILE must not be accessible by group or others (expected 0600)"
fi

label="${BACKUP_LABEL:-repairquote}"
[[ "$label" =~ ^[A-Za-z0-9._-]+$ ]] || die "BACKUP_LABEL may contain only letters, digits, '.', '_' and '-'"

database_url="$(printf '%s' "$BACKUP_DATABASE_URL" | sed -E 's#^postgresql\+psycopg://#postgresql://#')"
case "$database_url" in
  postgresql://*) ;;
  *) die "BACKUP_DATABASE_URL must start with postgresql:// or postgresql+psycopg://" ;;
esac

require_command pg_dump
require_command openssl
require_command tar
command -v sha256sum >/dev/null 2>&1 || require_command shasum

umask 077
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

workdir="$(mktemp -d "${TMPDIR:-/tmp}/repairquote-backup.XXXXXX")"
db_tmp=""
images_tmp=""
cleanup() {
  rm -rf "$workdir"
  [ -z "$db_tmp" ] || rm -f "$db_tmp"
  [ -z "$images_tmp" ] || rm -f "$images_tmp"
}
trap cleanup EXIT

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
db_encrypted="${BACKUP_DIR}/${label}-db-${stamp}.dump.enc"
db_tmp="${BACKUP_DIR}/.${label}-db-${stamp}.dump.enc.tmp"

printf 'Dumping database...\n'
pg_dump --format=custom --no-password --dbname="$database_url" --file="$workdir/db.dump"
openssl enc -aes-256-cbc -salt -pbkdf2 -iter 200000 \
  -in "$workdir/db.dump" -out "$db_tmp" -pass "file:$passphrase_file"
mv "$db_tmp" "$db_encrypted"
db_tmp=""
write_checksum "$db_encrypted"
rm -f "$workdir/db.dump"
printf 'Database backup: %s\n' "$db_encrypted"

images_encrypted=""
if [ -n "${BACKUP_IMAGES_DIR:-}" ]; then
  [ -d "$BACKUP_IMAGES_DIR" ] || die "BACKUP_IMAGES_DIR does not exist or is not a directory"
  images_dir="$(cd "$BACKUP_IMAGES_DIR" && pwd -P)"
  images_encrypted="${BACKUP_DIR}/${label}-images-${stamp}.tar.gz.enc"
  images_tmp="${BACKUP_DIR}/.${label}-images-${stamp}.tar.gz.enc.tmp"
  printf 'Archiving private images...\n'
  tar -C "$images_dir" -czf "$workdir/images.tar.gz" .
  openssl enc -aes-256-cbc -salt -pbkdf2 -iter 200000 \
    -in "$workdir/images.tar.gz" -out "$images_tmp" -pass "file:$passphrase_file"
  mv "$images_tmp" "$images_encrypted"
  images_tmp=""
  write_checksum "$images_encrypted"
  rm -f "$workdir/images.tar.gz"
  printf 'Image backup: %s\n' "$images_encrypted"
fi

printf 'Backup completed. Move the encrypted artifacts and checksums to access-controlled off-host storage.\n'
