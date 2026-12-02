#!/usr/bin/env bash
# Encrypted database dump, run hourly by cron (see docs/09-despliegue-backups.md): each run replaces the day's copy.
# Keeps 14 daily and 8 weekly (Sunday) copies, and uploads them to BACKUP_REMOTE (rclone) when set. Only the age
# public key lives on the server: whoever gets the server, or the remote, cannot read the backups.
set -euo pipefail
cd "$(dirname "$0")"

# Same reading rules as compose: last occurrence wins, CRLF and surrounding quotes are ignored.
env_value() { grep -E "^$1=" .env | tail -1 | cut -d= -f2- | tr -d '\r' | sed -E "s/^\"(.*)\"$/\1/; s/^'(.*)'$/\1/" || true; }
dir="${BACKUP_DIR:-$(env_value BACKUP_DIR)}"
recipient="${BACKUP_AGE_RECIPIENT:-$(env_value BACKUP_AGE_RECIPIENT)}"
remote="${BACKUP_REMOTE:-$(env_value BACKUP_REMOTE)}"
[[ -n "$dir" && -n "$recipient" ]] || { echo "Set BACKUP_DIR and BACKUP_AGE_RECIPIENT in deploy/.env" >&2; exit 1; }

mkdir -p "$dir/daily" "$dir/weekly"
file="$dir/daily/brackety-$(date +%F).dump.age"
tmp="$file.partial"
trap 'rm -f "$tmp"' EXIT

docker compose exec -T db sh -c 'pg_dump -U "$POSTGRES_USER" -d brackety --format=custom' | age -r "$recipient" -o "$tmp"
mv "$tmp" "$file"
[[ "$(date +%u)" == 7 ]] && cp "$file" "$dir/weekly/"

prune() { find "$1" -name 'brackety-*.dump.age' | sort -r | tail -n "+$(($2 + 1))" | xargs -r rm --; }
prune "$dir/daily" 14
prune "$dir/weekly" 8

echo "Backup OK: $file ($(du -h "$file" | cut -f1))"

[[ -n "$remote" ]] || exit 0
# copy, never sync: a new, empty card must not wipe the copies kept outside.
rclone copy "$dir" "$remote" || { echo "Upload to $remote failed: this backup is only in $dir" >&2; exit 1; }
# The same horizon as the weekly copies here.
rclone delete --min-age 8w "$remote" || echo "Pruning old copies in $remote failed; the upload is done" >&2
echo "Uploaded to $remote"
