#!/usr/bin/python3
"""Pull immutable UTC daily backups into a private macOS directory."""
import datetime as dt
import fcntl
import hashlib
import ipaddress
import os
from pathlib import Path
import re
import select
import stat
import subprocess as sp
import sys
import tempfile
import time

BASE = Path(__file__).absolute().parent
HOME = Path.home()
AGE = '/opt/homebrew/bin/age'
SSH = '/usr/bin/ssh'
REMOTE = '/var/backups/denoti'
DAYS = 14
TIMEOUT = 180
SHA256 = re.compile(r'[a-fA-F0-9]{64}')
ARCHIVE = re.compile(r'denoti-([0-9]{4}-[0-9]{2}-[0-9]{2})\.tar\.age')


class ArchiveError(ValueError):
    """A local or downloaded archive failed validation."""


def require(condition):
    if not condition:
        raise ValueError('Backup check failed')


def private(path, directory=False):
    check_private(path.lstat(), directory)


def check_private(info, directory=False):
    require(info.st_uid == os.getuid())
    if directory:
        require(stat.S_ISDIR(info.st_mode) and stat.S_IMODE(info.st_mode) == 0o700)
    else:
        require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1
                and stat.S_IMODE(info.st_mode) == 0o600)


def ssh_options(host, hosts):
    user, _, address = host.partition('@')
    require(re.fullmatch(r'[a-z_][a-z0-9_-]{0,31}', user))
    require(str(ipaddress.IPv4Address(address)) == address)
    # OpenSSH parses -o values again, including spaces in Application Support.
    require(not any(c in str(hosts) for c in '"\\%$\r\n'))
    # -i ignores a missing file and falls back to the default list of identities.
    return [
        SSH, '-F', '/dev/null', '-T', '-o', f'IdentityFile="{HOME}/.ssh/id_ed25519"',
        '-o', 'UseKeychain=yes', '-o', 'BatchMode=yes', '-o', 'IdentitiesOnly=yes',
        '-o', 'PreferredAuthentications=publickey', '-o', 'ConnectTimeout=15',
        '-o', 'ForwardAgent=no', '-o', 'ForwardX11=no', '-o', 'ClearAllForwardings=yes',
        '-o', 'StrictHostKeyChecking=yes', '-o', 'HostKeyAlgorithms=ssh-ed25519',
        '-o', 'GlobalKnownHostsFile=/dev/null', '-o', 'UpdateHostKeys=no',
        '-o', f'UserKnownHostsFile="{hosts}"', host,
    ]


def stream(args, write, limit=None):
    """Drain binary stdout without retaining plaintext or printing child diagnostics."""
    deadline = time.monotonic() + TIMEOUT
    with sp.Popen(args, stdin=sp.DEVNULL, stdout=sp.PIPE, stderr=sp.DEVNULL) as child:
        try:
            while True:
                remaining = deadline - time.monotonic()
                if remaining <= 0 or not select.select([child.stdout], [], [], remaining)[0]:
                    raise TimeoutError()
                data = os.read(child.stdout.fileno(), 65536)
                if not data:
                    break
                if limit is not None:
                    limit -= len(data)
                    require(limit >= 0)
                write(data)
            if child.wait(timeout=max(0, deadline - time.monotonic())):
                raise sp.CalledProcessError(child.returncode, args)
        finally:
            if child.poll() is None:
                child.kill()


def inventory(ssh, allowed):
    # Only locally generated calendar names go into remote shell commands.
    command = (f'cd {REMOTE} && for f in {" ".join(allowed)}; do '
               '[ -f "$f" ] && [ ! -L "$f" ] || continue; '
               'sha256sum -- "$f" || exit 1; done')
    data = bytearray()
    stream(ssh + [command], data.extend, limit=4096)
    checksums = {}
    for line in data.decode('ascii').splitlines():
        digest, _, name = line.partition('  ')
        require(SHA256.fullmatch(digest) and name in allowed and name not in checksums)
        checksums[name] = digest.lower()
    require(checksums)
    return checksums


def decrypt(path, identity):
    digest = hashlib.sha256()
    stream([AGE, '-d', '-i', str(identity), str(path)], digest.update)
    require(digest.digest() != hashlib.sha256(b'').digest())
    return digest.hexdigest()


def checksum(path):
    digest = hashlib.sha256()
    with path.open('rb') as source:
        for chunk in iter(lambda: source.read(65536), b''):
            digest.update(chunk)
    return digest.hexdigest()


def retrieve(ssh, path, identity, expected, plain):
    try:
        private(path)
    except FileNotFoundError:
        pass
    else:
        if checksum(path) == expected:
            digest = decrypt(path, identity)
            require(plain is None or digest == plain)
            return
        # A valid copy for this date must never be replaced by a different one.
        try:
            decrypt(path, identity)
        except sp.CalledProcessError as error:
            if error.returncode != 1:
                raise
        else:
            raise ValueError('Daily archive changed')

    command = f'cd {REMOTE} && [ -f {path.name} ] && [ ! -L {path.name} ] && cat -- {path.name}'
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as output:
        temp = Path(output.name)
        try:
            stream(ssh + [command], output.write)
            output.flush()
            os.fsync(output.fileno())
            require(checksum(temp) == expected)
            digest = decrypt(temp, identity)
            require(plain is None or digest == plain)
            os.replace(temp, path)
        finally:
            temp.unlink(missing_ok=True)


def prune(archives, cutoff):
    for path in archives.iterdir():
        match = ARCHIVE.fullmatch(path.name)
        if not match:
            continue
        try:
            day = dt.date.fromisoformat(match[1])
            private(path)
        except ValueError:
            continue
        if day < cutoff:
            path.unlink()


def pull(args, today):
    require(len(args) == 1 or (len(args) == 4 and args[1] == '--verify'))
    names = [f'denoti-{today - dt.timedelta(days=d)}.tar.age' for d in range(DAYS)]
    verify = args[2] if len(args) == 4 else None
    if verify is not None:
        require(verify in names and SHA256.fullmatch(args[3]))

    archives = BASE / 'archives'
    hosts = BASE / 'known_hosts'
    identity = HOME / '.config/denoti/backup.agekey'
    private(BASE, directory=True)
    private(archives, directory=True)
    private(hosts)
    private(identity)
    ssh = ssh_options(args[0], hosts)

    with os.fdopen(os.open(BASE / '.pull.lock', os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW,
                           0o600), 'r+b') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        check_private(os.fstat(lock.fileno()))
        # The monitor times this run from lock acquisition, even after sleep.
        os.utime(lock.fileno(), None)
        checksums = inventory(ssh, names)
        if verify is not None:
            require(verify in checksums)
        count = 0
        for name in names:
            path = archives / name
            try:
                if name in checksums:
                    retrieve(ssh, path, identity, checksums[name],
                             args[3].lower() if name == verify else None)
                elif path.exists():
                    private(path)
                    decrypt(path, identity)
                else:
                    continue
            except ValueError as error:
                raise ArchiveError('Backup check failed') from error
            count += 1
        prune(archives, today - dt.timedelta(days=DAYS - 1))
    return count


def main(args):
    os.umask(0o077)
    try:
        count = pull(args, dt.datetime.now(dt.timezone.utc).date())
    except (ValueError, OSError, sp.SubprocessError) as error:
        print('MAC_PULL=fail')
        # Only the scheduled pull exposes detailed exit codes to launchd.
        if len(args) == 1:
            if isinstance(error, (TimeoutError, sp.TimeoutExpired)):
                return os.EX_TEMPFAIL
            if isinstance(error, ArchiveError) or (
                    isinstance(error, sp.CalledProcessError) and error.cmd[0] == AGE):
                return os.EX_DATAERR
        return 1
    print(f'MAC_FILES={count}')
    print('MAC_DECRYPT=pass')
    if len(args) == 4:
        print('MAC_MATCH=pass')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
