#!/usr/bin/env bash
# Prepares PostgreSQL inside the WSL distro "postgres-host". Called by run.ps1 as root.
# Usage: run.sh [--reset]   (--reset drops tutorial_db and creates it again)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

read_env() { sed -n "s/^$1=//p" "$repo/.env" | tr -d '\r' | head -n 1; }
DB_PASSWORD="$(read_env DB_PASSWORD)"
DEMO_PASSWORD="$(read_env DEMO_PASSWORD)"
if [ -z "$DB_PASSWORD" ] || [ -z "$DEMO_PASSWORD" ]; then
    echo "DB_PASSWORD and DEMO_PASSWORD must be set in $repo/.env" >&2
    exit 1
fi
export DB_PASSWORD DEMO_PASSWORD

if ! command -v pg_ctlcluster > /dev/null; then
    echo "Installing PostgreSQL ..."
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postgresql > /dev/null
fi
systemctl start postgresql

cd /
as_postgres() { runuser -u postgres -- "$@"; }
for _ in $(seq 30); do as_postgres pg_isready -q && break; sleep 1; done
as_postgres pg_isready

exists="$(as_postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname = 'tutorial_db'")"
if [ "$exists" != "1" ] || [ "${1:-}" = "--reset" ]; then
    echo "Creating tutorial_db ..."
    as_postgres psql -q < "$repo/01_setup-data.sql"
    as_postgres psql -q < "$repo/02_setup-security.sql"
fi
