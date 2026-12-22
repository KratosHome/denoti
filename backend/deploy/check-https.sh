#!/usr/bin/env bash
# Verify the public API without credentials. Loopback retains DNS name and TLS checks.
set -euo pipefail
export LC_ALL=C
umask 077
host=${1:-}
dns='^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$'
if [[ $# -lt 1 || $# -gt 2 || ( $# == 2 && ${2:-} != --loopback ) ||
      ${#host} -gt 253 || ! "$host" =~ $dns ]]; then
  echo 'Usage: bash deploy/check-https.sh hostname [--loopback]' >&2
  exit 2
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/denoti-https.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
options=(--noproxy '*' --silent --connect-timeout 5 --max-time 12 --max-filesize 16384
  --output "$tmp/body" --dump-header "$tmp/headers" --write-out '%{http_code}')
if [[ ${2:-} == --loopback ]]; then
  options+=(--resolve "$host:80:127.0.0.1" --resolve "$host:443:127.0.0.1")
fi

fail() { echo "HTTPS check failed at $step" >&2; exit 1; }
header() {
  awk -v key="$1:" 'tolower($1) == key {
    sub(/^[^:]*:[ \t]*/, ""); sub(/[ \t\r]+$/, ""); print
  }' "$tmp/headers"
}
request() {
  local expected=$1 url=$2 status
  shift 2
  step=$url
  status=$(curl -q "${options[@]}" "$@" "$url" 2>/dev/null) || fail
  [[ $status == "$expected" ]] || fail
  if [[ $url == https://* ]]; then
    [[ $(header cache-control) == no-store ]] || fail
  fi
}

base=https://$host
request 308 "http://$host/healthz"
[[ $(header location) == "$base/healthz" ]] || fail
request 200 "$base/healthz"
[[ $(<"$tmp/body") == '{"status":"ok"}' ]] || fail
request 200 "$base/v1/auth/providers"
providers=$(<"$tmp/body")
pattern='^\{"providers":\[("(apple|google|microsoft)"(,"(apple|google|microsoft)"){0,2})?\]\}$'
[[ $providers =~ $pattern ]] || fail
count=0
for provider in apple google microsoft; do
  if [[ $providers == *"$provider"* ]]; then
    [[ $providers != *"$provider"*"$provider"* ]] || fail
    count=$((count + 1))
  fi
done
request 401 "$base/v1/me"
request 401 "$base/v2/sync" --http1.1 --header 'Connection: Upgrade' --header 'Upgrade: websocket' \
  --header 'Sec-WebSocket-Version: 13' --header "Sec-WebSocket-Key: $(openssl rand -base64 16)"
printf '%s\n' HTTP_REDIRECT=308 TLS=verified HEALTHZ=200 "AUTH_PROVIDERS=$count" ME_ANON=401 WSS_ANON=401
