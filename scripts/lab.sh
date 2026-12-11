#!/bin/sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
PROJECT="${PG_LAB_PROJECT:-pg-migration-lab}"

case "$PROJECT" in
  pg-migration-*) ;;
  *) printf '%s\n' 'PG_LAB_PROJECT must begin with pg-migration-' >&2; exit 2 ;;
esac

# Always name the Compose project and file so we never select a different stack.
dc() { docker compose --project-name "$PROJECT" --file "$ROOT/compose.yaml" "$@"; }
sql() { dc exec -T db psql -X --username=lab --dbname=lab --set=ON_ERROR_STOP=1 "$@"; }

case "${1:-}" in
  up) dc up -d --wait ;;
  status) dc ps ;;
  sql) shift; sql "$@" ;;
  migrate)
    shift
    if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
      printf 'Usage: %s migrate path/to/migration.sql\n' "$0" >&2
      exit 2
    fi
    sql < "$1"
    ;;
  down) dc down ;; # Preserve this project's data.
  reset)
    # Require the exact project as an explicit local reset confirmation.
    if [ "$#" -ne 2 ] || [ "$2" != "$PROJECT" ]; then
      printf 'This removes only the lab fixtures. To confirm: %s reset %s\n' "$0" "$PROJECT" >&2
      exit 2
    fi
    dc down --volumes
    ;;
  *) printf 'Usage: %s {up|status|sql|migrate|down|reset}\n' "$0" >&2; exit 2 ;;
esac
