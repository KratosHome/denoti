"""Offline Mac probes. All processes are replaced by test doubles."""
import contextlib
import datetime as dt
import importlib.util
import io
import json
import os
from pathlib import Path
import subprocess as sp
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('monitor', Path(__file__).with_name('monitor.py'))
monitor = importlib.util.module_from_spec(spec)
spec.loader.exec_module(monitor)
spec = importlib.util.spec_from_file_location('mac', Path(__file__).with_name('monitor_mac.py'))
mac = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mac)

TARGET = 'operator@192.0.2.11'
HOST = 'sync.example.org'
NOW = int(dt.datetime(2027, 1, 1, 6, tzinfo=dt.timezone.utc).timestamp())
CHECKS = dict(api=True, postgres=True, cleanup=True, tls=True, disk=True, backup=True, telegram=False)


def save(path):
    path.write_bytes(b'fixture')
    path.chmod(0o600)
    return path


class MacTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        home = Path(temp.name)
        base = home / 'Library/Application Support/DenotiMonitor'
        self.backups = home / 'Library/Application Support/DenotiBackups'
        archives = self.backups / 'archives'
        for folder in (base, self.backups, archives):
            folder.mkdir(parents=True, mode=0o700)
        self.pin = save(base / 'known_hosts')
        self.today = save(archives / 'denoti-2027-01-01.tar.age')
        self.yesterday = save(archives / 'denoti-2026-12-31.tar.age')
        self.raw = json.dumps({'at': NOW, 'checks': CHECKS}).encode()
        self.body = b'{"status":"ok"}200'
        self.status = b'  runs = 2\n  last exit code = 0\n'
        self.disabled = b'"app.other" => disabled'
        self.fail = set()
        self.called = []
        for change in [patch.multiple(mac, HOME=home, BASE=base),
                       patch.object(mac.sp, 'run', self.fake)]:
            change.start()
            self.addCleanup(change.stop)

    def fake(self, args, **kwargs):
        program = args[0]
        self.called.append(args)
        self.assertEqual(kwargs['stdin'], sp.DEVNULL)
        self.assertEqual(kwargs['stderr'], sp.DEVNULL)
        self.assertTrue(kwargs['check'])
        self.assertLessEqual(kwargs['timeout'], 15)
        if program in self.fail:
            raise sp.TimeoutExpired(args, kwargs['timeout'], stderr=b'private info')
        if program == '/usr/bin/ssh':
            self.assertEqual(args[-2:], [TARGET, 'head -c 4097 -- /var/lib/denoti-monitor/status.json'])
            for option in ['BatchMode=yes', 'UseKeychain=yes', 'ForwardAgent=no',
                           'ClearAllForwardings=yes', 'HostKeyAlgorithms=ssh-ed25519',
                           'StrictHostKeyChecking=yes', f'UserKnownHostsFile="{self.pin}"',
                           'GlobalKnownHostsFile=/dev/null', 'IdentitiesOnly=yes',
                           f'IdentityFile="{mac.HOME}/.ssh/id_ed25519"', '-T']:
                self.assertIn(option, args)
            body = self.raw
        elif program == '/usr/bin/curl':
            self.assertEqual(args[-1], f'https://{HOST}/healthz')
            self.assertEqual(args[1], '-q')
            self.assertNotIn('--location', args)
            self.assertNotIn('--insecure', args)
            self.assertEqual(args[args.index('--noproxy') + 1], '*')
            body = self.body
        elif program == '/bin/launchctl':
            if args[1] == 'kickstart':
                self.assertEqual(args, [program, 'kickstart', f'gui/{os.getuid()}/app.denoti.backup-pull'])
                body = b''
            elif args[1] == 'print-disabled':
                body = self.disabled
            else:
                self.assertEqual(args[1:], ['print', f'gui/{os.getuid()}/app.denoti.backup-pull'])
                body = self.status
        else:
            self.assertEqual(program, '/usr/bin/osascript')
            body = b''
        return sp.CompletedProcess(args, 0, body)

    def test_public_and_remote_results_independent(self):
        self.assertEqual(mac.collect(TARGET, HOST, NOW),
                         dict(CHECKS, monitor=True, public=True, mac_backup=True))
        for body in [b'{"status":"ok"}302', b'{"status":"error"}200', b'200', b'not-json200']:
            self.body = body
            self.assertEqual(mac.collect(TARGET, HOST, NOW),
                             dict(CHECKS, monitor=True, public=False, mac_backup=True))

    def test_reject_stale_future_and_malformed_snapshots(self):
        for age in [900, -120]:
            self.assertTrue(mac.collect(TARGET, HOST, NOW + age)['monitor'])
        for payload in [b'bad', b'[]', b'{}', b'\xff', self.raw + b' ' * 4096,
                        b'{"at":1,' + self.raw[1:],
                        *[json.dumps({'at': NOW + offset, 'checks': CHECKS}).encode()
                          for offset in (-901, 121)],
                        *[json.dumps({'at': NOW, 'checks': obj}).encode() for obj in (
                            dict(CHECKS, extra=True), dict(CHECKS, api=1), {}, None, False,
                            dict(CHECKS, disk='private info'))]]:
            self.raw = payload
            self.assertEqual(mac.collect(TARGET, HOST, NOW),
                             dict(monitor=False, public=True, mac_backup=True))

    def test_failures_do_not_log_or_emit_unknown_states(self):
        captured = io.StringIO()
        with contextlib.redirect_stdout(captured), contextlib.redirect_stderr(captured):
            self.fail.add('/usr/bin/ssh')
            self.assertEqual(mac.collect(TARGET, HOST, NOW),
                             dict(monitor=False, public=True, mac_backup=True))
            self.fail.update(['/usr/bin/curl', '/bin/launchctl'])
            self.assertEqual(mac.collect(TARGET, HOST, NOW),
                             dict(monitor=False, public=False, mac_backup=False))
        self.assertEqual(captured.getvalue(), '')

    def test_invalid_targets_or_untrusted_pin(self):
        checks = mac.collect('-bad@192.0.2.11', 'example.org:8080/other', NOW)
        self.assertEqual(checks, dict(monitor=False, public=False, mac_backup=True))
        self.pin.chmod(0o644)
        self.assertFalse(mac.collect(TARGET, HOST, NOW)['monitor'])
        self.assertFalse(any(args[0] == '/usr/bin/ssh' for args in self.called))

    def test_backup_calendar_and_permissions(self):
        self.today.unlink()
        self.assertTrue(mac._backup(NOW - 1))
        self.assertEqual(mac._backup(NOW), 'download_failed')
        self.today.symlink_to(self.yesterday)
        self.assertEqual(mac._backup(NOW - 1), 'verification_failed')
        self.today.unlink()
        self.today.touch(mode=0o600)
        self.assertEqual(mac._backup(NOW), 'verification_failed')
        save(self.today).chmod(0o644)
        self.assertEqual(mac._backup(NOW), 'verification_failed')
        save(self.today)
        self.backups.chmod(0o755)
        self.assertFalse(mac._backup(NOW))

    def test_backup_agent_disabled_and_failed(self):
        for flag in [b'disabled', b'true', b'1']:
            self.disabled = b'"app.denoti.backup-pull" => ' + flag
            self.assertFalse(mac._backup(NOW))
        self.disabled = b'"app.denoti.backup-pull" => enabled'
        self.assertTrue(mac._backup(NOW))
        for status in [b'', b'last exit code = 01']:
            self.status = status
            self.assertFalse(mac._backup(NOW))
        self.status = b'last exit code = 1'
        self.assertEqual(mac._backup(NOW), 'download_failed')

    def cycle(self, now):
        self.raw = json.dumps({'at': now, 'checks': dict(CHECKS, telegram=True)}).encode()
        with patch.object(monitor.time, 'time', return_value=now):
            monitor.run(mac.BASE, lambda at: mac.collect(TARGET, HOST, at),
                        mac.notify, retry_backup=mac.retry_backup)
        return json.loads((mac.BASE / 'status.json').read_bytes())

    def banners(self):
        return [args[-1] for args in self.called if args[0] == '/usr/bin/osascript']

    def start_pull(self, now):
        self.status = b'state = running\nlast exit code = 1'
        lock = self.backups / '.pull.lock'
        lock.touch(mode=0o600)
        os.utime(lock, (now, now))
        return lock

    def test_slow_success_after_wake_never_alerts_or_relaunches(self):
        self.today.unlink()
        self.status = b'state = not running\nlast exit code = 0'
        self.assertFalse(self.cycle(NOW)['checks']['mac_backup'])
        self.start_pull(NOW + 1)
        for delay in [300, 600, 900]:
            status = self.cycle(NOW + delay)
            self.assertEqual(status['mac_backup_status'], 'waiting')
            self.assertNotIn('mac_backup', status['checks'])
        save(self.today)
        self.status = b'state = not running\nlast exit code = 0'
        self.assertTrue(self.cycle(NOW + 1200)['checks']['mac_backup'])
        self.assertEqual(sum(call[1] == 'kickstart' for call in self.called), 1)
        self.assertEqual(self.banners(), [])
        self.assertEqual(json.loads((mac.BASE / 'state.json').read_bytes()), {})

    def test_pull_failures_report_reason_once_and_wait_for_real_recovery(self):
        for code, reason, text in [(1, 'download_failed', 'завантажити'),
                                   (65, 'verification_failed', 'перевірку'),
                                   (75, 'timeout', 'час')]:
            with self.subTest(code=code):
                self.called.clear()
                self.status = f'state = not running\nlast exit code = {code}'.encode()
                for delay in [0, 300, 600]:
                    status = self.cycle(NOW + delay)
                    self.assertEqual(status['mac_backup_status'], reason)
                    self.assertFalse(status['checks']['mac_backup'])
                self.start_pull(NOW + 899)
                self.cycle(NOW + 900)
                self.assertEqual(len(self.banners()), 1)
                self.assertIn(text, self.banners()[0])
                self.status = b'state = not running\nlast exit code = 0'
                for delay in [1200, 1500]:
                    self.assertNotIn('mac_backup_status', self.cycle(NOW + delay))
                self.assertEqual(self.banners()[1:], ['Резервну копію сервера на Mac підтверджено.'])

    def test_waiting_has_a_deadline_and_does_not_mask_other_failures(self):
        self.today.unlink()
        self.start_pull(NOW)
        self.body = b'bad'
        for delay in [0, 300, 899]:
            self.assertEqual(self.cycle(NOW + delay)['mac_backup_status'], 'waiting')
        self.assertEqual(self.banners(), ['Збій — доступність API з Mac'])
        for delay in [900, 1200, 1500]:
            self.assertEqual(self.cycle(NOW + delay)['mac_backup_status'], 'timeout')
        self.assertEqual(len(self.banners()), 2)
        self.assertIn('час', self.banners()[1])
        self.assertFalse(any(call[1] == 'kickstart' for call in self.called))

    def test_untrusted_lock_or_disabled_agent_cannot_mask_a_failure(self):
        lock = self.start_pull(NOW)
        self.disabled = b'"app.denoti.backup-pull" => disabled'
        self.assertFalse(mac._backup(NOW))
        self.disabled = b''
        os.utime(lock, (NOW + 3600, NOW + 3600))
        self.assertFalse(mac._backup(NOW))
        os.utime(lock, (NOW, NOW))
        lock.chmod(0o644)
        self.assertFalse(mac._backup(NOW))
        lock.unlink()
        lock.symlink_to(self.yesterday)
        self.assertFalse(mac._backup(NOW))

    def test_retry_only_for_missing_daily_archive_when_safe(self):
        self.status = b'state = not running\nlast exit code = 0'
        def retries():
            return sum(call[1] == 'kickstart' for call in self.called)
        mac.retry_backup(NOW)
        self.today.chmod(0o644)
        mac.retry_backup(NOW)
        self.today.unlink()
        self.today.symlink_to(self.yesterday)
        mac.retry_backup(NOW)
        self.today.unlink()
        mac.retry_backup(NOW - 1)
        self.disabled = b'"app.denoti.backup-pull" => disabled'
        mac.retry_backup(NOW)
        self.disabled = b''
        self.yesterday.chmod(0o644)
        mac.retry_backup(NOW)
        self.yesterday.chmod(0o600)
        self.status = b'state = running\nlast exit code = 0'
        mac.retry_backup(NOW)
        self.assertEqual(retries(), 0)
        for code in (b'0', b'1'):
            self.status = b'state = not running\nlast exit code = ' + code
            mac.retry_backup(NOW)
        self.assertEqual(retries(), 2)
        self.fail.add('/bin/launchctl')
        mac.retry_backup(NOW)
        self.assertEqual(retries(), 2)

    def test_native_banner_uses_one_title(self):
        self.assertTrue(mac.notify('Denoti\nПеревірка копії'))
        self.assertEqual(self.called[-1][-1], 'Перевірка копії')
        self.assertTrue(mac.notify('Denoti · Тест\nПеревірка копії'))
        self.assertIn('Тест', self.called[-1][-1])

    def test_notification_argument_and_timeout(self):
        message = '-e "Тест"\nquoted'
        self.assertTrue(mac.notify(message))
        args = self.called[-1]
        self.assertEqual(args[-2:], ['--', message])
        self.assertNotIn(message, args[2])
        self.assertIn('with title "Denoti"', args[2])
        self.fail.add('/usr/bin/osascript')
        self.assertFalse(mac.notify(message))


if __name__ == '__main__':
    unittest.main()
