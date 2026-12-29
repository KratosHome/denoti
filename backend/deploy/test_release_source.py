"""Archive and build-context checks without contacting GitHub or Docker."""
import gzip
import importlib.util
import io
import os
from pathlib import Path
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import Mock, patch

spec = importlib.util.spec_from_file_location('source', Path(__file__).with_name('release_source.py'))
source = importlib.util.module_from_spec(spec)
spec.loader.exec_module(source)
SHA = 'a' * 40
PREFIX = 'denoti-' + SHA
REPO = 'example/denoti'
RUNTIME = source.ROOT_FILES | source.MIGRATIONS | {'src/cli.ts', 'src/main.ts', 'src/nested/other.ts'}


class Source(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        self.base, self.out, self.workflow = root / 'live', root / 'build', root / 'ci.yml'
        self.out.mkdir(mode=0o700)
        self.workflow.write_bytes(b'CI')
        self.files = {source.WORKFLOW: b'CI'}
        for name in RUNTIME | source.PINNED | {'.env', 'deploy/rogue.sh', 'test/test.ts', 'node_modules/a'}:
            data = name.encode()
            self.files['backend/' + name] = data
            path = self.base / name
            path.parent.mkdir(exist_ok=True, parents=True)
            path.write_bytes(data)
        self.files['notes.md'] = b'ignored'
        self.files['src/main.ts'] = b'ignored'

    def archive(self, extra=(), prefix=PREFIX, revision=SHA):
        data = io.BytesIO()
        with tarfile.open(fileobj=data, mode='w:gz', pax_headers={'comment': revision}) as archive:
            top = tarfile.TarInfo(prefix)
            top.type = tarfile.DIRTYPE
            archive.addfile(top)
            for name, body in self.files.items():
                member = tarfile.TarInfo(prefix + '/' + name)
                member.size = len(body)
                archive.addfile(member, io.BytesIO(body))
            for name, kind in extra:
                member = tarfile.TarInfo(name)
                member.type = kind
                if kind in (tarfile.SYMTYPE, tarfile.LNKTYPE):
                    member.linkname = 'backend/.env'
                archive.addfile(member)
        return data.getvalue()

    def stage(self, payload=None, repo=REPO, sha=SHA):
        if payload is None:
            payload = self.archive()
        with patch.object(source, '_download', lambda _repo, _sha, out: out.write(payload)):
            return source.fetch(repo, sha, self.out, self.base, self.workflow)

    def test_repository_archive_passes_the_same_checks_as_the_server(self):
        root = Path(__file__).resolve().parents[2]
        if not (root / '.git').exists():
            self.skipTest('Requires a Git checkout')
        # The VPS validates the whole archive, including native app assets.
        # Include only tracked files and preserve symlinks as archive entries.
        paths = subprocess.check_output(['git', 'ls-files', '-z'], cwd=root).split(b'\0')

        def download(_repo, _sha, out):
            with tarfile.open(fileobj=out, mode='w:gz', compresslevel=1, dereference=False) as archive:
                for raw in paths:
                    if raw:
                        name = os.fsdecode(raw)
                        self.assertFalse((root / name).is_symlink(), f'Symlink in release: {name}')
                        archive.add(root / name, arcname=f'{PREFIX}/{name}', recursive=False)

        with patch.object(source, '_download', download):
            result = source.fetch(REPO, SHA, self.out, root / 'backend', root / source.WORKFLOW)
        self.assertEqual(result, source.fingerprint(self.out))

    def test_context_contains_only_runtime_and_hashes_by_relative_names(self):
        mask = os.umask(0o077)
        try:
            result = self.stage()
        finally:
            os.umask(mask)
        self.assertEqual(self.out.stat().st_mode & 0o777, 0o700)
        for path in self.out.rglob('*'):
            self.assertEqual(path.stat().st_mode & 0o777, 0o755 if path.is_dir() else 0o644)
        self.assertEqual(result, source.fingerprint(self.base))
        self.assertEqual(result, source.fingerprint(self.out))
        self.assertRegex(result, '^[a-f0-9]{64}$')
        self.assertEqual({p.relative_to(self.out).as_posix() for p in self.out.rglob('*') if p.is_file()}, RUNTIME)
        (self.base / '.env').write_bytes(b'changed')
        self.assertEqual(result, source.fingerprint(self.base))
        (self.out / 'src/main.ts').write_bytes(b'changed')
        self.assertNotEqual(result, source.fingerprint(self.out))

    def test_reject_protected_changes_and_missing_runtime(self):
        for file in [source.WORKFLOW, *('backend/' + name for name in source.PINNED)]:
            with self.subTest(file=file), patch.dict(self.files, {file: b'changed'}), self.assertRaises(ValueError):
                self.stage()
        for file in [source.WORKFLOW, 'backend/migrations/004_app_rules.sql', 'backend/src/main.ts']:
            with patch.dict(self.files), self.assertRaises(ValueError):
                del self.files[file]
                self.stage()
        with patch.dict(self.files, {'backend/migrations/005_new.sql': b'one'}), self.assertRaises(ValueError):
            self.stage()
        self.assertEqual(list(self.out.iterdir()), [])

    def test_malformed_members_and_wrong_revision(self):
        for name, kind in [('backend/src/nested/other.ts', tarfile.REGTYPE),
                           ('backend/src/evil.ts', tarfile.SYMTYPE), ('notes', tarfile.LNKTYPE),
                           ('backend/src/../main.ts', tarfile.REGTYPE), ('backend//.env', tarfile.REGTYPE),
                           ('backend/src/main.ts/sub.ts', tarfile.REGTYPE), ('unrelated', tarfile.CHRTYPE)]:
            with self.subTest(path=name), self.assertRaises(ValueError):
                self.stage(self.archive([(PREFIX + '/' + name, kind)]))
        for data in [self.archive(prefix='other'), self.archive(revision='b' * 40),
                     self.archive([('/absolute', tarfile.REGTYPE)]), self.archive()[:-6],
                     gzip.compress(gzip.decompress(self.archive()) + b'x' * 512)]:
            with self.assertRaises((ValueError, OSError, EOFError)):
                self.stage(data)
        self.assertEqual(list(self.out.iterdir()), [])

    def test_invalid_destination_and_repo_never_request_an_archive(self):
        with patch.object(source, '_download') as download:
            for repo, sha in [('user/..', SHA), ('other/name/extra', SHA), (REPO, 'main'), (REPO, 'F' * 40)]:
                with self.assertRaises(ValueError):
                    source.fetch(repo, sha, self.out, self.base, self.workflow)
            self.out.chmod(0o755)
            with self.assertRaises(ValueError):
                source.fetch(REPO, SHA, self.out, self.base, self.workflow)
            self.out.chmod(0o700)
            (self.out / '.env').touch()
            with self.assertRaises(ValueError):
                source.fetch(REPO, SHA, self.out, self.base, self.workflow)
            download.assert_not_called()

    def test_limits_and_installed_symlinks(self):
        for key in ['MAX_FILES', 'MAX_EXPANDED', 'MAX_SOURCE']:
            with self.subTest(key=key), patch.object(source, key, 40 if key == 'MAX_SOURCE' else 1), self.assertRaises(ValueError):
                self.stage()
        (self.base / 'src/secret.ts').symlink_to(self.base / '.env')
        with self.assertRaises(ValueError):
            source.fingerprint(self.base)

    def test_https_download_has_bounded_size_and_no_redirects(self):
        response = Mock(status=200, length=4)
        with patch.object(source.http.client, 'HTTPSConnection') as connection, patch.object(source, 'MAX_DOWNLOAD', 4):
            connection.return_value.getresponse.return_value = response
            response.read1.side_effect = [b'data', b'']
            data = io.BytesIO()
            source._download(REPO, SHA, data)
            self.assertEqual(data.getvalue(), b'data')
            self.assertEqual(connection.call_args.args[0], 'codeload.github.com')
            self.assertEqual(connection.return_value.request.call_args.args, ('GET', f'/{REPO}/tar.gz/{SHA}'))
            for status, size, body in [(302, 4, b'test'), (200, 5, b'test!'), (200, None, b'long!'), (200, 4, b'x')]:
                response.status, response.length = status, size
                response.read1.side_effect = [body, b'']
                with self.assertRaises(ValueError):
                    source._download(REPO, SHA, io.BytesIO())


if __name__ == '__main__':
    unittest.main()
