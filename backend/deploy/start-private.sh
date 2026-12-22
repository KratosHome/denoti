#!/usr/bin/env bash
# Deploy only the API to an existing PostgreSQL installation.
set -euo pipefail
cd "$(dirname "$0")/.."
fail() { echo "$*" >&2; exit 1; }
compose() { docker compose -f compose.yaml -f deploy/compose.private.yaml "$@"; }
inspect() { docker inspect --type container --format "$1" "$2"; }

[[ -s .env && ! -L .env ]] || fail 'Restore the existing server .env first.'
[[ -s deploy/check-api.mjs ]] || fail 'Missing API checks.'
proxy=$(docker compose -f compose.yaml ps --all --quiet proxy)
[[ -z "$proxy" ]] || fail 'Proxy already deployed. Refusing private deployment.'
services=$(compose config --services | LC_ALL=C sort)
[[ "$services" == $'api\ndb' ]] || fail 'Unexpected services in private configuration.'
bash deploy/check-db.sh >/dev/null
db=$(compose ps --quiet db)
[[ -n "$db" ]] || fail 'No running database.'
network_id='{{range .NetworkSettings.Networks}}{{.NetworkID}}{{end}}'
network=$(inspect "$network_id" "$db")
[[ -n "$network" ]] || fail 'Missing database network.'

compose build api >&2
compose up --no-deps --no-build --wait --wait-timeout 120 api >&2
api=$(compose ps --quiet api)
[[ -n "$api" && $(inspect '{{.State.Health.Status}}' "$api") == healthy ]] || fail 'API is unhealthy.'
[[ $(inspect '{{.HostConfig.ReadonlyRootfs}}' "$api") == true ]] || fail 'Writable API filesystem.'
[[ $(inspect "$network_id" "$api") == "$network" ]] || fail 'Unexpected API network.'
ports=$(docker port "$api")
[[ -z "$ports" ]] || fail 'Unexpected published API port.'
[[ $(compose ps --quiet db) == "$db" ]] || fail 'Database container changed.'
bash deploy/check-db.sh >/dev/null
compose exec -T api node --input-type=module < deploy/check-api.mjs
echo 'API_NETWORK=internal'
echo 'API_PUBLISHED_PORTS=none'
echo 'API_ROOTFS=read-only'
echo 'DB_CONTAINER=unchanged'
