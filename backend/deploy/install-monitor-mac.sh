#!/bin/bash
# The user agent reads only a small status report over host-pinned SSH.
set -euo pipefail
umask 077
here=$(cd "$(dirname "$0")" && pwd)
base="$HOME/Library/Application Support/DenotiMonitor"
label=app.denoti.monitor
domain=gui/$(id -u)
plist="$HOME/Library/LaunchAgents/$label.plist"
target=${1:?SSH target}
hosts=${2:?pinned SSH known_hosts}
hostname=${3:?public DNS name}
[[ $# == 3 && ! -L "$base" && ! -L "$plist" ]]
if [[ -e "$base" ]]; then
  [[ -d "$base" && -O "$base" && -f "$base/.managed" ]]
fi
if [[ -e "$plist" ]]; then
  [[ $(/usr/libexec/PlistBuddy -c 'Print :ProgramArguments:2' "$plist") == "$base/monitor.py" ]]
fi
mkdir -p "$base" "$HOME/Library/LaunchAgents"
chmod 700 "$base"
touch "$base/.managed"
if launchctl print "$domain/$label" >/dev/null 2>&1; then
  [[ -f "$plist" ]]
  launchctl bootout "$domain/$label"
fi
install -m 600 "$hosts" "$base/known_hosts"
install -m 600 "$here/monitor.py" "$here/monitor_mac.py" "$base/"
/usr/bin/python3 -IB - "$label" "$base" "$target" "$hostname" "$plist" <<'PY'
import plistlib, sys
label, base, target, host, plist = sys.argv[1:]
job = dict(Label=label, ProgramArguments=['/usr/bin/python3', '-IB', base + '/monitor.py', 'mac', target, host],
           RunAtLoad=True, StartInterval=300, ProcessType='Background', Umask=0o077)
with open(plist, 'wb') as file:
    plistlib.dump(job, file)
PY
plutil -lint "$plist" >/dev/null
launchctl bootstrap "$domain" "$plist"
for ((i=0; i<90; i++)); do
  status=$(launchctl print "$domain/$label")
  if grep -Eq 'last exit code = 0$' <<< "$status"; then
    echo MAC_AGENT=pass
    break
  fi
  if grep -Eq 'last exit code = [1-9]' <<< "$status"; then exit 1; fi
  sleep 1
done
grep -Eq 'last exit code = 0$' <<< "$status"
/usr/bin/python3 -IB - "$base/status.json" <<'PY'
import json, sys, time
with open(sys.argv[1]) as source:
    status = json.load(source)
if not 0 <= time.time() - status['at'] < 120:
    sys.exit(1)
for key in ('monitor', 'public', 'mac_backup', 'telegram'):
    if key == 'mac_backup' and status.get('mac_backup_status') == 'waiting':
        print('MAC_BACKUP=waiting')
        continue
    flag = status['checks'].get(key)
    print('MAC_' + key.removeprefix('mac_').upper() + ('=pass' if flag is True else '=fail'))
PY
if [[ ! -f "$base/.tested" ]]; then
  /usr/bin/python3 -IB "$base/monitor.py" mac-test
  touch "$base/.tested"
else
  echo MAC_TEST=pass
fi
