#!/usr/bin/env bash
# Run offline with bash backend/test/deploy_start.sh.
set -euo pipefail
trap 'echo "Deployment check failed at line $LINENO" >&2' ERR
tmp=$(mktemp -d "${TMPDIR:-/tmp}/denoti-start.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/deploy"
cp "$(dirname "$0")/../deploy/"{start,prepare-proxy}.sh "$tmp/deploy/"
cd "$tmp"

cat > bin/docker <<'SH'
#!/bin/bash
if [[ "$1 $2" == 'volume ls' ]]; then
  [[ ! -e offline ]] || exit 42
  cat volumes
else
  echo "$*" >> calls
fi
SH
cat > bin/openssl <<'SH'
#!/bin/bash
[[ "$*" == 'rand -hex 32' ]] || exit 1
echo generated >> random
printf '%064x\n' "$(wc -l < random)"
SH
cat > bin/curl <<'SH'
#!/bin/bash
echo "curl ${!#}" >> calls
SH
chmod +x bin/*

run() {
  local expected=$1 status=0
  shift
  : > calls
  env -i PATH="$PWD/bin:/usr/bin:/bin" /bin/bash deploy/start.sh "$@" > output 2>&1 || status=$?
  [[ $status == "$expected" ]]
  if grep -Eq 'PASSWORD=|[0-9a-f]{64}' output calls; then
    echo 'A generated credential was exposed' >&2
    exit 1
  fi
}

echo denoti_db-data > volumes
run 1 --db-only sync.example.org
[[ ! -e .env && ! -e random && ! -s calls ]]
touch offline
run 42 --db-only sync.example.org
[[ ! -e .env && ! -e random && ! -s calls ]]
rm offline

echo unrelated_db-data > volumes
run 0 --db-only sync.example.org
grep -Fxq "POSTGRES_PASSWORD=$(printf '%064x' 1)" .env
grep -Fxq "DENOTI_DB_PASSWORD=$(printf '%064x' 2)" .env
[[ $(ls -ld .env) == -rw-------* ]]
[[ $(wc -l < calls) -eq 2 ]]
grep -Fxq 'compose config --quiet' calls
grep -Eq '^compose up --no-deps --no-build --wait --wait-timeout [0-9]+ db$' calls
cp .env original
cp calls initial

echo denoti_db-data > volumes
run 0 --db-only
cmp initial calls
cmp original .env
run 1 --db-only other.example.org
[[ ! -s calls ]]
cmp original .env

run 0 sync.example.org
grep -Fq 'compose run --rm --no-deps -T --user 0:0 --cap-add CHOWN --cap-add DAC_OVERRIDE --entrypoint /bin/sh proxy' calls
grep -q '^compose up --build --wait ' calls
grep -Fxq 'curl https://sync.example.org/healthz' calls
grep -Fxq 'curl https://sync.example.org/v1/auth/providers' calls
cmp original .env
[[ $(wc -l < random) -eq 2 ]]
echo 'Deployment start checks passed.'
