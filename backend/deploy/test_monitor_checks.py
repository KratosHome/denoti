"""Offline tests for the read-only health checks. No network or database is used."""
import contextlib
import datetime as dt
import importlib.util
import io
import json
from pathlib import Path
import ssl
import subprocess as sp
import tempfile
import unittest
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

spec = importlib.util.spec_from_file_location('checks', Path(__file__).with_name('monitor_checks.py'))
checks = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checks)
HOST = 'sync.example.org'
NOW = int(dt.datetime(2026, 1, 1, 4, tzinfo=dt.timezone.utc).timestamp())
GIB = 1024 ** 3
GOOD = dict.fromkeys(('api', 'postgres', 'cleanup', 'tls', 'disk', 'backup'), True)


class ProbeTests(unittest.TestCase):
    def setUp(self):
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        self.folder = Path(self.stack.enter_context(tempfile.TemporaryDirectory())).resolve()
        self.receipt = self.folder / '.state/latest.json'
        self.receipt.parent.mkdir()
        self.stack.enter_context(patch.object(checks, 'BACKUPS', self.folder))
        self.archive = self.write_archive('2026-01-01')
        self.run = self.stack.enter_context(patch.object(checks.sp, 'run', side_effect=self.command))
        self.space = self.stack.enter_context(patch.object(checks.shutil, 'disk_usage',
            return_value=SimpleNamespace(total=100 * GIB, free=15 * GIB)))
        self.connect = self.stack.enter_context(patch.object(checks.socket, 'create_connection'))
        self.context = self.stack.enter_context(patch.object(checks.ssl, 'create_default_context')).return_value
        self.tls = self.context.wrap_socket.return_value.__enter__.return_value
        self.tls.getpeercert.return_value = {'notAfter': 'Jan 15 04:00:00 2026 GMT'}
        self.response()

    def write_archive(self, day):
        path = self.folder / f'denoti-{day}.tar.age'
        path.write_bytes(b'age-encryption.org/v1\n' + b'X' * 100)
        path.chmod(0o640)
        self.receipt.write_text(json.dumps([path.name, 'd' * 64, None]))
        self.receipt.chmod(0o600)
        return path

    def command(self, args, *, input, timeout, check, stdout, stderr):
        self.assertTrue(check)
        self.assertTrue(0 < timeout <= 7)
        self.assertEqual(stdout, sp.PIPE)
        self.assertEqual(stderr, sp.DEVNULL)
        if args[0] == 'docker':
            self.assertEqual(args[:8], ['docker', 'compose', 'exec', '-T', '--user', 'postgres', 'db', 'psql'])
            self.assertEqual(args[-4:], ['-U', 'denoti', '-d', 'denoti'])
            self.assertIn(b'BEGIN READ ONLY', input)
            self.assertIn(b'statement_timeout', input)
            self.assertTrue(input.endswith(b'ROLLBACK;'))
            self.assertNotRegex(input, rb'INSERT|DELETE|UPDATE|DROP|TRUNCATE|ciphertext|recipient_id|sender_id')
            if b'sync_queue' in input:
                self.assertIn(b'NOT EXISTS', input)
                self.assertIn(b"expires_at < statement_timestamp() - interval '5 minutes'", input)
                return SimpleNamespace(stdout=b't\n')
            self.assertIn(b'SELECT 1;', input)
            return SimpleNamespace(stdout=b'1\n')
        self.assertEqual(args[0], 'systemctl')
        self.assertIn(args[1], ('is-enabled', 'is-active', 'show'))
        return SimpleNamespace(stdout=b'success\n')

    def response(self, body=b'{"status":"ok"}', status=200):
        self.tls.makefile.return_value = io.BytesIO(
            f'HTTP/1.1 {status} Status\r\nContent-Length: {len(body)}\r\n\r\n'.encode() + body)

    def test_healthy_exact_thresholds_and_verified_loopback(self):
        self.assertEqual(checks.collect(HOST, NOW), GOOD)
        self.connect.assert_called_once_with(('127.0.0.1', 443), timeout=5)
        self.context.wrap_socket.assert_called_once_with(
            self.connect.return_value.__enter__.return_value, server_hostname=HOST)
        self.tls.sendall.assert_called_once_with(
            b'GET /healthz HTTP/1.1\r\nHost: sync.example.org\r\nConnection: close\r\n\r\n')
        self.assertEqual(self.run.call_count, 5)
        self.assertEqual([call.args[0] for call in self.space.call_args_list],
                         ['/', '/var/lib/docker', '/var/backups/denoti'])

    def test_tls_expiring_and_invalid_peer(self):
        self.assertEqual(checks.collect(HOST, NOW + 1), dict(GOOD, tls=False))
        self.context.wrap_socket.side_effect = ssl.SSLCertVerificationError()
        self.assertEqual(checks.collect(HOST, NOW), dict(GOOD, api=False, tls=False))

    def test_api_rejects_redirects_extra_fields_or_timeout(self):
        for body, status in [(b'{"status":"ok"}', 301), (b'{"status":"ok","secret":true}', 200)]:
            self.response(body, status)
            self.assertEqual(checks.collect(HOST, NOW), dict(GOOD, api=False))
        self.tls.sendall.side_effect = TimeoutError()
        self.assertEqual(checks.collect(HOST, NOW), dict(GOOD, api=False))

    def test_bad_hostname_skips_network(self):
        self.assertEqual(checks.collect(HOST + '\r\nX: data', NOW), dict(GOOD, api=False, tls=False))
        self.connect.assert_not_called()

    def test_insufficient_disk_bytes_or_percentage(self):
        self.space.return_value = SimpleNamespace(total=10 * GIB, free=5 * GIB)
        self.assertTrue(checks._disk())
        for total, free in [(10 * GIB, 5 * GIB - 1), (100 * GIB, 15 * GIB - 1)]:
            self.space.return_value = SimpleNamespace(total=total, free=free)
            self.assertFalse(checks._disk())

    def test_queue_overdue_and_database_timeout_report_separately(self):
        with patch.object(checks, '_query', side_effect=[b'1', b'f']):
            self.assertEqual(checks.collect(HOST, NOW), dict(GOOD, cleanup=False))
        self.response()
        with patch.object(checks, '_query', side_effect=sp.TimeoutExpired('psql', 7)):
            self.assertEqual(checks.collect(HOST, NOW), dict(GOOD, postgres=False, cleanup=False))

    def test_backup_utc_grace_period_and_future_dates(self):
        self.write_archive('2025-12-31')
        self.assertTrue(checks._backup(NOW - 1))
        self.assertFalse(checks._backup(NOW))
        self.write_archive('2026-01-02')
        self.assertFalse(checks._backup(NOW))

    def test_backup_missing_timer_or_failed_service(self):
        for target in ['is-active', 'is-enabled', 'show']:
            def failed(argv, **kwargs):
                if argv[1] != target:
                    return self.command(argv, **kwargs)
                if target == 'show':
                    return SimpleNamespace(stdout=b'exit-code')
                raise sp.CalledProcessError(3, argv)
            self.run.side_effect = failed
            self.response()
            self.assertEqual(checks.collect(HOST, NOW), dict(GOOD, backup=False))

    def test_backup_rejects_bad_receipt_or_archive(self):
        self.receipt.write_text(json.dumps([self.archive.name, 'd' * 64, 'a' * 64]))
        self.assertTrue(checks._backup(NOW))
        for fields in [[self.archive.name, 'f', None], [self.archive.name, 'b' * 64, 'f'],
                       ['../../x', 'f' * 64, None], [], None]:
            self.receipt.write_text(json.dumps(fields))
            self.assertFalse(checks._backup(NOW))
        self.write_archive('2026-01-01')
        self.archive.write_bytes(b'')
        self.assertFalse(checks._backup(NOW))
        self.archive.unlink()
        self.archive.symlink_to(self.receipt)
        self.assertFalse(checks._backup(NOW))

    def test_exceptions_never_publish_private_output(self):
        secret = 'private text'
        self.space.side_effect = OSError(secret)
        self.connect.side_effect = OSError(secret)
        self.run.side_effect = sp.CalledProcessError(1, 'cmd', output=secret, stderr=secret)
        log = io.StringIO()
        with contextlib.redirect_stderr(log), contextlib.redirect_stdout(log):
            self.assertEqual(checks.collect(HOST, NOW), dict.fromkeys(GOOD, False))
        self.assertEqual(log.getvalue(), '')


if __name__ == '__main__':
    unittest.main()
