#!/bin/bash
# Run as root only from a verified, private staging directory on the Denoti VPS.
set -Eeuo pipefail
umask 077
trap 'echo "ALERTS_INSTALL_FAILED=$LINENO" >&2' ERR
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
dest=/opt/denoti/alerts
state=/var/lib/denoti-alerts
unit=denoti-alerts
[[ $EUID == 0 && $(stat -c %u:%a .) == 0:700 && $(stat -c %u:%a /opt/denoti) == 0:700 ]]
[[ -f /opt/denoti/monitor/.managed && -f /opt/denoti/release/.managed ]]
[[ $(stat -c %u:%a /etc/denoti-monitor/telegram.json) == 0:600 ]]
systemctl is-active --quiet denoti-monitor.timer
for dir in "$dest" "$state"; do
  [[ ! -L $dir ]]
  if [[ -e $dir ]]; then
    [[ -f $dir/.managed && $(stat -c %u:%a "$dir") == 0:700 ]]
  fi
done
for file in "$unit.service" "$unit.timer"; do
  path=/etc/systemd/system/$file
  [[ ! -L $path ]]
  if [[ -e $path ]]; then
    [[ -f $dest/.managed && -f $path ]]
    cmp -s "$file" "$path"
  fi
done
# Validate dependencies without changing the active health or deployment services.
python3 -IB - <<'PY'
import sys, time
sys.path[:0] = ['.', '/opt/denoti/monitor', '/opt/denoti/release']
import alerts, alerts_daily as daily, monitor_checks, monitor_telegram, release_gate
monitor_telegram.load()
daily._kyiv(time.time())
assert callable(monitor_checks._query) and callable(release_gate._get)
assert callable(alerts.monitor.write_json)
PY
install -d -m 700 "$dest" "$state"
touch "$dest/.managed" "$state/.managed"
exec 8>"$state/.lock"
flock -w 160 8
for file in alerts_ci.py alerts_daily.py alerts_deploy.py alerts.py; do
  install -m 600 "$file" "$dest/$file.new"
  mv -fT "$dest/$file.new" "$dest/$file"
done
systemd-analyze verify "$PWD/$unit.service" "$PWD/$unit.timer"
install -m 644 "$unit.service" "$unit.timer" /etc/systemd/system/
flock -u 8
systemctl daemon-reload
systemctl enable --now "$unit.timer"
if systemctl start "$unit.service"; then echo ALERTS_CYCLE=ok; else echo ALERTS_CYCLE=pending; fi
systemctl is-active --quiet "$unit.timer"
systemctl is-enabled --quiet "$unit.timer"
[[ -n $(systemctl show -p NextElapseUSecRealtime --value "$unit.timer") ]]
cd /opt/denoti/backend
python3 -IB - <<'PY'
from pathlib import Path
import json, sys, time
sys.path[:0] = ['/opt/denoti/alerts', '/opt/denoti/monitor']
import alerts_daily as daily
state = json.loads(Path('/var/lib/denoti-alerts/state.json').read_bytes())
now = int(time.time())
if not 0 <= now - state['at'] <= 180:
    raise SystemExit('ALERTS_STALE')
for source in ('ci', 'daily', 'deploy'):
    print(source.upper() + ('=ok' if source in state and source not in state['errors'] else '=pending'))
print('SSH_CHECK=' + ('ok' if daily._optional(daily._ssh_events, now) is not None else 'pending'))
print('PROFILES=' + ('ok' if daily._optional(daily._profiles) else 'pending'))
print('TELEGRAM=' + ('ok' if not state['queue'] and state.get('daily', {}).get('last_report') else 'pending'))
PY
echo 'VPS_TIMER=active'
