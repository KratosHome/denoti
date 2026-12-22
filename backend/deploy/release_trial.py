"""Rehearse the API transition and rollback using only disposable Docker resources."""
from contextlib import ExitStack
from pathlib import Path
import re
import secrets
import subprocess as sp

import release_transition

DB_START = """
    umask 077
    export PGDATA=/var/lib/postgresql/data/trial
    initdb --no-locale -E UTF8 -U postgres --auth-local=trust --auth-host=reject >/dev/null
    printf '%s\\n' 'local all postgres trust' 'host denoti denoti all scram-sha-256' > "$PGDATA/pg_hba.conf"
    exec timeout 600 postgres -c listen_addresses='*' -c unix_socket_directories=/tmp -c shared_buffers=32MB
"""
DB_WAIT = """
    for i in $(seq 1 60); do
        pg_isready -q -h /tmp -U postgres && exit 0
        sleep 0.5
    done
    exit 1
"""
API_WAIT = b"""
    for (let i = 0; i < 60; i++) {
      try {
        if ((await fetch('http://127.0.0.1:8787/healthz', {signal: AbortSignal.timeout(1000)})).ok) break;
      } catch {}
      await new Promise(resolve => setTimeout(resolve, 250));
    }
"""


def _docker(*args, data=b'', timeout=20):
    try:
        return sp.run(['docker', *args], input=data, stdout=sp.PIPE, stderr=sp.DEVNULL,
                      timeout=timeout, check=True).stdout.strip()
    except (OSError, sp.SubprocessError):
        raise RuntimeError('Trial Docker command failed') from None


def _identifier(raw):
    if not re.fullmatch(rb'[0-9a-f]{64}', raw):
        raise ValueError('Unexpected Docker resource ID')
    return raw.decode('ascii')


def trial(db_image: str, previous: str, candidate: str, checker: Path) -> None:
    if not all(re.fullmatch(r'sha256:[0-9a-f]{64}', image) for image in (db_image, previous, candidate)):
        raise ValueError('Expected immutable image IDs')
    marker, password = secrets.token_hex(16), secrets.token_hex(32)
    network = 'denoti-trial-' + marker
    database_url = f'postgresql://denoti:{password}@trial-db:5432/denoti'
    probe = (f"if (process.env.DATABASE_URL !== '{database_url}') process.exit(1);\n".encode()
             + API_WAIT + checker.read_bytes())

    def start(stack, *args):
        cid = _identifier(_docker('create', '--pull=never', '--network', network, '--read-only',
                                  '--cap-drop=ALL', '--security-opt=no-new-privileges',
                                  '--log-driver=none', '--pids-limit=128', '--memory=512m', *args))
        stack.callback(_docker, 'rm', '-fv', cid)
        _docker('start', cid)
        return cid

    with ExitStack() as resources:
        net_id = _identifier(_docker('network', 'create', '--internal', network))
        resources.callback(_docker, 'network', 'rm', net_id)
        db = start(resources, '--user=postgres', '--network-alias=trial-db',
                   '--tmpfs', '/var/lib/postgresql/data:rw,nosuid,nodev,size=384m,mode=1777',
                   '--tmpfs', '/tmp:rw,nosuid,nodev,size=16m,mode=1777',
                   '--entrypoint=/bin/sh', db_image, '-ec', DB_START)
        _docker('exec', db, 'sh', '-ec', DB_WAIT, timeout=40)

        def query(database, sql):
            return _docker('exec', '-i', db, 'psql', '-XqAtw', '-v', 'ON_ERROR_STOP=1',
                           '-h', '/tmp', '-U', 'postgres', '-d', database, data=sql.encode())

        query('postgres', f"""
            CREATE ROLE denoti LOGIN PASSWORD '{password}' NOSUPERUSER NOCREATEDB NOCREATEROLE;
            CREATE DATABASE denoti;
            REVOKE ALL ON DATABASE denoti FROM PUBLIC;
            GRANT CONNECT, CREATE ON DATABASE denoti TO denoti;
        """)
        query('denoti', f"""
            CREATE SCHEMA trial;
            CREATE TABLE trial.keep (value text PRIMARY KEY);
            INSERT INTO trial.keep VALUES ('{marker}');
        """)
        snapshot = 'SELECT system_identifier, value FROM pg_control_system(), trial.keep;'
        original = query('denoti', snapshot)
        if not re.fullmatch(rb'[0-9]+\|' + marker.encode(), original):
            raise RuntimeError('Trial database not initialized')

        api = resources.enter_context(ExitStack())
        current = None
        attempts = 0
        passed = []

        def activate(image):
            nonlocal current, attempts
            attempts += 1
            api.close()
            current = start(api, '--user=node', '--env', 'DATABASE_URL=' + database_url, image)

        def verify(image):
            if _docker('inspect', '--format={{.Image}}', current) != image.encode():
                raise RuntimeError('Unexpected trial image')
            _docker('exec', '-i', current, 'node', '--input-type=module', '-', data=probe, timeout=45)
            if query('denoti', snapshot) != original:
                raise RuntimeError('Trial database changed')
            passed.append(image)
            if attempts == 2:
                raise RuntimeError('Intentional post-deployment failure')

        activate(previous)
        verify(previous)
        try:
            release_transition.switch(previous, candidate, activate, verify)
        except release_transition.RolledBack:
            if passed == [previous, candidate, previous]:
                return
            raise RuntimeError('Trial image failed verification') from None
        raise RuntimeError('Expected trial rollback')
