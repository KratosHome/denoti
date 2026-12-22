#!/bin/bash
# Run as root from a private, checksum-verified stage containing age and recipient.
set -Eeuo pipefail
trap 'echo "FAILED=install:$LINENO" >&2' ERR
umask 077
export LC_ALL=C
dest=/opt/denoti/backup
archives=/var/backups/denoti
group=${1:?Private group for downloading encrypted backups}
[[ $EUID == 0 && $(id -gn "$group") == "$group" ]]
[[ $(getent group "$group" | cut -d: -f4) == '' ]]
[[ $(getent passwd | awk -F: -v gid="$(id -g "$group")" '$4==gid {print $1}') == "$group" ]]
[[ $(stat -c %u:%a /opt/denoti) == 0:700 ]]
[[ ! -L $dest && ! -L $archives && ! -L /var/backups ]]
if [[ -e $dest ]]; then
  [[ $(stat -c %u:%a "$dest") == 0:700 && ! -L $dest/recipient ]]
  cmp -s recipient "$dest/recipient" || { echo 'Recovery recipient differs.' >&2; exit 1; }
elif [[ -e $archives ]]; then
  echo 'Review existing backups before installing.' >&2
  exit 1
fi
if [[ -e $archives ]]; then
  [[ $(stat -c %u:%G:%a "$archives") == "0:$group:750" ]]
fi
for unit in denoti-backup.service denoti-backup.timer; do
  file=/etc/systemd/system/$unit
  [[ ! -L $file ]]
  if [[ -e $file ]]; then cmp -s "$unit" "$file"; fi
done
install -d -m 700 "$dest"
install -d -g "$group" -m 750 "$archives"
install -m 600 recipient "$dest/recipient"
install -m 700 age "$dest/age"
"$dest/age" -r "$(cat recipient)" < /dev/null > /dev/null
install -m 600 backup.py backup-resync.mjs "$dest/"
systemd-analyze verify "$PWD/denoti-backup.service" "$PWD/denoti-backup.timer"
# The first snapshot must pass the isolated drill before enabling the timer.
/usr/bin/python3 -IB "$dest/backup.py" --drill
install -m 644 denoti-backup.service denoti-backup.timer /etc/systemd/system/
systemctl daemon-reload
systemctl start denoti-backup.service
systemctl enable --now denoti-backup.timer
systemctl is-active --quiet denoti-backup.timer
systemctl is-enabled --quiet denoti-backup.timer
[[ $(systemctl show -p Result --value denoti-backup.service) == success ]]
[[ -n $(systemctl show -p NextElapseUSecRealtime --value denoti-backup.timer) ]]
echo VPS_TIMER=pass
