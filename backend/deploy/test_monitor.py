"""Exercise notification transitions with in-memory delivery and disposable files."""
import importlib.util
import json
from pathlib import Path
import stat
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch


def module(name):
    spec = importlib.util.spec_from_file_location(name, Path(__file__).with_name(name + '.py'))
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


monitor = module('monitor')
telegram = module('monitor_telegram')


class Alerts(unittest.TestCase):
    def setUp(self):
        self.state = {}
        self.send = Mock(return_value=True)

    def check(self, **checks):
        return monitor.update(self.state, checks, self.send)

    def test_transient_failure_clears_without_delivery(self):
        self.check(api=False)
        self.assertEqual(self.state, {'api': monitor.FIRST})
        self.check(api=True)
        self.assertEqual(self.state, {})
        self.send.assert_not_called()

    def test_first_missed_pull_retries_only_once_and_rechecks_before_notifying(self):
        retry = Mock()
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            def cycle(ok):
                monitor.run(root, lambda _: dict(backup=True, mac_backup=ok),
                            self.send, retry_backup=retry)
            cycle(False)
            self.assertFalse(json.loads((root / 'status.json').read_bytes())['checks']['mac_backup'])
            cycle(True)
            retry.assert_called_once()
            self.send.assert_not_called()
            for value in (False, False, False, True):
                cycle(value)
            self.assertEqual(retry.call_count, 2)
            self.assertEqual([c.args[0] for c in self.send.call_args_list], [
                'Denoti\nНе вдалося підтвердити резервну копію сервера на Mac.',
                'Denoti\nРезервну копію сервера на Mac підтверджено.',
            ])

    def test_no_pull_without_healthy_server_backup_or_on_unknown_check(self):
        retry = Mock()
        for checks in [dict(backup=False, mac_backup=False), dict(mac_backup=False),
                       dict(backup=True), dict(backup=True, mac_backup=True)]:
            with tempfile.TemporaryDirectory() as folder:
                monitor.run(Path(folder), lambda _: checks, self.send, retry_backup=retry)
        retry.assert_not_called()

    def test_local_backup_message_does_not_hide_other_failures(self):
        for _ in range(2):
            self.check(mac_backup=False, api=False)
        message = self.send.call_args.args[0]
        self.assertIn('резервну копію сервера на Mac', message)
        self.assertIn('Збій — API через HTTPS', message)
        self.assertEqual(self.state, dict(mac_backup=monitor.SENT, api=monitor.SENT))

    def test_absent_signal_preserves_incident_without_duplicate_alerts(self):
        self.check(postgres=False, tls=False)
        self.check(postgres=False, tls=False)
        self.check(postgres=False, tls=False)
        self.check(monitor=False)
        self.send.assert_called_once()
        body = self.send.call_args.args[0]
        self.assertIn(monitor.LABELS['postgres'], body)
        self.assertIn(monitor.LABELS['tls'], body)
        self.assertEqual(self.state['tls'], monitor.SENT)
        self.check(monitor=True, postgres=True, tls=True)
        self.assertEqual(self.send.call_count, 2)
        self.assertIn('Відновлено', self.send.call_args.args[0])
        self.assertEqual(self.state, {})

    def test_unsent_alert_and_recovery_retry_until_accepted(self):
        self.send.side_effect = [False, True, False, True]
        self.check(disk=False)
        self.assertFalse(self.check(disk=False))
        self.assertEqual(self.state, {'disk': monitor.PENDING})
        self.assertTrue(self.check(disk=False))
        self.assertEqual(self.state, {'disk': monitor.SENT})
        self.assertFalse(self.check(disk=True))
        self.assertEqual(self.state, {'disk': monitor.SENT})
        self.assertTrue(self.check(disk=True))
        self.assertEqual(self.state, {})
        alert, retry, recovery, retry_recovery = self.send.call_args_list
        self.assertEqual(alert, retry)
        self.assertEqual(recovery, retry_recovery)
        self.assertNotEqual(alert, recovery)

    def test_outage_ends_before_any_alert_is_delivered(self):
        self.send.side_effect = [False, False, True]
        self.check(backup=False)
        self.check(backup=False)
        self.assertFalse(self.check(backup=True))
        self.assertEqual(self.state, {'backup': monitor.PENDING})
        self.assertTrue(self.check(backup=True))
        self.assertIn('уже відновлено', self.send.call_args.args[0])
        self.assertEqual(self.state, {})

    def test_simulation_uses_exactly_two_test_alerts(self):
        with patch.object(monitor.time, 'sleep'):
            monitor.simulate(self.send)
        failed, restored = [call.args[0] for call in self.send.call_args_list]
        self.assertTrue(failed.startswith('Denoti · Тест\nЗбій'))
        self.assertTrue(restored.startswith('Denoti · Тест\nВідновлено'))
        self.send.return_value = False
        with self.assertRaises(RuntimeError):
            monitor.simulate(self.send)

    def test_unknown_codes_or_non_boolean_results_are_rejected(self):
        for checks in [{'unexpected': False}, {'tls': 'private'}, {'disk': 0}, {'api': None}]:
            with self.assertRaises(ValueError):
                self.check(**checks)
        self.send.assert_not_called()

    def test_local_files_expose_only_fixed_codes_and_retain_pending_delivery(self):
        self.send.return_value = False
        with tempfile.TemporaryDirectory() as folder, patch.object(monitor.time, 'time', return_value=123):
            root = Path(folder)
            probe = lambda _: {'public': False, 'mac_backup': True}
            monitor.run(root, probe, self.send)
            with self.assertRaises(RuntimeError):
                monitor.run(root, probe, self.send)
            status, state = root / 'status.json', root / 'state.json'
            self.assertEqual(json.loads(status.read_bytes()), {'at': 123, 'checks': probe(123)})
            self.assertEqual(json.loads(state.read_bytes()), {'public': monitor.PENDING})
            for path in (status, state):
                self.assertEqual(stat.S_IMODE(path.stat().st_mode), 0o600)
            self.send.return_value = True
            monitor.run(root, probe, self.send)
            self.assertEqual(json.loads(state.read_bytes()), {'public': monitor.SENT})
            state.write_text('{"public":true}')
            with self.assertRaises(ValueError):
                monitor.run(root, probe, self.send)

    def test_failed_server_delivery_marks_telegram_unhealthy(self):
        self.send.return_value = False
        fake = Mock()
        fake.healthy.return_value = True
        with tempfile.TemporaryDirectory() as folder, patch.dict(sys.modules, {'monitor_telegram': fake}), \
                patch.object(monitor.os, 'chown'):
            root = Path(folder)
            for expected in (True, False):
                monitor.run(root, lambda _: {'api': False}, self.send, server=True)
                status = root / 'status.json'
                self.assertEqual(json.loads(status.read_bytes())['checks'], {'api': False, 'telegram': expected})
                self.assertEqual(stat.S_IMODE(status.stat().st_mode), 0o640)
                self.assertEqual(stat.S_IMODE((root / 'state.json').stat().st_mode), 0o600)

    def test_pairing_accepts_only_exact_direct_private_command(self):
        cmd = '/start synthetic'
        msg = {'text': cmd, 'chat': {'type': 'private', 'id': 7}, 'from': {'id': 7, 'is_bot': False}}
        rejected = [{'message': dict(msg, **change)} for change in [
            {'text': cmd + 'suffix'}, {'forward_origin': {}},
            {'chat': {'type': 'group', 'id': 7}}, {'chat': {'type': 'private', 'id': -7}},
            {'from': {'id': 7, 'is_bot': True}}, {'from': {'id': 8, 'is_bot': False}}]]
        rejected.append({'edited_message': msg})
        self.assertIsNone(telegram.match(rejected, cmd))
        self.assertEqual(telegram.match(rejected + [{'message': msg}], cmd), 7)


if __name__ == '__main__':
    unittest.main()
