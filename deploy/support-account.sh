#!/usr/bin/env bash
# Creates a verified club account with support on, with a password you type (docs/09-despliegue.md, "Cuenta de soporte").
# Usage, on the Pi with production running: ./support-account.sh <email> [organization name]
# An existing account keeps everything but gets the club profile and support. Shows it dry first, then asks.
set -euo pipefail
cd "$(dirname "$0")"

email="${1:?Usage: $0 <email> [organization name]}"
organization="${2:-}"

read -rsp "Password for $email (at least 10 characters, empty keeps the current one): " password
echo
if [[ -n "$password" ]]; then
  ((${#password} >= 10)) || { echo "At least 10 characters" >&2; exit 1; }
  # The superadmin's hasher uses the same Argon2 settings as every account.
  hash=$(printf '%s\n' "$password" | docker compose exec -T api java -jar /app/app.jar --superadmin-hash)
else
  hash=""
fi

apply() {
  { echo 'begin;'; cat support-account.sql; echo "$1;"; } |
    docker compose exec -T db sh -c \
      'psql -X -q -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d brackety -v email="$1" -v hash="$2" -v org="$3"' \
      sh "$email" "$hash" "$organization"
}

echo "Dry run (nothing is saved):"
apply rollback
read -rp "Type SUPPORT to apply it: " answer
[[ "$answer" == SUPPORT ]] || { echo "Nothing changed" >&2; exit 1; }
apply commit
echo "Done: sign in with $email. The app asks you to accept the terms the first time."
