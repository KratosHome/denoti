"""Server-side backup tests with disposable files and simulated subprocesses."""
import datetime as dt
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess as sp
import tarfile
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('backup', Path(__file__).with_name('backup.py'))
backup = importlib.util.module_from_spec(spec)
spec.loader.exec_module(backup)

CONFIG = ('.env', 'compose.yaml', 'deploy/Caddyfile', 'deploy/init.sql',
          'deploy/log-privacy.sql', 'deploy/prepare-proxy.sh', 'deploy/start.sh')
MIGRATIONS = ('migrations/001_identity.sql', 'migrations/002_trust.sql',
              'migrations/003_sync_queue.sql', 'migrations/004_app_rules.sql')
PROFILES = b'3121; 0 16401 TABLE DATA denoti profiles denoti\n'
LOGINS = b'3122; 0 16402 TABLE DATA denoti login_methods denoti\n'
TOC = b'; Archive created by pg_dump version 16\n;\n' + PROFILES + LOGINS
DUMP = b'PGDMP\x00fixture'


class BackupTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name).resolve()
        self.app = root / 'app'
        self.work = root / 'tmpfs'
        self.dest = root / 'encrypted'
        self.tools = root / 'tools'
        for folder in [self.app, self.work, self.dest, self.tools]:
            folder.mkdir()
        for name in CONFIG + MIGRATIONS + ('extra.env', 'deploy/key', 'migrations/debug.txt'):
            path = self.app / name
            path.parent.mkdir(exist_ok=True)
            path.write_bytes(name.encode())
        (self.tools / 'backup-resync.mjs').write_bytes(b'synthetic')
        change = patch.multiple(backup, APP=self.app, DEST=self.dest, TOOLS=self.tools,
                                run=self.command, stage='preflight')
        change.start()
        self.addCleanup(change.stop)
        self.toc = TOC
        self.calls = []
        self.restores = []
        self.unexpected_rows = False

    def command(self, args, **kwargs):
        self.calls.append(args)
        if 'pg_dump' in args:
            self.assertEqual(sorted(v for v in args if v.startswith('--table=')),
                             ['--table=denoti.login_methods', '--table=denoti.profiles'])
            self.assertIn('--strict-names', args)
            self.assertIn('--data-only', args)
            self.assertTrue({'-B', '--no-large-objects'}.intersection(args))
            self.assertEqual(args[args.index('-U') + 1], 'denoti')
            data = DUMP if args[-1] == 'denoti' else b'fixture'
            kwargs['stdout'].write(data)
        elif 'pg_restore' in args:
            if '--list' in args:
                self.assertIn(kwargs['stdin'].read(), (DUMP, b'fixture'))
                return self.toc
            for option in ['--data-only', '--no-owner', '--no-acl', '--single-transaction']:
                self.assertIn(option, args)
            self.assertNotIn('--disable-triggers', args)
            self.assertEqual(args[args.index('-U') + 1], 'denoti')
            self.restores.append((args[args.index('-d') + 1], kwargs['stdin'].read()))
        elif args[:3] == ['docker', 'compose', 'ps']:
            return b'a' * 64
        elif args[:2] == ['docker', 'inspect']:
            return b'sha256:' + b'b' * 64
        elif args[:2] == ['docker', 'run']:
            for option in ['--network=none', '--read-only', '--log-driver=none', '--pull=never']:
                self.assertIn(option, args)
            mounts = [v for v in args if v.startswith('type=bind,')]
            self.assertEqual(len(mounts), 1)
            self.assertIn(f'src={self.work}/socket,dst=/socket', mounts[0])
            if '--user=postgres' in args:
                self.assertTrue(any(v.startswith('/var/lib/postgresql/data:') for v in args))
                return b'c' * 64
            self.assertIn('--user=node', args)
            self.assertEqual(kwargs['input'], b'synthetic')
        elif 'psql' in args:
            query = kwargs['input']
            if b'SELECT' in query:
                for table in [b'denoti.sessions', b'denoti.devices', b'denoti.sync_queue']:
                    self.assertIn(table, query)
                return b'1\n' if self.unexpected_rows else b'0\n'
        elif args[:2] not in (['docker', 'rm'], ['docker', 'exec']):
            self.fail('Unexpected command')
        return b''

    def test_retention_uses_seven_utc_dates_across_month_and_year(self):
        today = dt.date(2026, 1, 6)
        dates = [self.dest / f'denoti-{today - dt.timedelta(days=i)}.tar.age' for i in range(9)]
        keep = [self.dest / name for name in (
            'denoti-2025-02-29.tar.age', 'denoti-2026-01-07.tar.age',
            'denoti-2025-01-01.tar.age.part', '.partial-1', 'other.tar.age')]
        for path in dates + keep:
            path.touch()
        os.utime(dates[6], (0, 0))
        link = self.dest / 'denoti-2025-01-02.tar.age'
        link.symlink_to(dates[0])
        folder = self.dest / 'denoti-2025-01-03.tar.age'
        folder.mkdir()
        backup.prune(self.dest, today)
        self.assertCountEqual(self.dest.iterdir(), dates[:7] + keep + [link, folder])

    def test_toc_rejects_extra_missing_and_duplicate_entries(self):
        backup.validate_toc(TOC)
        backup.validate_toc(LOGINS + PROFILES)
        for toc in [b'', PROFILES, LOGINS, TOC + LOGINS, TOC.replace(b'denoti profiles', b'public profiles'),
                    TOC + b'3142; 0 0 BLOB 9001 postgres\n', TOC + b'unrecognized\n',
                    *[TOC + PROFILES.replace(b'profiles', table)
                      for table in [b'devices', b'sessions', b'sync_queue']]]:
            with self.subTest(toc=toc), self.assertRaises(RuntimeError):
                backup.validate_toc(toc)

    def test_package_contains_only_declared_regular_files(self):
        archive = backup.package(self.work)
        with tarfile.open(archive, 'r:') as tar:
            self.assertCountEqual(tar.getnames(), CONFIG + MIGRATIONS + ('metadata.dump',))
            for entry in tar:
                self.assertTrue(entry.isfile())
                expected = DUMP if entry.name == 'metadata.dump' else entry.name.encode()
                self.assertEqual(tar.extractfile(entry).read(), expected)

    def test_package_rejects_extra_migration_links_and_empty_files(self):
        unexpected = self.app / 'migrations/005_pending.sql'
        unexpected.write_bytes(b'not yet reviewed')
        with self.assertRaises(RuntimeError):
            backup.package(self.work)
        unexpected.unlink()
        env = self.app / '.env'
        env.unlink()
        env.symlink_to(self.app / 'extra.env')
        with tempfile.TemporaryDirectory() as work, self.assertRaises(RuntimeError):
            backup.package(Path(work))
        env.unlink()
        env.touch()
        with tempfile.TemporaryDirectory() as work, self.assertRaises(RuntimeError):
            backup.package(Path(work))

    def test_unexpected_dump_stops_before_archiving(self):
        self.toc += PROFILES.replace(b'profiles', b'sync_queue')
        with self.assertRaises(RuntimeError):
            backup.package(self.work)
        self.assertFalse((self.work / 'snapshot.tar').exists())
        self.assertEqual(list(self.dest.iterdir()), [])

    def test_drill_restores_archive_then_fixture_in_isolation(self):
        archive = backup.package(self.work)
        (self.work / 'metadata.dump').write_bytes(b'stale')
        backup.drill(self.work, archive)
        self.assertEqual(self.restores, [('denoti_restore_test', DUMP), ('denoti_resync_test', b'fixture')])
        self.assertEqual([args[-1] for args in self.calls if '--user=node' in args], ['seed', 'verify'])
        self.assertEqual(self.calls[-1], ['docker', 'rm', '-f', 'c' * 64])

    def test_drill_cleans_up_if_private_state_was_restored(self):
        self.unexpected_rows = True
        with self.assertRaises(RuntimeError):
            backup.drill(self.work, backup.package(self.work))
        self.assertFalse(any('--user=node' in args for args in self.calls))
        self.assertEqual(self.calls[-1], ['docker', 'rm', '-f', 'c' * 64])

    def test_encryption_failure_or_short_output_does_not_publish(self):
        archive = backup.package(self.work)
        target = self.dest / 'denoti-2026-01-01.tar.age'
        old = self.dest / 'denoti-2025-12-31.tar.age'
        old.write_bytes(b'old')
        for failure in [sp.CalledProcessError(1, 'age'), None]:
            def encrypt(args, stdout):
                stdout.write(b'partial')
                if failure:
                    raise failure

            with patch.object(backup, 'run', encrypt), self.assertRaises((sp.CalledProcessError, RuntimeError)):
                backup.publish(archive, target, 'recipient')
            self.assertEqual(list(self.dest.iterdir()), [old])
            self.assertEqual(old.read_bytes(), b'old')

    def test_publish_is_private_and_never_replaces_a_day_or_its_receipt(self):
        archive = backup.package(self.work)
        target = self.dest / 'denoti-2026-01-01.tar.age'
        output = b'X' * (archive.stat().st_size + 128)

        def encrypt(args, stdout):
            self.assertEqual(args, [str(self.tools / 'age'), '-r', 'recipient', str(archive)])
            stdout.write(output)

        with patch.object(backup, 'run', encrypt), patch.object(backup.os, 'chown') as chown:
            backup.publish(archive, target, 'recipient', check=True)
            self.assertEqual(chown.call_args.args[1:], (0, self.dest.stat().st_gid))
            self.assertEqual(target.stat().st_mode & 0o777, 0o640)
            state = self.dest / '.state'
            self.assertEqual(state.stat().st_mode & 0o777, 0o700)
            expected = [target.name, hashlib.sha256(output).hexdigest(),
                        hashlib.sha256(archive.read_bytes()).hexdigest()]
            self.assertEqual(json.loads((state / 'latest.json').read_text()), expected)
            output = b'Y' * len(output)
            with self.assertRaises(FileExistsError):
                backup.publish(archive, target, 'recipient')
        self.assertCountEqual(self.dest.iterdir(), [target, state])
        self.assertEqual(target.read_bytes(), b'X' * len(output))
        self.assertEqual(json.loads((state / 'latest.json').read_text()), expected)

    def test_receipt_error_does_not_publish_or_replace_previous_receipt(self):
        archive = backup.package(self.work)
        target = self.dest / 'denoti-2026-01-01.tar.age'
        state = self.dest / '.state'
        state.mkdir(mode=0o700)
        previous = state / 'latest.json'
        previous.write_bytes(b'prior check')

        def encrypt(args, stdout):
            stdout.write(b'X' * (archive.stat().st_size + 128))

        with patch.object(backup, 'run', encrypt), patch.object(backup.os, 'chown'), \
                patch.object(backup.os, 'replace', side_effect=OSError), self.assertRaises(OSError):
            backup.publish(archive, target, 'recipient')
        self.assertEqual(list(self.dest.iterdir()), [state])
        self.assertEqual(previous.read_bytes(), b'prior check')


if __name__ == '__main__':
    unittest.main()
