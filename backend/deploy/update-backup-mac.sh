#!/bin/bash
# Refresh an existing pair of launch agents without restarting either job.
set -euo pipefail
umask 077
here=$(cd "$(dirname "$0")" && pwd)
support="$HOME/Library/Application Support"
monitor="$support/DenotiMonitor"
pull="$support/DenotiBackups"

invalid_install() {
  echo 'Existing Denoti backup installation could not be verified.' >&2
  exit 1
}

check_agent() {
  local plist="$HOME/Library/LaunchAgents/$1.plist"
  [[ -f "$plist" && -O "$plist" && ! -L "$plist" ]] || invalid_install
  [[ $(/usr/libexec/PlistBuddy -c 'Print :Label' "$plist") == "$1" ]] || invalid_install
  [[ $(/usr/libexec/PlistBuddy -c 'Print :ProgramArguments:2' "$plist") == "$2" ]] || invalid_install
}

check_agent app.denoti.monitor "$monitor/monitor.py"
check_agent app.denoti.backup-pull "$pull/backup-pull.py"
[[ -f "$monitor/.managed" && ! -L "$monitor/.managed" ]] || invalid_install
for dir in "$monitor" "$pull"; do
  [[ -d "$dir" && -O "$dir" && ! -L "$dir" && $(stat -f %Lp "$dir") == 700 ]] || invalid_install
  if [[ ! -w "$dir" ]]; then
    echo "Cannot update ${dir##*/} without write access." >&2
    exit 1
  fi
done

files=("$pull/backup-pull.py" "$monitor/monitor.py" "$monitor/monitor_mac.py")
for path in "${files[@]}"; do
  [[ -f "$path" && -O "$path" && ! -L "$path" && $(stat -f %Lp:%l "$path") == 600:1 ]] || invalid_install
  [[ -f "$here/${path##*/}" && -s "$here/${path##*/}" && ! -L "$here/${path##*/}" ]] || invalid_install
done
for path in "${files[@]}"; do
  /usr/bin/install -S -C -m 600 "$here/${path##*/}" "$path"
  cmp -s "$here/${path##*/}" "$path"
done
echo MAC_BACKUP_SCRIPTS=pass
