#!/usr/bin/env bash
# Run on the VPS from a private directory containing only the server sources.
set -euo pipefail
cd "$(dirname "$0")/.."

db_only=false
if [[ ${1:-} == --db-only ]]; then
  db_only=true
  shift
fi
[[ $# -le 1 && ${1:-} != -* ]] ||
  { echo 'Usage: bash deploy/start.sh [--db-only] [hostname]' >&2; exit 2; }

[[ ! -L .env ]] || { echo 'Refusing a symlink for .env.' >&2; exit 1; }
if [[ ! -f .env ]]; then
  host=${1:-}
  [[ ${#host} -le 253 && "$host" =~ ^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$ ]] ||
    { echo "Supply the public DNS name of this server." >&2; exit 1; }
  existing=$(docker volume ls --format '{{.Name}}')
  if grep -Fxq denoti_db-data <<< "$existing"; then
    echo "Existing database detected. Restore its .env before continuing." >&2
    exit 1
  fi
  umask 077
  tmp=$(mktemp .env.XXXXXXXX)
  trap 'rm -f "$tmp"' EXIT
  {
    echo "DENOTI_HOST=$host"
    printf 'POSTGRES_PASSWORD='
    openssl rand -hex 32
    printf 'DENOTI_DB_PASSWORD='
    openssl rand -hex 32
  } > "$tmp"
  ln "$tmp" .env
fi

chmod 600 .env
host=$(sed -n 's/^DENOTI_HOST=//p' .env)
if [[ -z "$host" || ( -n "${1:-}" && "$1" != "$host" ) ]]; then
  echo 'Hostname differs from the existing configuration. Check .env.' >&2
  exit 1
fi
docker compose config --quiet
if [[ $db_only == true ]]; then
  docker compose up --no-deps --no-build --wait --wait-timeout 180 db
  exit 0
fi
bash deploy/prepare-proxy.sh
docker compose up --build --wait --wait-timeout 120
docker compose ps
curl --retry 8 --retry-delay 3 --retry-all-errors --max-time 10 --fail --silent --show-error "https://$host/healthz"
echo
curl --max-time 10 --fail --silent --show-error "https://$host/v1/auth/providers"
echo
