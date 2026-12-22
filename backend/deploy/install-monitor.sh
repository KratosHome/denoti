#!/bin/bash
# Run as root from a verified, private staging directory after backup installation.
set -Eeuo pipefail
trap 'echo "FAILED=install:$LINENO" >&2' ERR
umask 077
ulimit -c 0
group=${1:?admin with private group}
host=${2:?API hostname}
bot=${3:?bot username without @}
bin=/opt/denoti/monitor
etc=/etc/denoti-monitor
state=/var/lib/denoti-monitor
[[ $EUID == 0 && $(id -gn "$group") == "$group" && $group != root ]]
[[ $(getent group "$group" | cut -d: -f4) == '' ]]
[[ $(getent passwd | awk -F: -v gid="$(id -g "$group")" '$4==gid {print $1}') == "$group" ]]
[[ $(stat -c %u:%a /opt/denoti) == 0:700 && $host =~ ^[a-z0-9.-]+$ ]]
grep -Fxq "DENOTI_HOST=$host" /opt/denoti/backend/.env
for folder in "$bin" "$etc" "$state"; do
  [[ ! -L $folder ]]
  if [[ -e $folder ]]; then
    [[ -d $folder && $(stat -c %u "$folder") == 0 && -f $folder/.managed ]]
  fi
done
for unit in denoti-monitor.service denoti-monitor.timer; do
  file=/etc/systemd/system/$unit
  [[ ! -L $file ]]
  if [[ -e $file ]]; then cmp -s "$unit" "$file"; fi
done
systemd-analyze verify "$PWD/denoti-monitor.service" "$PWD/denoti-monitor.timer"
install -d -m 700 "$bin" "$etc"
install -d -m 750 -g "$group" "$state"
touch "$bin/.managed" "$etc/.managed" "$state/.managed"
for script in monitor.py monitor_checks.py monitor_telegram.py; do
  install -m 600 "$script" "$bin/$script.new"
  mv -fT "$bin/$script.new" "$bin/$script"
done
printf '%s\n' "$host" > "$etc/host"
# Token entry is restricted to a non-echoing TTY. Never pass it in shell arguments.
if ! /usr/bin/python3 -IB "$bin/monitor.py" pair "$bot" "$PWD/pair-code"; then
  echo TELEGRAM_CONFIGURED=pending
fi
install -m 644 denoti-monitor.service denoti-monitor.timer /etc/systemd/system/
systemctl daemon-reload
systemctl start denoti-monitor.service
systemctl enable --now denoti-monitor.timer
systemctl is-active --quiet denoti-monitor.timer
systemctl is-enabled --quiet denoti-monitor.timer
[[ $(systemctl show -p Result --value denoti-monitor.service) == success ]]
[[ $(stat -c %u:%G:%a "$state/status.json") == "0:$group:640" ]]
[[ $(stat -c %u:%a "$state/state.json") == 0:600 ]]
if [[ -f $etc/telegram.json ]]; then
  [[ ! -L $etc/telegram.json && $(stat -c %u:%a "$etc/telegram.json") == 0:600 ]]
fi
echo VPS_TIMER=pass
/usr/bin/python3 -IB - "$state/status.json" <<'PY'
import json, sys, time
with open(sys.argv[1]) as data:
    status = json.load(data)
if not 0 <= time.time() - status['at'] < 150:
    sys.exit(1)
for key in ('api', 'postgres', 'cleanup', 'tls', 'disk', 'backup', 'telegram'):
    print('VPS_' + key.upper() + ('=pass' if status['checks'][key] is True else '=fail'))
PY
