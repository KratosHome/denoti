#!/usr/bin/env bash
# Run offline with bash backend/test/deploy_private.sh.
set -euo pipefail
trap 'echo "Private deployment check failed at line $LINENO" >&2' ERR
tmp=$(mktemp -d "${TMPDIR:-/tmp}/denoti-private.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/deploy"
cp "$(dirname "$0")/../deploy/start-private.sh" "$tmp/deploy/"
cd "$tmp"
echo 'echo check-db >> calls' > deploy/check-db.sh
echo 'api probe' > deploy/check-api.mjs
cat > bin/docker <<'SH'
#!/bin/bash
set -eu
case "$*" in
  'compose -f compose.yaml ps --all --quiet proxy') if [[ $MODE == proxy ]]; then echo public; fi; exit 0 ;;
  'compose -f compose.yaml -f deploy/compose.private.yaml '*) shift 5 ;;
  'inspect '*|'port '*) ;;
  *) touch unexpected; exit 9 ;;
esac
echo "$*" >> calls
case "$*" in
  'config --services')
    printf 'db\napi\n'
    if [[ $MODE == extra ]]; then echo proxy; fi ;;
  'ps --quiet db')
    if [[ $MODE == changed && -e started ]]; then echo other; else echo database; fi ;;
  'ps --quiet api') echo application ;;
  'inspect --type container --format '*'.NetworkID'*) echo internal ;;
  'inspect --type container --format '*'.State.Health.Status'*' application') echo healthy ;;
  'inspect --type container --format '*'.HostConfig.ReadonlyRootfs'*' application') echo true ;;
  'port application') if [[ $MODE == public ]]; then echo '8787/tcp'; fi ;;
  'build api') ;;
  'up --no-deps --no-build --wait --wait-timeout 120 api') touch started ;;
  'exec -T api node --input-type=module')
    cmp - deploy/check-api.mjs
    [[ $MODE != fail ]] || exit 42 ;;
  *) touch unexpected; exit 9 ;;
esac
SH
chmod +x bin/docker

run() {
  local status=0
  rm -f started
  : > calls
  env -i PATH="$PWD/bin:/usr/bin:/bin" MODE="$1" /bin/bash deploy/start-private.sh > output 2>&1 || status=$?
  [[ $status == "$2" && ! -e unexpected ]] || { cat calls output >&2; exit 1; }
  if grep -q fake-secret calls output; then exit 1; fi
}

run missing 1
[[ ! -e .env && ! -s calls ]]
echo DENOTI_DB_PASSWORD=fake-secret > original
ln -s original .env
run symlink 1
[[ ! -s calls ]]
rm .env
cp original .env
for mode in proxy extra; do
  run "$mode" 1
  if grep -Eq '^(build|up) ' calls; then exit 1; fi
done
for mode in public changed; do
  run "$mode" 1
  if grep -q '^exec ' calls; then exit 1; fi
done
run fail 42
grep -Fxq 'exec -T api node --input-type=module' calls
run success 0
steps=$(awk '/^(build|up|check-db|exec)( |$)/ {print $1}' calls)
[[ "$steps" == $'check-db\nbuild\nup\ncheck-db\nexec' ]]
cmp original .env
echo 'Private deployment checks passed.'
