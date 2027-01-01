"""Offline tests, with no access to live logs, Docker, accounts or Telegram."""
import contextlib
import datetime as dt
import importlib.util
import json
from pathlib import Path
import subprocess as sp
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

spec = importlib.util.spec_from_file_location('daily', Path(__file__).with_name('alerts_daily.py'))
daily = importlib.util.module_from_spec(spec)
spec.loader.exec_module(daily)


def utc(day, hour, minute=0):
    return int(dt.datetime.fromisoformat(f'{day}T{hour:02}:{minute:02}:00+00:00').timestamp())


class DailyTests(unittest.TestCase):
    def setUp(self):
        stack = contextlib.ExitStack()
        self.addCleanup(stack.close)
        self.folder = Path(stack.enter_context(tempfile.TemporaryDirectory()))
        stack.enter_context(patch.object(daily, 'PROC', self.folder))
        stack.enter_context(patch.object(daily, 'STATUS', self.folder / 'status.json'))
        self.now = stack.enter_context(patch.object(daily.time, 'time', return_value=utc('2027-01-01', 7)))
        self.reading(10, 90)
        self.sleep = stack.enter_context(patch.object(daily.time, 'sleep', side_effect=lambda _: self.reading(35, 165)))
        (self.folder / 'meminfo').write_text('MemTotal:       4194304 kB\nMemAvailable:   1048576 kB\n')
        self.disk = stack.enter_context(patch.object(daily.shutil, 'disk_usage', return_value=Mock(
            total=100 * daily.GIB, free=30 * daily.GIB)))
        self.journal = stack.enter_context(patch.object(daily.sp, 'run',
            return_value=sp.CompletedProcess([], 1, stdout=b'', stderr=b'')))
        self.query = Mock(return_value=b'42|2|11')
        stack.enter_context(patch.dict(sys.modules, {'monitor_checks': Mock(_query=self.query)}))
        self.checks = dict.fromkeys((*daily.CHECKS, 'backup'), True)
        self.status()

    def reading(self, busy, idle):
        (self.folder / 'stat').write_text(f'cpu  {busy} 0 0 {idle} 0 0 0 0 {busy} 0\ncpu0 1 1 1 1 1 1 1 1\n')

    def status(self, age=30):
        daily.STATUS.write_text(json.dumps({'at': self.now.return_value - age, 'checks': self.checks}))

    def events(self, count):
        self.journal.return_value = sp.CompletedProcess([], 0, stdout=b'6\n' * count, stderr=b'')

    def test_digest_counts_profiles_once_and_only_displays_aggregate_data(self):
        state = {}
        message, = daily.poll(state)
        self.assertEqual(state, {'last_report': '2027-01-01'})
        for value in ('01.01.2027, 09:00 (Київ)', 'диск і Telegram у нормі', 'копія на VPS — підтверджено',
                      'CPU — 25%', 'RAM — 75%', '30.0 з 100.0 ГіБ (30%)', '42 зареєстровано',
                      'нових за 24 год — 2', 'Активні за 24 год — 11', 'Відмови SSH за 10 хв — 0'):
            self.assertIn(value, message)
        self.query.assert_called_once_with(daily.PROFILES)
        self.assertIn(b'FROM denoti.profiles p', daily.PROFILES)
        self.assertIn(b'EXISTS (SELECT 1 FROM denoti.login_methods', daily.PROFILES)
        self.assertIn(b'FROM denoti.sessions', daily.PROFILES)
        self.assertNotRegex(daily.PROFILES.decode(), r'(?i)token|subject|issuer|ciphertext|SELECT \*')
        self.sleep.assert_called_once_with(1)

    def test_start_before_nine_keeps_morning_schedule_and_no_extra_on_restart(self):
        state = {}
        self.now.return_value = utc('2027-01-01', 6, 58)
        self.assertEqual(len(daily.poll(state)), 1)
        self.assertEqual(state['last_report'], '2026-12-31')
        self.assertEqual(daily.poll(state), [])
        self.now.return_value = utc('2027-01-01', 7, 1)
        self.assertEqual(len(daily.poll(state)), 1)
        self.now.return_value = utc('2027-01-01', 22)
        self.assertEqual(daily.poll(json.loads(json.dumps(state))), [])
        self.now.return_value = utc('2027-01-02', 8)
        self.assertEqual(len(daily.poll(state)), 1)
        self.assertEqual(self.query.call_count, 3)

    def test_kyiv_summer_and_winter(self):
        for day, hour in [('2026-07-01', 6), ('2027-01-01', 7)]:
            state = {'last_report': '2026-06-30'}
            self.now.return_value = utc(day, hour - 1, 59)
            self.assertEqual(daily.poll(state), [])
            self.now.return_value += 60
            self.assertIn('09:00 (Київ)', daily.poll(state)[0])
            self.assertEqual(daily.poll(state), [])

    def test_ssh_alert_and_recovery_across_unavailable_samples(self):
        state = {'last_report': '2027-01-01'}
        self.events(19)
        self.assertEqual(daily.poll(state), [])
        self.events(20)
        self.assertIn('Підозріла активність SSH', daily.poll(state)[0])
        args, kwargs = self.journal.call_args
        self.assertIn('--output-fields=PRIORITY', args[0])
        self.assertIn('ssh.service', args[0])
        self.assertIn('sshd.service', args[0])
        self.assertIn(f'@{self.now.return_value - 600}', args[0])
        self.assertTrue(any(x.startswith('--grep=^') for x in args[0]))
        self.assertLessEqual(kwargs['timeout'], 5)
        self.events(35)
        self.assertEqual(daily.poll(state), [])
        self.journal.side_effect = sp.TimeoutExpired('journalctl', 5)
        self.assertEqual(daily.poll(state), [])
        self.journal.side_effect = None
        self.journal.return_value = sp.CompletedProcess([], 1, b'', b'private diagnostic')
        self.assertEqual(daily.poll(state), [])
        self.assertTrue(state['ssh_alert'])
        self.events(3)
        self.assertIn('нижча за поріг', daily.poll(state)[0])
        self.assertEqual(daily.poll(state), [])

    def test_missing_probes_never_expose_details_or_return_fake_zero(self):
        self.query.side_effect = ValueError('private')
        self.journal.return_value = sp.CompletedProcess([], 0, b'private', b'')
        (self.folder / 'stat').unlink()
        self.status(age=901)
        state = {}
        message, = daily.poll(state)
        for field in ('Профілі', 'Моніторинг', 'Відмови SSH за 10 хв', 'Резервна копія на VPS', 'CPU'):
            self.assertIn(f'{field} — немає даних', message)
        self.assertIn('RAM — 75%', message)
        self.assertNotIn('private', message + str(state))
        self.assertNotIn('у нормі', message)

    def test_failures_are_reported_without_leaking_untrusted_fields(self):
        self.checks.update(api=False, backup=False, telegram='private', private=False)
        self.status()
        self.events(daily.SSH_LIMIT)
        self.query.return_value = b'42|2|11\nprivate'
        alert, message = daily.poll({})
        self.assertIn('1000+', alert)
        self.assertIn('збій — API', message)
        self.assertIn('немає даних — Telegram', message)
        self.assertIn('копія на VPS — збій', message)
        self.assertIn('Профілі — немає даних', message)
        self.assertNotIn('private', message + alert)


if __name__ == '__main__':
    unittest.main()
