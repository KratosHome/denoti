#!/bin/bash
# First activation on the existing VPS. No messages are sent by the probe.
set -euo pipefail
set +x
umask 077
cd /opt/denoti/backend
fail() { echo "SUPPORT_SETUP=failed ($1)" >&2; exit 1; }
[[ $EUID == 0 && $(pwd -P) == /opt/denoti/backend && $(stat -c %u:%a .) == 0:700 ]] || fail directory
exec 9>>/run/denoti-deploy.lock
flock -n 9 || fail busy
[[ ! -e /var/lib/denoti-release/pending.json ]] || fail pending_release
[[ ! -L deploy && -f .env && ! -L .env && $(stat -c %u:%a .env) == 0:600 ]] || fail deployment
[[ -z ${COMPOSE_FILE:-} ]] || fail compose_file
if grep -Eq '^[[:space:]]*(export[[:space:]]+)?COMPOSE_FILE[[:space:]]*=' .env; then fail compose_file; fi
for file in compose.override.{yaml,yml} docker-compose.override.{yaml,yml}; do
  [[ ! -e $file && ! -L $file ]] || fail existing_override
done
for file in .env.support deploy/compose.support.yaml deploy/support-receipts.sql; do
  [[ -f $file && ! -L $file && $(stat -c %u:%a "$file") == 0:600 ]] || fail permissions
done

# env_file passes every key to the API. Refuse unrelated settings, interpolation and duplicates.
python3 -IB - <<'PY' || fail credentials
import re
from pathlib import Path
lines = Path('.env.support').read_bytes().splitlines()
patterns = [rb'TELEGRAM_BOT_TOKEN=[0-9]+:[A-Za-z0-9_-]{30,64}',
            rb'TELEGRAM_BOT_CHAT_ID=(?:-?[1-9][0-9]{0,18}|@[A-Za-z0-9_]{5,32})']
if len(lines) != 2 or not all(any(re.fullmatch(p, line) for line in lines) for p in patterns):
    raise SystemExit(1)
PY

docker compose -f compose.yaml -f deploy/compose.support.yaml config --quiet >/dev/null 2>&1 || fail compose
api=$(docker compose ps -q api)
[[ $api =~ ^[0-9a-f]{64}$ ]] || fail container
image=$(docker inspect -f '{{.Image}}' "$api")
[[ $image =~ ^sha256:[0-9a-f]{64}$ && $image == "$(docker image inspect -f '{{.Id}}' denoti-api:latest)" ]] || fail image
docker compose exec -T api test -f /app/dist/src/support.js || fail version
docker compose exec -T --user postgres db sh -eu -c '
  export PGPASSWORD="$DENOTI_DB_PASSWORD" PGCONNECT_TIMEOUT=5
  exec psql -X -w -q -1 -v ON_ERROR_STOP=1 -h db -U denoti -d denoti -f -
' < deploy/support-receipts.sql || fail database

restart_api() {
  docker compose up --no-deps --no-build --pull never --force-recreate --wait --wait-timeout 100 api
}
override=$(mktemp .support-override.XXXXXXXX)
cleanup() {
  if [[ $? != 0 && compose.override.yaml -ef $override ]]; then
    rm -- compose.override.yaml
    restart_api || echo 'SUPPORT_ROLLBACK=failed' >&2
  fi
  rm -f -- "$override"
}
trap cleanup EXIT
cat deploy/compose.support.yaml > "$override"
ln -T "$override" compose.override.yaml || fail existing_override
restart_api || fail startup
docker compose exec -T api node --input-type=module - < deploy/check-api.mjs || fail api
docker compose exec -T api node --input-type=module - <<'JS' || fail status
import { randomUUID } from 'node:crypto';
const response = await fetch('http://127.0.0.1:8787/v1/support/messages/status', {
  method: 'POST', redirect: 'error', signal: AbortSignal.timeout(7000),
  headers: { 'content-type': 'application/json' }, body: JSON.stringify({ id: randomUUID() }),
});
if (response.status !== 202 || (await response.json()).status !== 'unknown') process.exit(1);
JS
echo 'SUPPORT_STATUS=pass'
