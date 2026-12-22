"""Offline fixtures for the deployment gate. No network or credentials required."""
import importlib.util
import json
from pathlib import Path
import re
import ssl
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('gate', Path(__file__).with_name('release_gate.py'))
gate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gate)
REPO, ID, SHA = 'Example/app', 125, 'ab' * 20
LATEST = '/repos/Example/app/actions/workflows/denoti-release.yml/runs?branch=main&event=push&per_page=1'
JOBS = '/repos/Example/app/actions/runs/991/attempts/2/jobs'
BRANCH = '/repos/Example/app/branches/main'
OK = {'status': 'completed', 'conclusion': 'success'}


class GateTests(unittest.TestCase):
    def setUp(self):
        source = dict(id=ID, full_name=REPO)
        self.run_info = dict(**OK, id=991, run_attempt=2, event='push', head_branch='main',
                             head_sha=SHA, path=gate.WORKFLOW, repository=source, head_repository=source)
        self.job = dict(**OK, name='Verify backend', run_id=991, head_sha=SHA,
                        steps=[dict(**OK, name='Set up job'),
                               *[dict(**OK, name=name) for name in gate.REQUIRED],
                               dict(name='Post tool', status='completed', conclusion='skipped')])
        self.data = {
            LATEST: dict(total_count=12, workflow_runs=[self.run_info]),
            JOBS: dict(total_count=1, jobs=[self.job]),
            BRANCH: dict(name='main', commit={'sha': SHA}),
        }
        self.calls = []
        client = patch.object(gate.http.client, 'HTTPSConnection')
        self.https = client.start()
        self.addCleanup(client.stop)
        self.https.return_value.request.side_effect = self.request
        self.response = self.https.return_value.getresponse.return_value
        self.response.status = 200
        self.response.length = None

    def request(self, method, path, headers):
        self.assertEqual(method, 'GET')
        self.assertNotIn('Authorization', headers)
        self.calls.append(path)
        self.response.read.return_value = json.dumps(self.data[path]).encode()

    def test_workflow_matches_pinned_steps(self):
        workflow = Path(__file__).resolve().parents[2] / gate.WORKFLOW
        if not workflow.exists():
            self.skipTest('Only available in the full repository')
        names = re.findall(r'^      - name: (.+)$', workflow.read_text(), flags=re.MULTILINE)
        self.assertEqual(names, list(gate.REQUIRED))

    def test_poll_and_activation_budget_and_tls(self):
        self.assertEqual(gate.latest(REPO, ID), SHA)
        self.assertEqual(self.calls, [LATEST])
        self.assertTrue(gate.verified(REPO, ID, SHA))
        self.assertEqual(self.calls, [LATEST, LATEST, JOBS, BRANCH])
        self.assertEqual(self.https.return_value.close.call_count, 4)
        self.response.read.assert_called_with(gate.MAX_BYTES + 1)
        for call in self.https.call_args_list:
            self.assertEqual(call.args, ('api.github.com',))
            self.assertLessEqual(call.kwargs['timeout'], 10)
            self.assertTrue(call.kwargs['context'].check_hostname)
            self.assertEqual(call.kwargs['context'].verify_mode, ssl.CERT_REQUIRED)

    def test_only_current_successful_main_push(self):
        for changes in [dict(event='pull_request'), dict(event='workflow_dispatch'),
                        dict(head_branch='feature'), dict(status='in_progress'),
                        dict(conclusion='failure'), dict(conclusion='cancelled'),
                        dict(path=gate.WORKFLOW + '@other'), dict(path='other.yml'),
                        dict(head_sha=SHA.upper()), dict(head_sha=SHA[:10]), dict(id=True),
                        dict(run_attempt=0), dict(head_repository=None),
                        dict(head_repository=dict(id=ID, full_name='Fork/app')),
                        dict(repository=dict(id=ID + 1, full_name=REPO))]:
            with self.subTest(changes=changes), patch.dict(self.run_info, changes):
                self.assertIsNone(gate.latest(REPO, ID))
                self.assertFalse(gate.verified(REPO, ID, SHA))
        self.assertEqual(set(self.calls), {LATEST})
        for suffix in ('@main', '@refs/heads/main'):
            with patch.dict(self.run_info, path=gate.WORKFLOW + suffix):
                self.assertTrue(gate.verified(REPO, ID, SHA))

    def test_refuses_stale_sha_and_moving_branch(self):
        self.assertFalse(gate.verified(REPO, ID, 'c' * 40))
        self.assertEqual(self.calls, [LATEST])
        self.data[BRANCH]['commit']['sha'] = 'c' * 40
        self.assertFalse(gate.verified(REPO, ID, SHA))
        self.assertEqual(self.calls[-1], BRANCH)

    def test_only_expected_successful_job_and_attempt(self):
        for changes in [dict(run_attempt=1), dict(run_id=992), dict(name='Other'),
                        dict(head_sha='c' * 40), dict(status='queued'), dict(conclusion='skipped'),
                        dict(steps=None), dict(steps=self.job['steps'][2:]),
                        dict(steps=self.job['steps'] + [self.job['steps'][1]])]:
            with self.subTest(changes=changes), patch.dict(self.job, changes):
                self.assertFalse(gate.verified(REPO, ID, SHA))
        for value in ['skipped', 'failure', 'cancelled', None]:
            with patch.dict(self.job['steps'][4], conclusion=value):
                self.assertFalse(gate.verified(REPO, ID, SHA))
        self.assertNotIn(BRANCH, self.calls)

    def test_no_fallback_when_response_unexpected(self):
        for runs in ([], None, [None], [dict(self.run_info, conclusion='failure'), self.run_info]):
            self.data[LATEST]['workflow_runs'] = runs
            self.assertIsNone(gate.latest(REPO, ID))
        self.data[LATEST]['workflow_runs'] = [self.run_info]
        self.data[JOBS]['total_count'] = 2
        self.assertFalse(gate.verified(REPO, ID, SHA))

    def test_errors_limits_and_redirects(self):
        for status in [301, 403, 404, 429, 500]:
            self.response.status = status
            self.assertIsNone(gate.latest(REPO, ID))
        self.response.read.assert_not_called()
        self.response.status = 200
        for body in (TimeoutError(), ssl.SSLError(), b'not JSON', b'{}', b' ' * (gate.MAX_BYTES + 1)):
            self.response.read.side_effect = [body]
            self.assertIsNone(gate.latest(REPO, ID))
        self.response.read.side_effect = None
        self.response.length = 5000
        self.assertIsNone(gate.latest(REPO, ID))

    def test_invalid_inputs_do_not_reach_network(self):
        for repo in ['https://elsewhere', 'x/..', 'x/repo?event=push', 'x/r\n']:
            self.assertIsNone(gate.latest(repo, ID))
        self.assertIsNone(gate.latest(REPO, True))
        self.assertFalse(gate.verified(REPO, ID, 'bad'))
        self.https.assert_not_called()


if __name__ == '__main__':
    unittest.main()
