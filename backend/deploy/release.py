#!/usr/bin/python3
"""Pull a verified main commit. Only the API container may be replaced."""
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess as sp
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import release_gate
import release_source
import release_transition
import release_trial

REPO = 'KratosHome/denoti'
REPO_ID = 1498979586
APP = Path('/opt/denoti/backend')
DATA = Path('/var/lib/denoti-release')
HOST = Path('/etc/denoti-monitor/host')
LOCK = Path('/run/denoti-deploy.lock')
API = 'denoti-api:latest'
PRIOR = 'denoti-release:previous'
BUILD = 'denoti-release:candidate'
SOURCES = ('src', 'package.json', 'package-lock.json', 'tsconfig.json')
IMAGE = re.compile('sha256:[a-f0-9]{64}')
step = 'start'


def require(ok):
    if not ok:
        raise RuntimeError()


def phase(name):
    global step
    step = name
    print('PHASE=' + name, flush=True)


def execute(*args, data=b'', timeout=45):
    # Never forward build, Compose, database or connection diagnostics.
    return sp.run(args, input=data, stdout=sp.PIPE, stderr=sp.DEVNULL,
                  timeout=timeout, check=True).stdout.decode().strip()


def write(name, obj):
    with tempfile.NamedTemporaryFile(dir=DATA, delete=False) as tmp:
        tmp.write(json.dumps(obj, sort_keys=True).encode())
        tmp.flush()
        os.fsync(tmp.fileno())
    os.replace(tmp.name, DATA / name)
    fd = os.open(DATA, os.O_DIRECTORY | os.O_RDONLY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def read(name):
    path = DATA / name
    return json.loads(path.read_bytes()) if path.exists() else {}


def container(service):
    cid = execute('docker', 'compose', 'ps', '-q', service)
    require(re.fullmatch('[a-f0-9]{64}', cid))
    return cid


def image(name):
    ident = execute('docker', 'inspect', '--format={{.Image}}', container(name))
    require(IMAGE.fullmatch(ident))
    return ident


def protected():
    db = container('db')
    volume = execute('docker', 'inspect', '-f',
                     '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql/data"}}{{.Name}}{{end}}{{end}}', db)
    require(volume == 'denoti_db-data')
    return db, container('proxy'), volume, hashlib.sha256((APP / '.env').read_bytes()).digest()


def verify(image_id, snapshot):
    require(image('api') == image_id and protected() == snapshot)
    execute('docker', 'compose', 'exec', '-T', 'api', 'node', '--input-type=module', '-',
            data=(APP / 'deploy/check-api.mjs').read_bytes(), timeout=75)
    execute('/bin/bash', 'deploy/check-https.sh', HOST.read_text().strip(), '--loopback', timeout=90)


def activate(image_id):
    require(IMAGE.fullmatch(image_id))
    execute('docker', 'image', 'tag', image_id, API)
    execute('docker', 'compose', 'up', '--no-deps', '--no-build', '--pull', 'never',
            '--force-recreate', '--wait', '--wait-timeout', '100', 'api', timeout=150)


def build(source, revision):
    execute('docker', 'build', '--quiet', '--pull', '--label',
            'org.opencontainers.image.revision=' + revision, '--tag', BUILD, str(source), timeout=720)
    ident = execute('docker', 'image', 'inspect', '--format={{.Id}}', BUILD)
    require(IMAGE.fullmatch(ident))
    return ident


def copy_source(source, target):
    # Only ordinary build inputs. Never move .env, SQL, compose files or root helpers.
    for name in SOURCES:
        src, dst = source / name, target / name
        require(not src.is_symlink() and not dst.is_symlink())
        with tempfile.TemporaryDirectory(dir=target) as folder:
            new = Path(folder) / 'new'
            if name == 'src':
                shutil.copytree(src, new)
                if dst.exists():
                    dst.rename(Path(folder) / 'old')
            else:
                shutil.copy2(src, new)
            new.replace(dst)


def recover(txn, snapshot):
    phase('recover')
    old = txn['old']
    activate(old)
    verify(old, snapshot)
    copy_source(DATA / 'previous', APP)
    require(release_source.fingerprint(APP) == txn['before'])
    write('state.json', dict(txn['state'], rejected=txn['revision']))
    (DATA / 'pending.json').unlink()


def promote(revision, source, fingerprint, old, new, snapshot, state):
    phase('prepare')
    require(old != new and protected() == snapshot and image('api') == old)
    verify(old, snapshot)
    previous = DATA / 'previous'
    previous.mkdir(mode=0o700, exist_ok=True)
    copy_source(APP, previous)
    execute('docker', 'image', 'tag', old, PRIOR)
    txn = dict(old=old, before=release_source.fingerprint(APP), revision=revision, state=state)
    # Recheck after the build, isolated drill and last live preflight.
    phase('confirm')
    require(release_gate.verified(REPO, REPO_ID, revision))
    write('pending.json', txn)

    def check(ident):
        verify(ident, snapshot)
        if ident == new:
            copy_source(source, APP)
            require(release_source.fingerprint(APP) == fingerprint)
            write('state.json', dict(revision=revision, image=new, previous=old,
                                     fingerprint=fingerprint, checked=revision))
        else:
            copy_source(previous, APP)
            require(release_source.fingerprint(APP) == txn['before'])
            write('state.json', dict(state, rejected=revision))

    phase('promote')
    try:
        release_transition.switch(old, new, activate, check)
    except release_transition.RolledBack:
        (DATA / 'pending.json').unlink()
        phase('rolled_back')
        raise
    (DATA / 'pending.json').unlink()
    print('DEPLOYED=' + revision)
    print('API_HEALTH=pass\nHTTPS=pass\nPOSTGRES_PROXY_ENV=unchanged')


def poll(expected=None):
    if (DATA / 'pending.json').exists():
        recover(read('pending.json'), protected())
        raise RuntimeError('Previous release interrupted')
    phase('discover')
    state = read('state.json')
    revision = release_gate.latest(REPO, REPO_ID)
    if expected:
        require(revision == expected)
    if not revision or revision == state.get('rejected'):
        require(not expected)
        return
    require(re.fullmatch('[a-f0-9]{40}', revision))
    if revision == state.get('checked'):
        if expected:
            require(state['revision'] == expected)
            verify(state['image'], protected())
            print('DEPLOYED=' + revision)
        return
    phase('ci')
    require(release_gate.verified(REPO, REPO_ID, revision))
    print('CI_MAIN=pass')
    phase('source')
    with tempfile.TemporaryDirectory(dir=DATA, prefix='context-') as tmp:
        source = Path(tmp)
        fingerprint = release_source.fetch(REPO, revision, source, APP, HERE / 'denoti-release.yml')
        old = image('api')
        current = release_source.fingerprint(APP)
        if state.get('image'):
            require(state['image'] == old and state['fingerprint'] == current)
            if current == fingerprint:
                write('state.json', dict(state, checked=revision))
                print('RUNTIME=unchanged')
                return
        require(execute('docker', 'image', 'inspect', '--format={{.Id}}', API) == old)
        require(shutil.disk_usage('/var/lib/docker').free > 5 * 1024 ** 3)
        snapshot = protected()
        phase('build')
        new = build(source, revision)
        phase('trial')
        release_trial.trial(image('db'), old, new, APP / 'deploy/check-api.mjs')
        print('ISOLATED_ROLLBACK=pass\nMIGRATIONS=pass')
        promote(revision, source, fingerprint, old, new, snapshot, state)


def main(args):
    os.umask(0o077)
    require(os.geteuid() == 0 and APP.resolve() == APP and DATA.resolve() == DATA)
    require(len(args) == 0 or (len(args) == 2 and args[0] == '--first'
                               and re.fullmatch('[0-9a-f]{40}', args[1])))
    os.chdir(APP)
    for path, mode in ((APP, 0o700), (DATA, 0o700), (APP / '.env', 0o600)):
        require(path.resolve() == path and path.stat().st_uid == 0 and path.stat().st_mode & 0o777 == mode)
    with LOCK.open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        poll(args[1] if args else None)


if __name__ == '__main__':
    def interrupted(*_):
        raise InterruptedError()

    for sig in (signal.SIGINT, signal.SIGHUP, signal.SIGTERM):
        signal.signal(sig, interrupted)
    try:
        main(sys.argv[1:])
    except Exception:
        print('RELEASE_FAILED=' + step, file=sys.stderr)
        sys.exit(1)
