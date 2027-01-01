"""Offline GitHub fixtures for the release notifications."""
import json
import unittest
from unittest.mock import patch

import alerts_ci as ci


def run(number, result='success', attempt=1, **changes):
    repo = dict(id=1498979586, full_name='KratosHome/denoti')
    item = dict(id=900 + number, run_number=number, run_attempt=attempt,
                repository=repo, head_repository=repo, event='push', head_branch='main',
                path='.github/workflows/denoti-release.yml', head_sha=f'{number:02x}' * 20,
                status='completed' if result else 'in_progress', conclusion=result,
                display_title='private', html_url='https://private.invalid/')
    return dict(item, **changes)


def job(item, step='Type-check backend', **changes):
    data = dict(name='Verify backend', run_id=item['id'], run_attempt=item['run_attempt'],
                head_sha=item['head_sha'], status='completed', conclusion='failure',
                steps=[dict(name=step, conclusion='failure')])
    return {'jobs': [dict(data, **changes)]}


class ReleaseAlerts(unittest.TestCase):
    def setUp(self):
        self.state = {}
        mock = patch.object(ci.gate, '_get')
        self.get = mock.start()
        self.addCleanup(mock.stop)

    def poll(self, *items, details=None):
        self.get.reset_mock()
        self.get.side_effect = [dict(workflow_runs=list(items)), details or TimeoutError()]
        messages = ci.poll(self.state)
        self.assertLessEqual(self.get.call_count, 2)
        self.assertEqual(self.get.call_args_list[0].args, ('KratosHome/denoti', ci.RUNS))
        self.assertNotIn('private', json.dumps([messages, self.state]))
        self.state = json.loads(json.dumps(self.state))
        return messages

    def test_first_poll_skips_history_but_reports_current_failure_once(self):
        old, red = run(1, 'failure'), run(2, 'failure', 3)
        message, = self.poll(red, old, details=job(red))
        self.assertIn('Type-check backend', message)
        self.assertIn('0202020', message)
        self.assertIn('https://github.com/KratosHome/denoti/actions/runs/902/attempts/3', message)
        self.assertEqual(self.get.call_args.args, ('KratosHome/denoti', 'actions/runs/902/attempts/3/jobs'))
        self.assertEqual(self.poll(red, old), [])
        self.assertEqual(self.get.call_count, 1)

    def test_first_poll_with_pending_tip_does_not_replay_older_failures(self):
        old = run(1, 'failure')
        self.assertEqual(self.poll(run(2, None), old), [])
        self.assertEqual(self.poll(run(2), old), [])
        self.assertEqual(self.get.call_count, 1)

    def test_failure_and_fix_between_polls_in_push_order(self):
        self.assertEqual(self.poll(run(1)), [])
        red = run(2, 'failure')
        failure, success = self.poll(run(4), red, run(3), run(1), details=job(red))
        self.assertIn('Type-check backend', failure)
        self.assertIn('знову успішна', success)
        self.assertIn('0303030', success)
        self.assertEqual(self.poll(run(5), run(4), run(3), red), [])
        self.assertEqual(self.poll(run(2, 'failure', 2)), [])

    def test_retry_same_run_and_failed_attempt_between_checks(self):
        self.poll(run(1))
        red = run(2, 'failure')
        failure, success = self.poll(run(2, 'success', 2), details=job(red))
        self.assertIn('/attempts/1', failure)
        self.assertIn('/attempts/2', success)
        self.assertEqual(self.poll(run(2, 'success', 2)), [])
        self.assertEqual(len(self.poll(run(2, 'failure', 3))), 1)
        self.assertEqual(self.poll(run(2, None, 4)), [])
        success, = self.poll(run(2, 'success', 4))
        self.assertIn('знову успішна', success)

    def test_timeouts_pending_cancelled_and_skipped(self):
        message, = self.poll(run(1, 'timed_out'))
        self.assertIn('Вичерпано час', message)
        self.assertEqual(self.poll(run(2, None)), [])
        self.assertEqual(self.poll(run(3, 'skipped'), run(2, 'cancelled')), [])
        self.assertEqual(len(self.poll(run(4))), 1)
        self.assertEqual(self.poll(run(5)), [])

    def test_job_details_are_optional_and_allowlisted(self):
        for index, changes in enumerate([dict(step='private'), dict(run_attempt=2),
                                         dict(run_id=500), dict(head_sha='c' * 40),
                                         dict(name='Other job'), dict(steps=None)], start=1):
            item = run(index, 'failure')
            message, = self.poll(item, details=job(item, **changes))
            self.assertNotIn('Крок', message)
        self.assertEqual(len(self.poll(run(8, 'failure'), run(7, 'failure'))), 2)

    def test_untrusted_runs_or_network_error_cannot_clear_incident(self):
        self.poll(run(1, 'failure'))
        before = self.state.copy()
        for changes in [dict(head_branch='other'), dict(event='pull_request'), dict(id=True),
                        dict(head_repository=None), dict(path='other.yml'), dict(run_attempt=0),
                        dict(repository=dict(id=1, full_name='KratosHome/denoti')),
                        dict(head_repository=dict(id=1498979586, full_name='Fork/denoti')),
                        dict(head_sha='invalid'), dict(run_number=-1)]:
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                self.poll(run(2, **changes))
            self.assertEqual(self.state, before)
        self.get.side_effect = TimeoutError()
        with self.assertRaises(ValueError):
            ci.poll(self.state)
        self.assertEqual(self.state, before)
        self.assertEqual(len(self.poll(run(2))), 1)
