#!/usr/bin/env bash
# Offline contract test for the macOS and Ubuntu HTTPS probe.
set -euo pipefail
tmp=$(mktemp -d "${TMPDIR:-/tmp}/denoti-test-https.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/bin"
cat > "$tmp/bin/curl" <<'MOCK'
#!/bin/bash
set -eu
[[ $1 == -q && $2 == --noproxy && $3 == '*' ]]
shift 3
resolved=0
upgrade=0
while (( $# > 1 )); do
  case "$1" in
    --output) body=$2 ;;
    --dump-header) headers=$2 ;;
    --resolve)
      [[ $2 == 'sync.example.org:80:127.0.0.1' || $2 == 'sync.example.org:443:127.0.0.1' ]]
      resolved=$((resolved + 1)) ;;
    --http1.1) upgrade=$((upgrade + 1)); shift; continue ;;
    --header)
      case "$2" in
        'Connection: Upgrade'|'Upgrade: websocket'|'Sec-WebSocket-Version: 13'|'Sec-WebSocket-Key: '*==) upgrade=$((upgrade + 1)) ;;
        *) exit 42 ;;
      esac ;;
    --silent) shift; continue ;;
    --write-out|--connect-timeout|--max-time|--max-filesize) ;;
    *) exit 43 ;;
  esac
  shift 2
done
[[ $resolved == "$RESOLVE" ]]
echo 'SECRET' > "$body"
printf 'Cache-Control: no-store\r\n' > "$headers"
case "$1" in
  http://sync.example.org/healthz)
    location=https://sync.example.org/healthz
    if [[ $MODE == redirect ]]; then location=https://other.example.org/healthz; fi
    printf 'location: %s\r\n' "$location" > "$headers"
    echo 308 ;;
  https://sync.example.org/healthz)
    if [[ $MODE == tls ]]; then echo SECRET >&2; exit 60; fi
    if [[ $MODE != health ]]; then echo '{"status":"ok"}' > "$body"; fi
    echo 200 ;;
  https://sync.example.org/v1/auth/providers)
    case "$MODE" in
      empty) echo '{"providers":[]}' > "$body" ;;
      invalid) echo '{"providers":["SECRET"]}' > "$body" ;;
      duplicate) echo '{"providers":["google","google"]}' > "$body" ;;
      *) echo '{"providers":["google","apple","microsoft"]}' > "$body" ;;
    esac
    echo 200 ;;
  https://sync.example.org/v1/me)
    if [[ $MODE == cache ]]; then : > "$headers"; fi
    if [[ $MODE == me ]]; then echo 200; else echo 401; fi ;;
  https://sync.example.org/v2/sync)
    [[ $upgrade == 5 ]]
    if [[ $MODE == ws ]]; then echo 101; else echo 401; fi ;;
  *) exit 44 ;;
esac
MOCK
chmod +x "$tmp/bin/curl"
script=$(dirname "$0")/../deploy/check-https.sh
run() {
  local status=0 expected=$1
  shift
  env PATH="$tmp/bin:/usr/bin:/bin" MODE="$1" RESOLVE="$2" /bin/bash "$script" "${@:3}" >"$tmp/out" 2>"$tmp/err" || status=$?
  [[ $status == "$expected" ]] || { echo "Failed case: $1" >&2; cat "$tmp/err" >&2; exit 1; }
  if grep -q SECRET "$tmp/out" "$tmp/err"; then exit 1; fi
  if [[ $expected != 0 ]]; then [[ ! -s "$tmp/out" ]]; fi
}
for scenario in redirect tls health invalid duplicate me cache ws; do
  run 1 "$scenario" 0 sync.example.org
done
run 2 invalid 0 'sync.example.org/other'
run 2 invalid 0 sync.example.org --insecure
run 0 empty 0 sync.example.org
grep -Fxq AUTH_PROVIDERS=0 "$tmp/out"
run 0 all 2 sync.example.org --loopback
[[ $(<"$tmp/out") == $'HTTP_REDIRECT=308\nTLS=verified\nHEALTHZ=200\nAUTH_PROVIDERS=3\nME_ANON=401\nWSS_ANON=401' ]]
echo 'HTTPS deployment checks passed.'
