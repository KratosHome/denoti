#!/bin/bash
# Bootstrap from a private, administrator-verified staging directory.
set -Eeuo pipefail
umask 077
trap 'echo "FAILED=installer:$LINENO" >&2' ERR
sha=${1:?expected main commit}
bin=/opt/denoti/release
state=/var/lib/denoti-release
app=/opt/denoti/backend
[[ $EUID == 0 && $sha =~ ^[0-9a-f]{40}$ && $(stat -c %u:%a .) == 0:700 ]]
[[ -f /etc/denoti-monitor/host && -f "$app/deploy/check-api.mjs" && -f "$app/deploy/check-https.sh" ]]
systemctl is-active --quiet denoti-monitor.timer
systemctl is-active --quiet denoti-backup.timer
for dir in "$bin" "$state"; do
  [[ ! -L $dir ]]
  if [[ -e $dir ]]; then
    [[ -f $dir/.managed && $(stat -c %u:%a "$dir") == 0:700 ]]
  fi
done
for unit in denoti-release.service denoti-release.timer; do
  file=/etc/systemd/system/$unit
  [[ ! -L $file ]]
  if [[ -e $file ]]; then cmp -s "$unit" "$file"; fi
done
systemd-analyze verify "$PWD/denoti-release.service" "$PWD/denoti-release.timer"
exec 9>/run/denoti-deploy.lock
flock -n 9
install -d -m 700 "$bin" "$state"
touch "$bin/.managed" "$state/.managed"
for file in release.py release_{gate,source,transition,trial}.py denoti-release.yml; do
  [[ -f $file && ! -L $file ]]
  install -m 600 "$file" "$bin/$file.new"
  mv -fT "$bin/$file.new" "$bin/$file"
done
install -m 644 denoti-release.service denoti-release.timer /etc/systemd/system/
systemctl daemon-reload
flock -u 9
export HOME="$state" DOCKER_CONFIG="$state/.docker"
# Run with the exact first SHA. No timer promotion until the first drill is green.
if ! /usr/bin/python3 -IB "$bin/release.py" --first "$sha"; then
  if [[ -f $state/pending.json ]]; then
    systemctl start denoti-release.service || true
  fi
  exit 1
fi
/usr/bin/python3 -IB - "$state/state.json" "$sha" <<'PY'
import json, subprocess, sys
from pathlib import Path
state = json.loads(Path(sys.argv[1]).read_bytes())
if state['revision'] != sys.argv[2] or state['image'] == state['previous']:
    sys.exit(1)
for tag, field in [('denoti-api:latest', 'image'), ('denoti-release:previous', 'previous')]:
    image = subprocess.check_output(['docker', 'image', 'inspect', '--format={{.Id}}', tag])
    if image.decode().strip() != state[field]:
        sys.exit(1)
PY
systemctl enable --now denoti-release.timer
systemctl is-active --quiet denoti-release.timer
systemctl is-enabled --quiet denoti-release.timer
systemctl start denoti-release.service
[[ $(systemctl show -p Result --value denoti-release.service) == success ]]
[[ -n $(systemctl show -p NextElapseUSecMonotonic --value denoti-release.timer) ]]
echo 'TIMER=pass'
echo 'PREVIOUS_IMAGE=pass'
