#!/usr/bin/env python3
"""Daily Denoti snapshot. Only encrypted, complete archives leave /run."""
import datetime as dt
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess as sp
import sys
import tarfile
import tempfile

APP = Path('/opt/denoti/backend')
TOOLS = Path(__file__).resolve().parent
DEST = Path('/var/backups/denoti')
TABLES = ('profiles', 'login_methods')
DUMP = ['pg_dump', '-w', '-U', 'denoti', '-Fc', '--data-only', '--no-owner',
        '--no-acl', '-B', '--strict-names', '--lock-wait-timeout=15s',
        *['--table=denoti.' + name for name in TABLES]]
CONFIG = ('.env', 'compose.yaml', 'deploy/Caddyfile', 'deploy/init.sql',
          'deploy/log-privacy.sql', 'deploy/prepare-proxy.sh', 'deploy/start.sh')
MIGRATIONS = ('migrations/001_identity.sql', 'migrations/002_trust.sql',
              'migrations/003_sync_queue.sql', 'migrations/004_app_rules.sql')
stage = 'preflight'


def require(condition):
    if not condition:
        raise RuntimeError(stage)


def run(args, **kwargs):
    # Never log subprocess output, connection strings or database error details.
    return sp.run(args, check=True, stderr=sp.DEVNULL, timeout=kwargs.pop('timeout', 120),
                  stdout=kwargs.pop('stdout', sp.PIPE), **kwargs).stdout


def digest(path):
    with path.open('rb') as stream:
        return stream_digest(stream)


def stream_digest(stream):
    result = hashlib.sha256()
    for chunk in iter(lambda: stream.read(1024 * 1024), b''):
        result.update(chunk)
    return result.hexdigest()


def prune(folder, today):
    for path in folder.iterdir():
        match = re.fullmatch(r'denoti-([0-9]{4}-[0-9]{2}-[0-9]{2})\.tar\.age', path.name)
        if not match or not stat.S_ISREG(path.lstat().st_mode):
            continue
        try:
            date = dt.date.fromisoformat(match[1])
        except ValueError:
            continue
        if (today - date).days >= 7:
            path.unlink()


def validate_toc(toc):
    found = []
    for line in toc.decode().splitlines():
        if not line or line.startswith(';'):
            continue
        match = re.fullmatch(r'\d+;\s+\d+ \d+ TABLE DATA denoti (\w+) \S+\s*', line)
        require(match)
        found.append(match[1])
    require(sorted(found) == sorted(TABLES))


def dump(prefix, database, path):
    with path.open('xb') as output:
        run([*prefix, *DUMP, '-d', database], stdout=output)
    with path.open('rb') as data:
        validate_toc(run([*prefix, 'pg_restore', '--list'], stdin=data))


def package(work):
    global stage
    stage = 'dump'
    db = ['docker', 'compose', 'exec', '-T', '--user', 'postgres', 'db']
    dump(db, 'denoti', work / 'metadata.dump')
    stage = 'archive'
    require(tuple(sorted(str(p.relative_to(APP)) for p in (APP / 'migrations').glob('*.sql'))) == MIGRATIONS)
    files = {name: APP / name for name in (*CONFIG, *MIGRATIONS)}
    files['metadata.dump'] = work / 'metadata.dump'
    archive = work / 'snapshot.tar'
    with tarfile.open(archive, 'x', format=tarfile.USTAR_FORMAT) as tar:
        for name, path in files.items():
            require(stat.S_ISREG(path.lstat().st_mode) and path.resolve() == path and path.stat().st_size)
            tar.add(path, arcname=name, recursive=False)
    with tarfile.open(archive, 'r:') as tar:
        require(tar.getnames() == list(files))
        for name, path in files.items():
            with tar.extractfile(name) as stream:
                require(stream_digest(stream) == digest(path))
    return archive


def image(service):
    ident = run(['docker', 'compose', 'ps', '-q', service]).decode().strip()
    require(re.fullmatch('[a-f0-9]{12,64}', ident))
    value = run(['docker', 'inspect', '-f', '{{.Image}}', ident]).decode().strip()
    require(re.fullmatch('sha256:[a-f0-9]{64}', value))
    return value


def drill(work, archive):
    global stage
    stage = 'isolation'
    db_image, api_image = image('db'), image('api')
    socket = work / 'socket'
    socket.mkdir()
    # Only this subdirectory is shared. Its parent is private to root.
    socket.chmod(0o777)
    bind = f'type=bind,src={socket},dst=/socket'
    isolated = ['docker', 'run', '--pull=never', '--rm', '--network=none',
                '--read-only', '--cap-drop=ALL', '--security-opt=no-new-privileges',
                '--log-driver=none', '--pids-limit=128', '--memory=512m']
    cid = run([*isolated, '-d', '--user=postgres', '--mount', bind,
               '--tmpfs', '/var/lib/postgresql/data:rw,nosuid,nodev,size=384m,mode=1777',
               '--tmpfs', '/tmp:rw,nosuid,nodev,size=16m,mode=1777',
               '--entrypoint=/bin/sh', db_image, '-ec', '''
        umask 077
        export PGDATA=/var/lib/postgresql/data/drill
        initdb -U postgres --no-locale -E UTF8 --auth-local=trust --auth-host=reject >/dev/null
        exec timeout 600 postgres -c listen_addresses="" -c unix_socket_directories=/socket \\
          -c unix_socket_permissions=0777 -c shared_buffers=32MB
    ''']).decode().strip()
    require(re.fullmatch('[a-f0-9]{64}', cid))
    try:
        pg = ['docker', 'exec', '-i', cid]
        run([*pg, 'sh', '-ec', '''
            for i in $(seq 1 60); do
                pg_isready -q -h /socket -U postgres && exit 0
                sleep 0.5
            done
            exit 1
        '''], timeout=40)
        sql = [*pg, 'psql', '-X', '-qAtw', '-v', 'ON_ERROR_STOP=1', '-h', '/socket']
        run([*sql, '-U', 'postgres', '-d', 'postgres'], input=b'''
            CREATE ROLE denoti LOGIN;
            CREATE DATABASE denoti_restore_test OWNER denoti;
            CREATE DATABASE denoti_resync_test OWNER denoti;
        ''')
        node = [*isolated, '-i', '--user=node', '--mount', bind + ',readonly',
                '--entrypoint=node', api_image, '--input-type=module', '-']
        with tarfile.open(archive, 'r:') as tar:
            for phase, db in [('seed', 'denoti_restore_test'), ('verify', 'denoti_resync_test')]:
                stage = 'restore' if phase == 'seed' else 'resync'
                query = [*sql, '-U', 'denoti', '-d', db]
                for migration in MIGRATIONS:
                    run(query, input=tar.extractfile(migration).read())
                # Read the archived dump back, independently of the source file.
                path = work / 'metadata.dump'
                if phase == 'seed':
                    with tar.extractfile('metadata.dump') as src, path.open('wb') as out:
                        while chunk := src.read(1024 * 1024):
                            out.write(chunk)
                else:
                    path = work / 'fixture.dump'
                with path.open('rb') as data:
                    run([*pg, 'pg_restore', '-w', '-h', '/socket', '-U', 'denoti', '-d', db,
                         '--no-acl', '--no-owner', '--data-only', '--single-transaction'], stdin=data)
                require(run(query, input=b'''SELECT (SELECT count(*) FROM denoti.devices) +
                    (SELECT count(*) FROM denoti.sessions) + (SELECT count(*) FROM denoti.sync_queue);
                ''').strip() == b'0')
                stage = phase
                run([*node, phase], input=(TOOLS / 'backup-resync.mjs').read_bytes(), timeout=60)
                if phase == 'seed':
                    dump([*pg, 'env', 'PGHOST=/socket'], db, work / 'fixture.dump')
    finally:
        run(['docker', 'rm', '-f', cid])


def publish(archive, target, recipient, check=False):
    global stage
    stage = 'encryption'
    if os.path.lexists(target):
        raise FileExistsError()
    with tempfile.NamedTemporaryFile(dir=DEST, prefix='.partial-', delete=False) as output:
        tmp = Path(output.name)
        try:
            run([str(TOOLS / 'age'), '-r', recipient, str(archive)], stdout=output)
            output.flush()
            os.fsync(output.fileno())
            require(tmp.stat().st_size > archive.stat().st_size)
            os.chown(tmp, 0, DEST.stat().st_gid)
            tmp.chmod(0o640)
            state = DEST / '.state'
            state.mkdir(mode=0o700, exist_ok=True)
            require(state.resolve() == state and not stat.S_IMODE(state.stat().st_mode) & 0o077)
            receipt = [target.name, digest(tmp), digest(archive) if check else None]
            with (state / 'next.json').open('w') as pending:
                json.dump(receipt, pending)
                pending.flush()
                os.fsync(pending.fileno())
            os.replace(state / 'next.json', state / 'latest.json')
            os.link(tmp, target)  # Atomic publication without replacing an existing day.
        finally:
            tmp.unlink(missing_ok=True)


def main(test):
    global stage
    os.umask(0o077)
    require(os.geteuid() == 0 and APP.resolve() == APP and DEST.resolve() == DEST)
    os.chdir(APP)
    require(run(['findmnt', '-no', 'FSTYPE', '-T', '/run']).strip() == b'tmpfs')
    require(DEST.stat().st_uid == 0 and stat.S_IMODE(DEST.stat().st_mode) == 0o750)
    require((APP / '.env').stat().st_uid == 0 and stat.S_IMODE((APP / '.env').stat().st_mode) == 0o600)
    recipient = (TOOLS / 'recipient').read_text().strip()
    require(re.fullmatch('age1pq1[a-z0-9]{1800,2200}', recipient))
    today = dt.datetime.now(dt.timezone.utc).date()
    target = DEST / f'denoti-{today}.tar.age'
    receipt = DEST / '.state/latest.json'
    with open('/run/denoti-deploy.lock', 'a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if not target.exists():
            with tempfile.TemporaryDirectory(dir='/run', prefix='denoti-snapshot-') as folder:
                work = Path(folder)
                archive = package(work)
                if test:
                    drill(work, archive)
                publish(archive, target, recipient, test)
        stage = 'receipt'
        require(stat.S_ISREG(target.lstat().st_mode) and target.stat().st_size > 0)
        name, encrypted, plain = json.loads(receipt.read_text())
        require(name == target.name and encrypted == digest(target))
        if test:
            require(plain)
            print('SNAPSHOT=' + name)
            print('TAR_SHA256=' + plain)
        stage = 'rotation'
        prune(DEST, today)


if __name__ == '__main__':
    if sys.argv[1:] not in ([], ['--drill']):
        sys.exit(2)
    try:
        main(bool(sys.argv[1:]))
    except Exception as error:
        print(f'FAILED={stage}:{getattr(error, "returncode", 1)}', file=sys.stderr)
        sys.exit(1)
