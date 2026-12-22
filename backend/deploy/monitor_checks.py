"""Read-only VPS probes. Only fixed boolean health signals cross this boundary."""
import datetime as dt
import http.client
import json
import os
from pathlib import Path
import re
import shutil
import socket
import ssl
import stat
import subprocess as sp

BACKUPS = Path('/var/backups/denoti')
DISKS = ('/', '/var/lib/docker', str(BACKUPS))
DNS_NAME = re.compile(r'([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}')
SHA256 = re.compile(r'[0-9a-f]{64}')
QUEUE_OK = b"""SELECT NOT EXISTS (
    SELECT 1 FROM denoti.sync_queue
    WHERE expires_at < statement_timestamp() - interval '5 minutes'
);"""


def _https(host, now):
    if len(host) > 253 or not DNS_NAME.fullmatch(host):
        return False, False
    context = ssl.create_default_context()
    with socket.create_connection(('127.0.0.1', 443), timeout=5) as tcp:
        with context.wrap_socket(tcp, server_hostname=host) as tls:
            expires = ssl.cert_time_to_seconds(tls.getpeercert()['notAfter'])
            valid = expires - now >= 14 * 86400
            try:
                tls.sendall(f'GET /healthz HTTP/1.1\r\nHost: {host}\r\nConnection: close\r\n\r\n'.encode('ascii'))
                with http.client.HTTPResponse(tls) as response:
                    response.begin()
                    ok = response.status == 200 and response.read(64) == b'{"status":"ok"}'
                    return ok, valid
            except (OSError, http.client.HTTPException):
                return False, valid


def _run(argv, data=b'', timeout=3):
    return sp.run(argv, input=data, timeout=timeout, check=True,
                  stdout=sp.PIPE, stderr=sp.DEVNULL).stdout.strip()


def _query(statement):
    sql = b"BEGIN READ ONLY; SET LOCAL statement_timeout = '3s';\n" + statement + b'\nROLLBACK;'
    return _run(['docker', 'compose', 'exec', '-T', '--user', 'postgres', 'db',
                 'psql', '-X', '-qAtw', '-v', 'ON_ERROR_STOP=1', '-U', 'denoti', '-d', 'denoti'],
                sql, timeout=7)


def _disk():
    for path in DISKS:
        usage = shutil.disk_usage(path)
        if usage.free < 5 * 1024 ** 3 or usage.free * 100 < usage.total * 15:
            return False
    return True


def _regular(path, mode):
    info = path.lstat()
    return (stat.S_ISREG(info.st_mode) and info.st_uid == os.geteuid()
            and stat.S_IMODE(info.st_mode) == mode and info.st_size > 0)


def _backup(now):
    _run(['systemctl', 'is-active', '--quiet', 'denoti-backup.timer'])
    _run(['systemctl', 'is-enabled', '--quiet', 'denoti-backup.timer'])
    if _run(['systemctl', 'show', '-p', 'Result', '--value', 'denoti-backup.service']) != b'success':
        return False

    receipt = BACKUPS / '.state/latest.json'
    if receipt.resolve() != receipt or not _regular(receipt, 0o600) or receipt.stat().st_size > 512:
        return False
    fields = json.loads(receipt.read_bytes())
    if not isinstance(fields, list) or len(fields) != 3:
        return False
    name, encrypted, plain = fields
    if not SHA256.fullmatch(encrypted) or (plain is not None and not SHA256.fullmatch(plain)):
        return False

    # The 02:00 UTC job may run up to two hours late before yesterday becomes stale.
    utc = dt.datetime.fromtimestamp(now, dt.timezone.utc)
    dates = [utc.date()]
    if utc.hour < 4:
        dates.append(utc.date() - dt.timedelta(days=1))
    if name not in {f'denoti-{day}.tar.age' for day in dates}:
        return False
    archive = BACKUPS / name
    if not _regular(archive, 0o640):
        return False
    # Full checksum verification belongs to the publishing and off-site download jobs.
    with archive.open('rb') as source:
        return source.read(22) == b'age-encryption.org/v1\n'


def collect(host: str, now: int) -> dict:
    health = {'api': False, 'postgres': False, 'cleanup': False,
              'tls': False, 'disk': False, 'backup': False}
    try:
        health['api'], health['tls'] = _https(host, now)
    except Exception:
        pass
    probes = {
        'postgres': lambda: _query(b'SELECT 1;') == b'1',
        'cleanup': lambda: _query(QUEUE_OK) == b't',
        'disk': _disk,
        'backup': lambda: _backup(now),
    }
    for key, probe in probes.items():
        try:
            health[key] = probe()
        except Exception:
            # Errors may carry SQL, paths or subprocess output. Keep the fixed failure flag.
            pass
    return health
