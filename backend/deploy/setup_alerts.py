#!/usr/bin/python3
"""Mac operator helper for the managed Denoti VPS and matching GitHub repository."""
import base64
import ctypes
import hashlib
import http.client
import io
import ipaddress
import json
import os
from pathlib import Path
import plistlib
import re
import shlex
import stat
import subprocess as sp
import sys
import tarfile
import tempfile

HERE = Path(__file__).resolve().parent
REPO = 'KratosHome/denoti'
FILES = ('alerts.py', 'alerts_ci.py', 'alerts_daily.py', 'alerts_deploy.py',
         'denoti-alerts.service', 'denoti-alerts.timer', 'install-alerts.sh')
AGE = '/opt/homebrew/bin/age'
KEYGEN = AGE + '-keygen'
LIB = '/opt/homebrew/lib/libsodium.dylib'
SSH = '/usr/bin/ssh'
# Only ciphertext can leave the root-only directory. The one-use age identity stays on the Mac.
RUNNER = r"""
set -euo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
stage=$(mktemp -d /run/denoti-alerts.XXXXXXXX)
trap 'if [[ $stage =~ ^/run/denoti-alerts\.[A-Za-z0-9]{8}$ ]]; then rm -rf -- "$stage"; fi' EXIT
cd "$stage"
cp -- "$1/pack" pack
echo "$2  pack" | sha256sum -c --status -
tar --no-same-owner -xf pack
/bin/bash install-alerts.sh >&2
if [[ -n $3 ]]; then
  /opt/denoti/backup/age -r "$3" < /etc/denoti-monitor/telegram.json
fi
"""


def private(path, mode=0o600):
    info = path.lstat()
    if (info.st_uid != os.getuid() or stat.S_IMODE(info.st_mode) != mode
            or not (stat.S_ISDIR(info.st_mode) if mode == 0o700 else stat.S_ISREG(info.st_mode))):
        raise ValueError()


def connection():
    home = Path.home()
    base = home / 'Library/Application Support/DenotiMonitor'
    hosts = base / 'known_hosts'
    plist = home / 'Library/LaunchAgents/app.denoti.monitor.plist'
    private(base, 0o700)
    for path in (hosts, plist, base / '.managed'):
        private(path)
    args = plistlib.loads(plist.read_bytes())['ProgramArguments']
    if args[:4] != ['/usr/bin/python3', '-IB', str(base / 'monitor.py'), 'mac']:
        raise ValueError()
    target, host = args[4:]
    user, _, address = target.partition('@')
    if (user != 'denotiadmin' or str(ipaddress.IPv4Address(address)) != address
            or not re.fullmatch(r'[a-z0-9.-]{3,253}', host) or any(c in str(home) for c in '%"\n\r')):
        raise ValueError()
    opts = [SSH, '-F', '/dev/null', '-i', str(home / '.ssh/id_ed25519'),
            '-o', f'UserKnownHostsFile="{hosts}"', '-o', 'GlobalKnownHostsFile=/dev/null',
            '-o', 'StrictHostKeyChecking=yes', '-o', 'HostKeyAlgorithms=ssh-ed25519',
            '-o', 'UpdateHostKeys=no', '-o', 'ForwardAgent=no', '-o', 'ForwardX11=no',
            '-o', 'ClearAllForwardings=yes', '-o', 'ConnectTimeout=12', '-o', 'UseKeychain=yes',
            '-o', 'IdentitiesOnly=yes', '-o', 'BatchMode=yes', '-o', 'PreferredAuthentications=publickey']
    return opts, target, host


def pack():
    buf = io.BytesIO()
    with tarfile.open(mode='w', fileobj=buf) as archive:
        for name in FILES:
            path = HERE / name
            if not stat.S_ISREG(path.lstat().st_mode) or not 0 < path.stat().st_size < 65536:
                raise ValueError()
            archive.add(path, name, recursive=False)
    return buf.getvalue()


def install(work, recipient):
    opts, target, host = connection()
    archive = pack()
    digest = hashlib.sha256(archive).hexdigest()
    remote = sp.check_output([*opts, '-T', target, 'umask 077; mktemp -d /dev/shm/denoti-alerts.XXXXXXXX'],
                             stdin=sp.DEVNULL, timeout=25).decode().strip()
    if not re.fullmatch(r'/dev/shm/denoti-alerts\.[a-zA-Z0-9]{8}', remote):
        raise ValueError()
    try:
        sp.run([*opts, '-T', target, f'umask 077; cat > {remote}/pack'],
               input=archive, timeout=35, check=True)
        print('Введи пароль sudo для VPS у терміналі. Дані бота вводити не потрібно.', flush=True)
        cmd = shlex.join(['sudo', '-k', '--', '/bin/bash', '-c', RUNNER, 'alerts', remote, digest, recipient])
        sp.run([*opts, '-tt', target, f'umask 077; {cmd} > {remote}/sealed'], check=True, timeout=420)
        if recipient:
            sealed = sp.check_output([*opts, '-T', target, f'head -c 8192 {remote}/sealed'],
                                     stdin=sp.DEVNULL, timeout=25)
            token, chat = json.loads(sp.check_output([AGE, '-d', '-i', str(work / 'identity')],
                                                     input=sealed, stderr=sp.DEVNULL, timeout=15))
            if (not re.fullmatch(r'[1-9][0-9]{4,19}:[A-Za-z0-9_-]{30,128}', token)
                    or type(chat) is not int or chat <= 0):
                raise ValueError()
            return {'DENOTI_HEALTH_HOST': host, 'DENOTI_ALERTS_CHAT_ID': str(chat), 'DENOTI_ALERTS_TOKEN': token}
    finally:
        sp.run([*opts, '-T', target, f'rm -f -- {remote}/pack {remote}/sealed; rmdir -- {remote}'],
               stdin=sp.DEVNULL, timeout=25, check=True)


def credential():
    # Use the existing GitHub login only for api.github.com. Never place credentials in argv.
    data = sp.check_output(['/usr/bin/git', '-c', 'credential.helper=', '-c', 'credential.helper=osxkeychain',
                            'credential', 'fill'], cwd='/', input=f'url=https://github.com/{REPO}.git\n\n'.encode(),
                           env={'PATH': '/usr/bin:/bin', 'HOME': str(Path.home()), 'GIT_TERMINAL_PROMPT': '0',
                                'GIT_CONFIG_NOSYSTEM': '1', 'GIT_CONFIG_GLOBAL': '/dev/null'},
                           stderr=sp.DEVNULL, timeout=45)
    return next(line[9:].decode('ascii') for line in data.splitlines() if line.startswith(b'password='))


def github(auth, path, body=None):
    conn = http.client.HTTPSConnection('api.github.com', timeout=15)
    try:
        headers = {'Authorization': 'Bearer ' + auth, 'Accept': 'application/vnd.github+json',
                   'User-Agent': 'Denoti-alert-setup', 'Content-Type': 'application/json',
                   'X-GitHub-Api-Version': '2026-03-10'}
        conn.request('GET' if body is None else 'PUT', f'/repos/{REPO}/actions/secrets/{path}',
                     None if body is None else json.dumps(body), headers)
        response = conn.getresponse()
        if response.status not in ((200,) if body is None else (201, 204)):
            raise RuntimeError()
        return json.loads(response.read(8192)) if body is None else None
    finally:
        conn.close()


def encrypt(public, value):
    lib = ctypes.CDLL(LIB)
    if lib.sodium_init() < 0 or len(public) != 32:
        raise ValueError()
    raw = value.encode('ascii')
    result = ctypes.create_string_buffer(len(raw) + 48)
    seal = lib.crypto_box_seal
    seal.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_ulonglong, ctypes.c_char_p]
    seal.restype = ctypes.c_int
    if seal(result, raw, len(raw), public) != 0:
        raise ValueError()
    return base64.b64encode(result.raw).decode('ascii')


def setup():
    os.umask(0o077)
    with tempfile.TemporaryDirectory(prefix='denoti-alerts-', dir='/tmp') as tmp:
        work = Path(tmp)
        recipient = ''
        try:
            auth = credential()
            info = github(auth, 'public-key')
            public = base64.b64decode(info['key'], validate=True)
            encrypt(public, 'test')
            identity = work / 'identity'
            sp.run([KEYGEN, '-o', str(identity)], check=True, stderr=sp.DEVNULL)
            recipient = sp.check_output([KEYGEN, '-y', str(identity)]).decode().strip()
        except Exception:
            print('Доступ GitHub Secrets відсутній. Продовжую налаштування VPS.', flush=True)
        print('Підключення до VPS через SSH…', flush=True)
        values = install(work, recipient)
        if not values:
            return False
        print('Налаштування GitHub Actions Secrets…', flush=True)
        for name, value in values.items():
            github(auth, name, {'key_id': info['key_id'], 'encrypted_value': encrypt(public, value)})
            if github(auth, name)['name'] != name:
                raise RuntimeError()
        return True


if __name__ == '__main__':
    try:
        ready = setup()
    except Exception:
        sys.exit('Налаштування не завершено. Перевір останній статус у терміналі.')
    if not ready:
        sys.exit('GITHUB_SECRETS=pending')
    print('GITHUB_SECRETS=ready')
