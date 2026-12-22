"""Stage a bounded, commit-specific GitHub archive without extracting its paths."""
import gzip
import hashlib
import http.client
import os
from pathlib import Path
import re
import stat
import tarfile
import tempfile
import time

ROOT_FILES = {'Dockerfile', '.dockerignore', 'package.json', 'package-lock.json', 'tsconfig.json'}
MIGRATIONS = {'migrations/001_identity.sql', 'migrations/002_trust.sql',
              'migrations/003_sync_queue.sql', 'migrations/004_app_rules.sql'}
PINNED = MIGRATIONS | {'Dockerfile', '.dockerignore', 'compose.yaml', 'deploy/Caddyfile', 'deploy/init.sql'}
WORKFLOW = '.github/workflows/denoti-release.yml'
SOURCE = re.compile(r'src/(?:[a-zA-Z0-9_-][a-zA-Z0-9._-]*/)*[a-zA-Z0-9_-][a-zA-Z0-9._-]*\.ts')
MAX_DOWNLOAD = 256 * 1024 * 1024
MAX_EXPANDED = 512 * 1024 * 1024
MAX_FILES = 20000
MAX_SOURCE = 16 * 1024 * 1024
CHUNK = 128 * 1024


def _require(ok):
    if not ok:
        raise ValueError('Untrusted release source')


def _download(repo, sha, out):
    deadline = time.monotonic() + 120
    connection = http.client.HTTPSConnection('codeload.github.com', timeout=15)
    try:
        connection.request('GET', f'/{repo}/tar.gz/{sha}', headers={'User-Agent': 'Denoti-release'})
        response = connection.getresponse()
        size = response.length
        _require(response.status == 200 and (size is None or 0 < size <= MAX_DOWNLOAD))
        while chunk := response.read1(CHUNK):
            _require(time.monotonic() < deadline and out.tell() + len(chunk) <= MAX_DOWNLOAD)
            out.write(chunk)
        _require(out.tell() and (size is None or out.tell() == size))
    finally:
        connection.close()


def _runtime(name):
    if name.startswith('migrations/') and name.endswith('.sql'):
        _require(name in MIGRATIONS)
    if name.startswith('src/') and name.endswith('.ts'):
        _require(SOURCE.fullmatch(name))
        return True
    return name in ROOT_FILES or name in MIGRATIONS


def _read(path):
    info = path.lstat()
    _require(stat.S_ISREG(info.st_mode) and info.st_size <= MAX_SOURCE)
    return path.read_bytes()


def _pinned(baseline, workflow):
    for folder in (baseline, baseline / 'migrations', baseline / 'deploy'):
        _require(stat.S_ISDIR(folder.lstat().st_mode))
    _require({str(p.relative_to(baseline)) for p in (baseline / 'migrations').rglob('*.sql')} == MIGRATIONS)
    return {WORKFLOW: _read(workflow), **{'backend/' + f: _read(baseline / f) for f in PINNED}}


def _hash(files):
    _require(ROOT_FILES | MIGRATIONS | {'src/cli.ts', 'src/main.ts'} <= files.keys())
    digest = hashlib.sha256()
    for name, data in sorted(files.items()):
        digest.update(name.encode('utf-8') + b'\0' + hashlib.sha256(data).digest())
    return digest.hexdigest()


def fingerprint(folder: Path) -> str:
    """Hash runtime names and bytes only. Never include the deployment's .env."""
    _require(stat.S_ISDIR(folder.lstat().st_mode))
    files = {name: _read(folder / name) for name in ROOT_FILES}
    total = sum(map(len, files.values()))
    for tree in ('src', 'migrations'):
        root = folder / tree
        _require(stat.S_ISDIR(root.lstat().st_mode))
        for path in root.rglob('*'):
            _require(not path.is_symlink())
            name = path.relative_to(folder).as_posix()
            if _runtime(name):
                files[name] = _read(path)
                total += len(files[name])
                _require(total <= MAX_SOURCE)
    return _hash(files)


def _members(archive, prefix, pinned):
    files, seen, parents = {}, {}, set()
    total = 0
    for index, member in enumerate(archive):
        parts = member.name.split('/')
        _require(index < MAX_FILES and len(parts) <= 64 and len(member.name) <= 2048
                 and parts[0] == prefix and not set(parts).intersection({'', '.', '..'})
                 and '\\' not in member.name and '\0' not in member.name and member.name not in seen
                 and member.size >= 0 and member.type in (tarfile.REGTYPE, tarfile.AREGTYPE, tarfile.DIRTYPE)
                 and member.sparse is None and not member.linkname)
        for i in range(1, len(parts)):
            parent = '/'.join(parts[:i])
            _require(seen.get(parent, True))
            parents.add(parent)
        seen[member.name] = member.isdir()
        if member.isdir():
            _require(member.size == 0)
            continue
        _require(len(parts) > 1 and member.name not in parents)
        path = '/'.join(parts[1:])
        name = path.removeprefix('backend/')
        runtime = path.startswith('backend/') and _runtime(name)
        if not runtime and path not in pinned:
            continue
        total += member.size
        _require(total <= MAX_SOURCE)
        with archive.extractfile(member) as stream:
            data = stream.read()
        _require(len(data) == member.size)
        if path in pinned:
            _require(pinned.pop(path) == data)
        if runtime:
            files[name] = data
    _require(not pinned)
    return files


def fetch(repo: str, sha: str, destination: Path, baseline: Path, workflow: Path) -> str:
    """Publish validated runtime files to an empty private build context."""
    _require(re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9_.-]{1,100}', repo)
             and repo.split('/')[1] not in ('.', '..') and re.fullmatch('[a-f0-9]{40}', sha))
    info = destination.lstat()
    _require(stat.S_ISDIR(info.st_mode) and info.st_uid == os.geteuid()
             and stat.S_IMODE(info.st_mode) == 0o700 and not any(destination.iterdir()))
    pinned = _pinned(baseline, workflow)
    prefix = repo.split('/')[1] + '-' + sha
    with tempfile.TemporaryFile() as compressed, tempfile.TemporaryFile() as raw:
        _download(repo, sha, compressed)
        compressed.seek(0)
        with gzip.GzipFile(fileobj=compressed, mode='rb') as stream:
            while chunk := stream.read(CHUNK):
                _require(raw.tell() + len(chunk) <= MAX_EXPANDED)
                raw.write(chunk)
        size = raw.tell()
        raw.seek(0)
        with tarfile.open(fileobj=raw, mode='r:') as archive:
            files = _members(archive, prefix, pinned)
            _require(archive.pax_headers.get('comment', sha) == sha)
            # Require the two end blocks. Reject malformed or concatenated archives.
            _require(size >= archive.offset + 1024 and size % 512 == 0)
            raw.seek(archive.offset)
            while chunk := raw.read(CHUNK):
                _require(not chunk.strip(b'\0'))
    result = _hash(files)
    for name, data in files.items():
        path = destination / name
        # Docker COPY preserves these modes. Only the outer build context is private.
        parent = destination
        for segment in Path(name).parent.parts:
            parent /= segment
            parent.mkdir(mode=0o755, exist_ok=True)
            parent.chmod(0o755)
        with path.open('xb') as out:
            os.fchmod(out.fileno(), 0o644)
            out.write(data)
    return result
