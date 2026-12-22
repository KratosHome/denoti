#!/bin/bash
# Run on the owner's Mac after installing the public recipient on the server.
set -euo pipefail
umask 077
here=$(cd "$(dirname "$0")" && pwd)
base="$HOME/Library/Application Support/DenotiBackups"
label=app.denoti.backup-pull
domain=gui/$(id -u)
plist="$HOME/Library/LaunchAgents/$label.plist"
target=${1:?SSH target}
hosts=${2:?Pinned SSH host file}
name=${3:?Daily snapshot}
digest=${4:?Plaintext SHA256}
[[ $# == 4 && ! -L "$base" && ! -L "$base/archives" && ! -L "$plist" ]]
mkdir -p "$base/archives" "$HOME/Library/LaunchAgents"
chmod 700 "$base" "$base/archives"
if [[ -e "$plist" ]]; then
  [[ $(/usr/libexec/PlistBuddy -c 'Print :ProgramArguments:2' "$plist") == "$base/backup-pull.py" ]]
fi
if launchctl print "$domain/$label" >/dev/null 2>&1; then
  [[ -f "$plist" ]]
  launchctl bootout "$domain/$label"
fi
install -m 600 "$hosts" "$base/known_hosts"
install -m 600 "$here/backup-pull.py" "$base/backup-pull.py"
/usr/bin/python3 -IB "$base/backup-pull.py" "$target" --verify "$name" "$digest"
/usr/bin/python3 -IB - "$label" "$base" "$target" "$plist" <<'PY'
import plistlib, sys
label, base, target, plist = sys.argv[1:]
job = dict(Label=label, ProgramArguments=['/usr/bin/python3', '-IB', base + '/backup-pull.py', target],
           RunAtLoad=True, StartInterval=3600, ProcessType='Background', Umask=0o077)
with open(plist, 'wb') as file:
    plistlib.dump(job, file)
PY
plutil -lint "$plist" >/dev/null
launchctl bootstrap "$domain" "$plist"
for ((i=0; i<90; i++)); do
  status=$(launchctl print "$domain/$label")
  if grep -Eq 'last exit code = 0$' <<< "$status"; then
    echo MAC_AGENT=pass
    exit 0
  fi
  if grep -Eq 'last exit code = [1-9]' <<< "$status"; then break; fi
  sleep 1
done
echo 'Check the launchd job for Denoti.' >&2
exit 1
