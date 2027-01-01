"""Offline tests for the operator helper. All GitHub, SSH and Keychain calls are mocked."""
import io
from pathlib import Path
import subprocess as sp
import tarfile
import unittest
from unittest.mock import call, patch

import setup_alerts as setup


class SetupTests(unittest.TestCase):
    def test_package_contains_only_observers_and_units(self):
        with tarfile.open(fileobj=io.BytesIO(setup.pack())) as tar:
            self.assertEqual(tuple(tar.getnames()), setup.FILES)
            for entry in tar:
                self.assertTrue(entry.isfile())
                self.assertNotIn('/', entry.name)
                self.assertNotIn(entry.name, ('telegram.json', '.env.support', 'release.py'))
        sp.run(['bash', '-n', '-c', setup.RUNNER], check=True)
        sp.run(['bash', '-n', str(setup.HERE / 'install-alerts.sh')], check=True)

    def test_vps_setup_does_not_export_credentials_if_github_unavailable(self):
        with patch.object(setup, 'credential', side_effect=ValueError()), \
                patch.object(setup, 'install', return_value=None) as install, \
                patch.object(setup, 'github') as github, patch('builtins.print'):
            self.assertFalse(setup.setup())
        work, recipient = install.call_args.args
        self.assertEqual(recipient, '')
        self.assertFalse(work.exists())
        github.assert_not_called()

    def test_secrets_are_sealed_and_verified_before_reporting_success(self):
        key = dict(key='YQ==', key_id='fixture')
        secrets = dict(DENOTI_HEALTH_HOST='api.example.org', DENOTI_ALERTS_CHAT_ID='1',
                       DENOTI_ALERTS_TOKEN='sensitive')
        replies = [key]
        expected = [call('gh', 'public-key')]
        for name in secrets:
            replies.extend([None, dict(name=name)])
            expected.extend([call('gh', name, dict(encrypted_value='sealed', key_id='fixture')),
                             call('gh', name)])
        with patch.object(setup, 'credential', return_value='gh'), patch.object(setup.sp, 'run'), \
                patch.object(setup.sp, 'check_output', return_value=b'public'), \
                patch.object(setup, 'install', return_value=secrets), patch('builtins.print') as output, \
                patch.object(setup, 'encrypt', return_value='sealed'), \
                patch.object(setup, 'github', side_effect=replies) as github:
            self.assertTrue(setup.setup())
        self.assertEqual(github.call_args_list, expected)
        self.assertNotIn('sensitive', str(output.call_args_list))

    def test_rejects_unexpected_remote_path_and_cleans_valid_stage_on_error(self):
        remote = '/dev/shm/denoti-alerts.12345678'
        with patch.object(setup, 'connection', return_value=(['ssh'], 'target', 'api.example.org')), \
                patch.object(setup.sp, 'check_output', side_effect=[b'/tmp/bad', remote.encode()]), \
                patch.object(setup.sp, 'run', side_effect=[None, TimeoutError(), None]) as command, \
                patch('builtins.print'):
            with self.assertRaises(ValueError):
                setup.install(Path('.'), '')
            command.assert_not_called()
            with self.assertRaises(TimeoutError):
                setup.install(Path('.'), 'public')
        args = command.call_args.args[0]
        self.assertIn(f'rmdir -- {remote}', args[-1])
        self.assertEqual(command.call_count, 3)
