"""Run the exact independent uptime probe against offline HTTPS fixtures."""
import http.client
import json
import os
from pathlib import Path
import textwrap
import unittest
from unittest.mock import Mock, mock_open, patch

WORKFLOW = Path(__file__).resolve().parents[2] / '.github/workflows/denoti-uptime.yml'
ENV = dict(GITHUB_TOKEN='synthetic-github', GITHUB_OUTPUT='mock-output',
           DENOTI_ALERTS_TOKEN='12345:' + 'a' * 36, DENOTI_ALERTS_CHAT_ID='987654',
           DENOTI_HEALTH_HOST='api.example.org')
EMPTY = dict(total_count=0, workflow_runs=[])
RUN = dict(id=125, run_attempt=2, event='schedule', head_branch='main', path='.github/workflows/denoti-uptime.yml',
           status='completed', conclusion='success', repository=dict(full_name='KratosHome/denoti', id=1498979586))
HISTORY = dict(total_count=6, workflow_runs=[RUN])
OK = b'{"status":"ok"}'
SENT = dict(ok=True, result=dict(chat=dict(id=987654, type='private'), message_id=3))


def jobs(marker):
    return dict(total_count=1, jobs=[dict(name='Check API availability', run_id=125, run_attempt=2, status='completed',
                conclusion='success', steps=[dict(name='Confirmed outage', status='completed',
                                                   conclusion=marker)])])


def response(value):
    if isinstance(value, Exception):
        return value
    status = value if isinstance(value, int) else 200
    raw = value if isinstance(value, bytes) else json.dumps(value).encode()
    return Mock(status=status, length=len(raw), read=lambda count: raw[:count])


class Uptime(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not WORKFLOW.exists():
            raise unittest.SkipTest('Requires the complete checkout')
        cls.workflow = WORKFLOW.read_text()
        body = cls.workflow.split("python3 -IB - <<'PY'\n")[1].split('\n          PY\n')[0]
        cls.code = compile(textwrap.dedent(body), str(WORKFLOW), 'exec')

    def execute(self, *fixtures, env=ENV, error=False):
        output = mock_open()
        with patch.dict(os.environ, env, clear=True), patch('builtins.open', output), \
                patch('time.sleep') as self.sleep, patch.object(http.client, 'HTTPSConnection') as https:
            https.return_value.getresponse.side_effect = [response(value) for value in fixtures]
            if error:
                with self.assertRaises(SystemExit) as failure:
                    exec(self.code, {})
                self.assertEqual(str(failure.exception), 'Uptime check or Telegram delivery failed.')
            else:
                exec(self.code, {})
        self.requests = [call.args for call in https.return_value.request.call_args_list]
        self.hosts = [call.args[0] for call in https.call_args_list]
        self.assertEqual(len(self.requests), len(fixtures))
        if not error:
            output.assert_called_once_with(ENV['GITHUB_OUTPUT'], 'a')
            self.marker = output().write.call_args_list[0].args[0]
        for host, (method, path, body, headers) in zip(self.hosts, self.requests):
            if host == 'api.github.com':
                self.assertEqual(method, 'GET')
                self.assertEqual(headers['Authorization'], 'Bearer ' + ENV['GITHUB_TOKEN'])
                self.assertIn('/repos/KratosHome/denoti/actions/', path)
            elif host == 'api.telegram.org':
                self.assertEqual((method, path), ('POST', '/bot' + ENV['DENOTI_ALERTS_TOKEN'] + '/sendMessage'))
                self.assertNotIn('Authorization', headers)
                data = json.loads(body)
                self.assertEqual(data['chat_id'], 987654)
                self.assertIs(data['protect_content'], False)
                self.message = data['text']
                for secret in ENV.values():
                    self.assertNotIn(secret, self.message)
            else:
                self.assertEqual(host, ENV['DENOTI_HEALTH_HOST'])
                self.assertEqual((method, path, body, headers), ('GET', '/healthz', None, {}))

    def test_schedule_scope_and_marker(self):
        for text in ["cron: '2-59/5 * * * *'", 'workflow_dispatch:', 'actions: read',
                     "github.repository == 'KratosHome/denoti' && github.ref == 'refs/heads/main'",
                     'cancel-in-progress: false', "name: Confirmed outage", "if: steps.probe.outputs.down == 'true'"]:
            self.assertIn(text, self.workflow)
        self.assertNotIn('uses:', self.workflow)
        self.assertNotIn(': write', self.workflow)
        self.assertNotIn('${{', self.workflow.split('run: |')[1])

    def test_first_confirmation_then_quiet(self):
        self.execute(EMPTY, OK, SENT)
        self.assertIn('увімкнено', self.message)
        self.assertEqual(self.marker, 'down=false')
        self.assertIn('branch=main&status=success&per_page=1', self.requests[0][1])
        self.execute(HISTORY, jobs('skipped'), OK)
        self.assertTrue(self.requests[1][1].endswith('runs/125/attempts/2/jobs'))
        self.sleep.assert_not_called()

    def test_outage_once_then_recovery(self):
        self.execute(HISTORY, jobs('skipped'), TimeoutError(), 503, SENT)
        self.sleep.assert_called_once_with(15)
        self.assertIn('недоступний', self.message)
        self.assertEqual(self.marker, 'down=true')
        self.execute(HISTORY, jobs('success'), 503, 503)
        self.assertEqual(self.marker, 'down=true')
        self.execute(HISTORY, jobs('success'), OK, SENT)
        self.assertIn('відновлено', self.message)
        self.assertEqual(self.marker, 'down=false')

    def test_first_run_down_and_transient_failures(self):
        self.execute(EMPTY, 302, b'{"status":"ok"}\n', SENT)
        self.assertIn('недоступний', self.message)
        for bad in [TimeoutError(), 302, b'{"status": "ok"}', b'x' * 100, b'bad']:
            self.execute(HISTORY, jobs('skipped'), bad, OK)
            self.sleep.assert_called_once_with(15)
            self.assertEqual(self.marker, 'down=false')

    def test_invalid_secrets_and_unavailable_history_do_not_send(self):
        for key in ENV.keys() - {'GITHUB_OUTPUT'}:
            self.execute(env=dict(ENV, **{key: ''}), error=True)
        for host in ['https://example.org', 'host.example.org:81', 'a@host.example.org', '127.0.0.1']:
            self.execute(env=dict(ENV, DENOTI_HEALTH_HOST=host), error=True)
        for bad in [403, 429, TimeoutError(), b'bad', {}, dict(HISTORY, workflow_runs=[]),
                    dict(EMPTY, total_count=False), dict(HISTORY, total_count=0),
                    dict(HISTORY, workflow_runs=[dict(RUN, head_branch='feature')])]:
            self.execute(bad, error=True)
        for bad in [500, jobs('failure'), dict(jobs('success'), jobs=[])]:
            self.execute(HISTORY, bad, error=True)

    def test_delivery_failure_fails_run_so_next_attempt_retries(self):
        for bad in [403, TimeoutError(), dict(SENT, ok=False),
                    dict(ok=True, result=dict(chat=dict(id=1, type='private'), message_id=3))]:
            self.execute(HISTORY, jobs('skipped'), 503, 503, bad, error=True)
        self.execute(HISTORY, jobs('skipped'), 503, 503, SENT)
        self.assertIn('недоступний', self.message)
