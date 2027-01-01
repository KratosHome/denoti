"""Independent macOS health checks and local notification delivery."""
import datetime as dt
import ipaddress
import json
import os
from pathlib import Path
import re
import stat
import subprocess as sp
from typing import Union

BASE = Path(__file__).absolute().parent
HOME = Path.home()
REMOTE = {'api', 'postgres', 'cleanup', 'tls', 'disk', 'backup', 'telegram'}
LABEL = 'app.denoti.backup-pull'
PULL_GRACE = 15 * 60
PULL_ERRORS = {1: 'download_failed', os.EX_DATAERR: 'verification_failed', os.EX_TEMPFAIL: 'timeout'}
DNS = re.compile(r'(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}')
ERRORS = (ValueError, OSError, sp.SubprocessError, OverflowError, RecursionError)


def _run(args, timeout=5):
    return sp.run(args, stdin=sp.DEVNULL, stdout=sp.PIPE, stderr=sp.DEVNULL,
                  check=True, timeout=timeout).stdout


def _private_file(info):
    return (info.st_uid == os.getuid() and stat.S_ISREG(info.st_mode)
            and stat.S_IMODE(info.st_mode) == 0o600 and info.st_nlink == 1)


def _private(path, directory=False):
    info = path.lstat()
    if directory:
        return (info.st_uid == os.getuid() and stat.S_ISDIR(info.st_mode)
                and stat.S_IMODE(info.st_mode) == 0o700)
    return _private_file(info) and info.st_size > 0


def _unique(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError()
    return result


def _server(target, now):
    user, _, address = target.partition('@')
    hosts = BASE / 'known_hosts'
    if (not re.fullmatch(r'[a-z_][a-z0-9_-]{0,31}', user)
            or str(ipaddress.IPv4Address(address)) != address
            or any(c in str(hosts) + str(HOME) for c in '"\\%$\r\n')
            or not _private(BASE, True) or not _private(hosts)):
        raise ValueError()
    raw = _run([
        '/usr/bin/ssh', '-F', '/dev/null', '-T', '-o', f'IdentityFile="{HOME}/.ssh/id_ed25519"',
        '-o', 'UseKeychain=yes', '-o', 'BatchMode=yes', '-o', 'IdentitiesOnly=yes',
        '-o', 'PreferredAuthentications=publickey', '-o', 'ConnectTimeout=8',
        '-o', 'ForwardAgent=no', '-o', 'ForwardX11=no', '-o', 'ClearAllForwardings=yes',
        '-o', 'StrictHostKeyChecking=yes', '-o', 'HostKeyAlgorithms=ssh-ed25519',
        '-o', 'GlobalKnownHostsFile=/dev/null', '-o', 'UpdateHostKeys=no',
        '-o', f'UserKnownHostsFile="{hosts}"', target,
        'head -c 4097 -- /var/lib/denoti-monitor/status.json',
    ], timeout=15)
    if len(raw) > 4096:
        raise ValueError()
    status = json.loads(raw.decode('ascii'), object_pairs_hook=_unique)
    if (not isinstance(status, dict) or status.keys() != {'at', 'checks'}
            or type(status['at']) is not int or not now - 900 <= status['at'] <= now + 120):
        raise ValueError()
    checks = status['checks']
    if (not isinstance(checks, dict) or checks.keys() != REMOTE
            or not all(type(value) is bool for value in checks.values())):
        raise ValueError()
    return checks


def _public(host):
    if len(host) > 253 or not DNS.fullmatch(host):
        return False
    response = _run([
        '/usr/bin/curl', '-q', '--silent', '--noproxy', '*', '--proto', '=https',
        '--connect-timeout', '4', '--max-time', '8', '--max-filesize', '128',
        '--write-out', '%{http_code}', f'https://{host}/healthz',
    ], timeout=10)
    return response == b'{"status":"ok"}200'


def _backup(now, *, retry=False) -> Union[bool, str]:
    base = HOME / 'Library/Application Support/DenotiBackups'
    archives = base / 'archives'
    if not _private(base, True) or not _private(archives, True):
        return False
    domain = f'gui/{os.getuid()}'
    status = _run(['/bin/launchctl', 'print', f'{domain}/{LABEL}'])
    disabled = _run(['/bin/launchctl', 'print-disabled', domain])
    if re.search(rb'"' + re.escape(LABEL.encode()) + rb'"\s*=>\s*(?:true|disabled|1)\b', disabled):
        return False
    if re.search(rb'(?m)^\s*state = running$', status):
        # launchd still reports the previous exit code until this run finishes.
        lock = (base / '.pull.lock').lstat()
        if not _private_file(lock) or lock.st_mtime > now + 60:
            return False
        return 'waiting' if now - lock.st_mtime < PULL_GRACE else 'timeout'
    if not retry:
        result = re.search(rb'(?m)^\s*last exit code = (0|[1-9]\d{0,2})$', status)
        if not result:
            return False
        if result[1] != b'0':
            return PULL_ERRORS.get(int(result[1]), False)
    utc = dt.datetime.fromtimestamp(now, dt.timezone.utc)
    # The daily 02:00 UTC copy is due on the Mac by 06:00 UTC.
    try:
        return _private(archives / f'denoti-{utc.date()}.tar.age') or 'verification_failed'
    except FileNotFoundError:
        pass
    try:
        previous = _private(archives / f'denoti-{utc.date() - dt.timedelta(days=1)}.tar.age')
    except FileNotFoundError:
        return 'download_failed'
    if not previous:
        return 'verification_failed'
    if utc.hour < 6:
        return True
    # A sleeping Mac may have missed the hourly pull. Never interrupt a running one.
    if retry and re.search(rb'(?m)^\s*state = not running$', status):
        _run(['/bin/launchctl', 'kickstart', f'{domain}/{LABEL}'])
    return 'download_failed'


def retry_backup(now):
    try:
        _backup(now, retry=True)
    except ERRORS:
        # The negative result is already persisted. The next probe checks the file again.
        pass


def collect(target: str, host: str, now: int) -> dict[str, Union[bool, str]]:
    try:
        checks = {**_server(target, now), 'monitor': True}
    except ERRORS:
        # Preserve any open incidents for checks with unknown results.
        checks = {'monitor': False}
    for key, check, value in [('public', _public, host), ('mac_backup', _backup, now)]:
        try:
            checks[key] = check(value)
        except ERRORS:
            checks[key] = False
    return checks


def notify(text: str) -> bool:
    script = 'on run argv\n display notification (item 1 of argv) with title "Denoti"\nend run'
    try:
        _run(['/usr/bin/osascript', '-e', script, '--', text.removeprefix('Denoti\n')], timeout=10)
        return True
    except ERRORS:
        return False
