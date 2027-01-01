"""Exercise the VPS observer with synthetic systemd records and release state."""
import json
from pathlib import Path
import subprocess as sp
import tempfile
import unittest
from unittest.mock import patch

import alerts_deploy as deploy

OLD, NEW, NEXT = '1' * 40, 'a' * 40, 'b' * 40


class DeployAlerts(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.data = Path(temp.name)
        hook = patch.object(deploy, 'DATA', self.data)
        hook.start()
        self.addCleanup(hook.stop)
        cmd = patch.object(deploy.sp, 'run', side_effect=self.command)
        cmd.start()
        self.addCleanup(cmd.stop)
        self.state, self.records, self.active = {}, [], b'inactive'
        self.write()
        self.add('PHASE=promote', 'DEPLOYED=' + OLD)
        self.assertEqual(self.poll(), [])

    def command(self, args, *, stdin, stdout, stderr, timeout, check):
        self.assertTrue(check and 0 < timeout <= 5)
        self.assertEqual((stdin, stdout, stderr), (sp.DEVNULL, sp.PIPE, sp.DEVNULL))
        if args[0] == 'journalctl':
            self.assertIn('--unit=' + deploy.UNIT, args)
            self.assertIn('--lines=256', args)
            data = b'\n'.join(json.dumps(row).encode() for row in self.records[-256:])
        else:
            self.assertEqual(args, ('systemctl', 'show', '--property=ActiveState', '--value', deploy.UNIT))
            data = self.active + b'\n'
        return sp.CompletedProcess(args, 0, stdout=data)

    def write(self, revision=OLD, **kw):
        (self.data / 'state.json').write_text(json.dumps(dict(revision=revision, **kw)))

    def add(self, *markers, **fields):
        for marker in markers:
            self.records.append({'__CURSOR': 's=' + str(len(self.records)), '_UID': '0',
                                 '_SYSTEMD_UNIT': deploy.UNIT, 'MESSAGE': marker, **fields})

    def poll(self):
        self.state = json.loads(json.dumps(self.state))
        return deploy.poll(self.state)

    def test_deploy_only_when_actual_image_changes(self):
        self.add('PHASE=discover', 'PHASE=source', 'RUNTIME=unchanged', 'ISOLATED_ROLLBACK=pass')
        self.write(checked=NEW)
        self.assertEqual(self.poll(), [])
        self.add('PHASE=promote', 'DEPLOYED=' + NEW, 'PHASE=promote', 'DEPLOYED=' + NEXT)
        self.write(NEXT)
        first, second = self.poll()
        self.assertIn(NEW[:7], first)
        self.assertIn(NEXT[:7], second)
        self.assertEqual(self.poll(), [])

    def test_repeated_build_error_and_no_op_do_not_report_recovery(self):
        self.add('PHASE=build', 'RELEASE_FAILED=build')
        self.active = b'failed'
        error, = self.poll()
        self.assertIn('Docker', error)
        self.assertEqual(self.poll(), [])
        self.add('PHASE=build', 'RELEASE_FAILED=build', 'PHASE=discover')
        self.active = b'inactive'
        self.assertEqual(self.poll(), [])
        self.add('PHASE=trial', 'RELEASE_FAILED=trial', 'PHASE=promote', 'DEPLOYED=' + NEW)
        self.write(NEW)
        failure, success = self.poll()
        self.assertIn('тестове', failure)
        self.assertIn(NEW[:7], success)

    def test_verified_rollback_despite_failed_unit(self):
        self.add('PHASE=promote', 'PHASE=rolled_back', 'RELEASE_FAILED=rolled_back')
        self.add('failed', _SYSTEMD_UNIT='init.scope', _PID='1', UNIT=deploy.UNIT, UNIT_RESULT='exit-code')
        self.active = b'failed'
        self.write(rejected=NEW)
        error, rollback = self.poll()
        self.assertIn('Не вдалося', error)
        self.assertIn('Відкат завершено', rollback)
        self.assertEqual(self.poll(), [])
        self.add('PHASE=discover')
        self.active = b'inactive'
        self.assertEqual(self.poll(), [])

    def test_in_progress_then_failed_and_verified_recovery(self):
        pending = self.data / 'pending.json'
        pending.touch()
        self.active = b'activating'
        self.add('PHASE=promote')
        self.assertEqual(self.poll(), [])
        self.active = b'failed'
        self.add('RELEASE_FAILED=promote')
        _, rollback = self.poll()
        self.assertIn('підтвердити відкат', rollback)
        self.add('PHASE=recover', 'RELEASE_FAILED=recover')
        self.assertEqual(self.poll(), [])
        self.write(rejected=NEW)
        pending.unlink()
        self.add('PHASE=recover', 'RELEASE_FAILED=recover')
        restored, = self.poll()
        self.assertIn('Відкат завершено', restored)
        self.assertEqual(self.poll(), [])

    def test_interruption_and_fast_recovery_followed_by_new_deployment(self):
        self.add('PHASE=promote')
        self.add('failed', _SYSTEMD_UNIT='init.scope', _PID='1', UNIT=deploy.UNIT, UNIT_RESULT='timeout')
        self.add('PHASE=recover', 'RELEASE_FAILED=recover', 'PHASE=discover', 'DEPLOYED=' + NEXT)
        self.write(NEXT)
        error, rollback, recovery, success = self.poll()
        self.assertIn('Не вдалося', error)
        self.assertIn('підтвердити відкат', rollback)
        self.assertIn('Відкат завершено', recovery)
        self.assertIn(NEXT[:7], success)

    def test_rotated_journal_and_late_success_marker(self):
        self.records.clear()
        self.write(NEW)
        self.assertIn(NEW[:7], self.poll()[0])
        self.add('DEPLOYED=' + NEW)
        self.assertEqual(self.poll(), [])
        self.write(NEW, rejected=NEXT)
        self.assertEqual(len(self.poll()), 2)
        self.assertEqual(self.poll(), [])

    def test_rotated_recovery_preserves_pending_alert_and_detects_verified_result(self):
        self.records.clear()
        self.active = b'failed'
        pending = self.data / 'pending.json'
        pending.touch()
        self.assertEqual(len(self.poll()), 2)
        self.assertEqual(self.poll(), [])
        self.write(rejected=NEW)
        pending.unlink()
        restored, = self.poll()
        self.assertIn('Відкат завершено', restored)
        self.assertEqual(self.poll(), [])

    def test_rollback_does_not_repeat_when_systemd_finishes_after_poll(self):
        self.active = b'activating'
        self.write(rejected=NEW)
        self.add('PHASE=rolled_back', 'RELEASE_FAILED=rolled_back')
        self.assertEqual(len(self.poll()), 2)
        self.active = b'failed'
        self.assertEqual(self.poll(), [])

    def test_initial_poll_excludes_historical_success_but_reports_current_failure_once(self):
        self.state.clear()
        self.active = b'failed'
        self.add('RELEASE_FAILED=start')
        error, = self.poll()
        self.assertIn('запуск служби', error)
        self.assertEqual(self.poll(), [])

    def test_no_private_diagnostics_or_untrusted_events(self):
        self.add('DEPLOYED=' + NEXT, _UID='1001')
        self.add('RELEASE_FAILED=source', _SYSTEMD_UNIT='other.service')
        self.add('secret', 'RELEASE_FAILED=secret', 'DEPLOYED=' + NEW + 'secret')
        self.write(image='secret')
        self.assertEqual(self.poll(), [])
        self.assertNotIn('secret', str(self.state))
        before = dict(self.state)
        self.write('secret')
        with self.assertRaises(ValueError):
            self.poll()
        self.assertEqual(self.state, before)
