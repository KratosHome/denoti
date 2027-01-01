"""Offline tests. SSH and age are always replaced with local fixture processes."""
import contextlib
import datetime as dt
import fcntl
import hashlib
import importlib.util
import io
import os
from pathlib import Path
import shlex
import subprocess as sp
import sys
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('pull', Path(__file__).with_name('backup-pull.py'))
pull = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pull)

HOST = 'test@192.0.2.1'
DAY = dt.date(2026, 1, 5)
TAR = bytes(range(256)) * 520
DIGEST = hashlib.sha256(TAR).hexdigest()
GOOD = b'OK' + TAR
POPEN = sp.Popen


def name(offset):
    return f'denoti-{DAY - dt.timedelta(days=offset)}.tar.age'


def save(path, data=GOOD):
    path.write_bytes(data)
    path.chmod(0o600)
    return path


class BackupPullTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        home = Path(temp.name)
        self.base = home / 'Application Support/DenotiBackups'
        self.archives = self.base / 'archives'
        self.remote = home / 'server'
        self.identity = home / '.config/denoti/backup.agekey'
        for folder in [self.base, self.archives, self.remote, self.identity.parent]:
            folder.mkdir(parents=True, mode=0o700)
        self.hosts = save(self.base / 'known_hosts', b'pin')
        save(self.identity, b'fixture')
        self.original = save(self.remote / name(0))
        self.old = save(self.archives / name(14))
        self.downloads = []
        self.listing = self.transfer = None
        for change in (patch.multiple(pull, HOME=home, BASE=self.base),
                       patch.object(pull.sp, 'Popen', self.offline)):
            change.start()
            self.addCleanup(change.stop)

    def offline(self, args, **options):
        if args[0] == '/usr/bin/ssh':
            self.assertEqual(args[-2], HOST)
            for option in ['-T', 'UseKeychain=yes', 'BatchMode=yes', 'ForwardAgent=no',
                           f'IdentityFile="{pull.HOME}/.ssh/id_ed25519"', 'IdentitiesOnly=yes',
                           'PreferredAuthentications=publickey', 'HostKeyAlgorithms=ssh-ed25519',
                           'ClearAllForwardings=yes', 'StrictHostKeyChecking=yes',
                           f'UserKnownHostsFile="{self.hosts}"', 'GlobalKnownHostsFile=/dev/null']:
                self.assertIn(option, args)
            command = args[-1].replace(pull.REMOTE, shlex.quote(str(self.remote)))
            if 'sha256sum' in command:
                command = self.listing or command.replace('sha256sum', 'shasum -a 256')
            else:
                self.downloads.append(command.split()[-1])
                command = self.transfer or command
            return POPEN(['/bin/sh', '-c', command], **options)
        self.assertEqual(args[:-1], ['/opt/homebrew/bin/age', '-d', '-i', str(self.identity)])
        # Like age, a decoder may write partial bytes before it reports failure.
        return POPEN([sys.executable, '-IB', '-c',
                      'import sys; data = open(sys.argv[1], "rb").read(); '
                      'sys.stdout.buffer.write(data[2:]); sys.exit(data[:2] != b"OK")',
                      args[-1]], **options)

    def test_catch_up_verify_then_repeat_and_prune_by_utc_date(self):
        save(self.remote / name(5))
        keep = save(self.archives / name(13))
        os.utime(keep, (0, 0))
        unrelated = [save(self.archives / other) for other in
                     ['denoti-2023-02-29.tar.age', 'test.tar.age', name(-1), name(20) + '.part']]
        link = self.archives / name(15)
        link.symlink_to(keep)
        self.assertEqual(pull.pull([HOST, '--verify', name(0), DIGEST], DAY), 3)
        self.assertEqual(pull.pull([HOST], DAY), 3)
        self.assertEqual(self.downloads, [name(0), name(5)])
        self.assertEqual((self.archives / name(0)).read_bytes(), GOOD)
        self.assertEqual((self.archives / name(0)).stat().st_mode & 0o777, 0o600)
        self.assertFalse(self.old.exists())
        self.assertTrue(link.is_symlink() and keep.exists() and all(p.exists() for p in unrelated))

    def assert_cli(self, args, status, output='MAC_PULL=fail\n'):
        class Clock(dt.datetime):
            @classmethod
            def now(cls, tz):
                self.assertIs(tz, dt.timezone.utc)
                return cls.combine(DAY, dt.time(), tz)

        stdout, stderr = io.StringIO(), io.StringIO()
        with patch.object(pull.dt, 'datetime', Clock), patch.object(pull.os, 'umask'):
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                self.assertEqual(pull.main(args), status)
        self.assertEqual(stdout.getvalue(), output)
        self.assertEqual(stderr.getvalue(), '')

    def test_cli_success_and_existing_archive_match(self):
        success = 'MAC_FILES=1\nMAC_DECRYPT=pass\n'
        self.assert_cli([HOST], 0, success)
        self.assert_cli([HOST, '--verify', name(0), DIGEST], 0, success + 'MAC_MATCH=pass\n')
        self.assert_cli([HOST, '--verify', name(0), '0' * 64], 1)
        self.assertEqual(self.downloads, [name(0)])

    def test_cli_distinguishes_transfer_and_archive_checks(self):
        self.transfer = 'printf OKpartial; exit 1'
        self.assert_cli([HOST], 1)
        self.transfer = 'printf OKwrong'
        self.assert_cli([HOST], 65)
        self.transfer = None
        save(self.original, b'NO' + TAR)
        self.assert_cli([HOST], 65)
        self.assert_cli([HOST, '--verify', name(0), DIGEST], 1)
        self.assertEqual(list(self.archives.iterdir()), [self.old])

    def test_cli_rejects_changed_or_unsafe_archive(self):
        path = save(self.archives / name(0), b'OKdifferent')
        self.assert_cli([HOST], 65)
        path.chmod(0o644)
        self.assert_cli([HOST], 65)
        self.assertEqual(self.downloads, [])
        self.assertTrue(self.old.exists())

    def test_cli_checks_retained_archive_missing_from_server(self):
        save(self.archives / name(0))
        save(self.archives / name(1), b'NOinvalid')
        self.assert_cli([HOST], 65)
        self.assertEqual(self.downloads, [])
        self.assertTrue(self.old.exists())

    def test_cli_timeout_and_launch_errors(self):
        for error, status in [(TimeoutError('secret'), 75),
                              (sp.TimeoutExpired(['secret'], 2), 75),
                              (FileNotFoundError('secret'), 1)]:
            with self.subTest(error=type(error)), patch.object(pull, 'stream', side_effect=error):
                self.assert_cli([HOST], status)
                self.assert_cli([HOST, '--verify', name(0), DIGEST], 1)

    def test_lock_timestamp_records_start_before_inventory(self):
        lock = save(self.base / '.pull.lock', b'')
        os.utime(lock, (0, 0))
        self.listing = 'exit 1'
        with patch.object(pull.os, 'utime', wraps=os.utime) as touch:
            self.assert_cli([HOST], 1)
            touch.assert_called_once()
        self.assertGreater(lock.stat().st_mtime, 0)

    def test_busy_or_unsafe_lock_never_touches_file(self):
        lock = save(self.base / '.pull.lock', b'')
        os.utime(lock, (0, 0))
        with patch.object(pull, 'inventory') as inventory:
            with lock.open('r+b') as current:
                fcntl.flock(current, fcntl.LOCK_EX)
                self.assert_cli([HOST], 1)
                self.assertEqual(lock.stat().st_mtime, 0)
            lock.chmod(0o644)
            self.assert_cli([HOST], 1)
            self.assertEqual(lock.stat().st_mtime, 0)
            lock.unlink()
            os.utime(self.old, (0, 0))
            os.link(self.old, lock)
            self.assert_cli([HOST], 1)
            self.assertEqual(self.old.stat().st_mtime, 0)
            inventory.assert_not_called()

    def test_repair_only_corrupt_local_copy(self):
        path = save(self.archives / name(0), b'bad')
        self.assertEqual(pull.pull([HOST], DAY), 1)
        self.assertEqual(path.read_bytes(), GOOD)
        save(self.original, b'OKchanged')
        with self.assertRaises(ValueError):
            pull.pull([HOST], DAY)
        self.assertEqual(path.read_bytes(), GOOD)

    def test_failed_verification_never_publishes_or_prunes(self):
        for args in [[HOST, '--verify', name(0), '0' * 64], [HOST, '--verify', name(1), DIGEST]]:
            with self.assertRaises(ValueError):
                pull.pull(args, DAY)
        save(self.original, b'NO' + TAR)
        with self.assertRaises(sp.CalledProcessError):
            pull.pull([HOST, '--verify', name(0), DIGEST], DAY)
        self.assertEqual(list(self.archives.iterdir()), [self.old])

    def test_download_failure_preserves_original_and_removes_temp(self):
        path = save(self.archives / name(0), b'damaged')
        for self.transfer in ['printf OKwrong', 'printf OKpartial; exit 1']:
            with self.assertRaises((ValueError, sp.CalledProcessError)):
                pull.pull([HOST], DAY)
            self.assertEqual(path.read_bytes(), b'damaged')
            self.assertCountEqual(self.archives.iterdir(), [self.old, path])

    def test_empty_bad_or_oversize_inventory(self):
        for self.listing in [':', f'echo "{DIGEST}  ../file"', 'head -c 5000 /dev/zero']:
            with self.assertRaises(ValueError):
                pull.pull([HOST], DAY)
        self.assertTrue(self.old.exists())
        self.assertEqual(self.downloads, [])

    def test_active_lock_insecure_files_and_bad_inputs(self):
        with (self.base / '.pull.lock').open('w') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            with self.assertRaises(BlockingIOError):
                pull.pull([HOST], DAY)
        for args in [['-x@192.0.2.1'], [HOST + ';true'], [HOST, '--verify', '../file', DIGEST]]:
            with self.assertRaises(ValueError):
                pull.pull(args, DAY)
        (self.archives / name(0)).symlink_to(self.old)
        with self.assertRaises(ValueError):
            pull.pull([HOST], DAY)
        self.identity.chmod(0o644)
        with self.assertRaises(ValueError):
            pull.pull([HOST], DAY)
        self.assertTrue(self.old.exists())
        self.assertEqual(self.downloads, [])

    def test_timeout_and_redacted_failure(self):
        self.listing = 'exec sleep 5'
        with patch.object(pull, 'TIMEOUT', 0.1), self.assertRaises(TimeoutError):
            pull.pull([HOST], DAY)
        self.listing = 'echo sensitive; echo sensitive >&2; exit 1'
        stdout = io.StringIO()
        with contextlib.redirect_stdout(stdout), patch.object(pull.os, 'umask'):
            self.assertEqual(pull.main([HOST]), 1)
        self.assertEqual(stdout.getvalue(), 'MAC_PULL=fail\n')
        self.assertTrue(self.old.exists())


if __name__ == '__main__':
    unittest.main()
