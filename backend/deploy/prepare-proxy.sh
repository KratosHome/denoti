#!/usr/bin/env bash
# Initialize only the two named Caddy volumes before the first start.
set -euo pipefail
cd "$(dirname "$0")/.."
proxy=$(docker compose ps --quiet proxy)
if [[ -n $proxy ]]; then
  [[ $(docker inspect --format '{{.Config.User}}' "$proxy") == 10001:10001 ]] ||
    { echo 'Stop the existing proxy and API before migrating volume ownership.' >&2; exit 1; }
  exit 0
fi
docker compose run --rm --no-deps -T --user 0:0 --cap-add CHOWN --cap-add DAC_OVERRIDE \
  --entrypoint /bin/sh proxy -ec '
    links=$(find /data /config -type l -print)
    test -z "$links"
    chown -R 10001:10001 /data /config
  '
