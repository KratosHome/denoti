"""Offline production orchestration tests. No network or Docker is used."""
import contextlib
import io
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import release as r

SHA = 'a' * 40
OTHER = 'b' * 40
OLD = 'sha256:' + '1' * 64
NEW = 'sha256:' + '2' * 64
DB = 'sha256:' + '3' * 64


class Deployment(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.app = self.root / 'app'
        self.data = self.root / 'data'
        self.app.mkdir()
        self.data.mkdir()
        self.app.joinpath('.env').write_bytes(b'fixture-only')
        self.context(self.app, 'old')
        self.old = r.release_source.fingerprint(self.app)
        self.active = OLD
        self.actions = []
        self.source = 'new'
        self.out = io.StringIO()
        stack = contextlib.ExitStack()
        self.addCleanup(stack.close)
        stack.enter_context(contextlib.redirect_stdout(self.out))
        stack.enter_context(patch.multiple(r, APP=self.app, DATA=self.data, activate=self.activate,
                                           build=lambda *_: NEW, image=self.image, protected=lambda: (),
                                           verify=self.verify, execute=lambda *args, **kw: OLD))
        stack.enter_context(patch.object(r.shutil, 'disk_usage', return_value=type('Disk', (), {'free': 2**35})))
        stack.enter_context(patch.object(r.release_source, 'fetch', self.fetch))
        self.trial = stack.enter_context(patch.object(r.release_trial, 'trial'))
        self.latest = stack.enter_context(patch.object(r.release_gate, 'latest', return_value=SHA))
        self.verified = stack.enter_context(patch.object(r.release_gate, 'verified', return_value=True))
        self.fail = set()

    def context(self, path, version):
        for name in r.release_source.ROOT_FILES | r.release_source.MIGRATIONS | {'src/cli.ts', 'src/main.ts'}:
            file = path / name
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text(version if name.startswith('src/') else 'stable')

    def fetch(self, repo, rev, target, app, workflow):
        self.context(target, self.source)
        return r.release_source.fingerprint(target)

    def activate(self, image):
        self.actions.append(image)
        self.active = image

    def image(self, name):
        return DB if name == 'db' else self.active

    def verify(self, image, _):
        self.assertEqual(self.active, image)
        if self.actions and image in self.fail:
            raise RuntimeError()

    def test_only_promotes_once_and_skips_non_runtime_changes(self):
        r.poll(SHA)
        self.assertEqual(r.read('state.json')['previous'], OLD)
        self.assertEqual((self.app / 'src/main.ts').read_text(), 'new')
        self.assertEqual((self.data / 'previous/src/main.ts').read_text(), 'old')
        self.assertFalse((self.data / 'previous/.env').exists())
        self.assertEqual((self.app / '.env').read_bytes(), b'fixture-only')
        r.poll()
        self.latest.return_value = OTHER
        r.poll()
        self.assertEqual(r.read('state.json')['checked'], OTHER)
        self.assertEqual(r.read('state.json')['revision'], SHA)
        self.assertEqual(self.actions, [NEW])
        self.trial.assert_called_once()

    def test_missing_failed_or_superseded_ci_never_touches_live_api(self):
        self.latest.return_value = None
        r.poll()
        self.latest.return_value = OTHER
        with self.assertRaises(RuntimeError):
            r.poll(SHA)
        self.verified.side_effect = [False, True, False]
        for _ in range(2):
            with self.assertRaises(RuntimeError):
                r.poll()
        self.trial.assert_called_once()
        self.assertFalse(self.actions)
        self.assertFalse(r.read('pending.json'))

    def test_failed_trial_does_not_switch(self):
        self.trial.side_effect = RuntimeError()
        with self.assertRaises(RuntimeError):
            r.poll()
        self.assertFalse(self.actions)
        self.assertFalse(r.read('pending.json'))

    def test_failed_health_reverts_and_quarantines_that_revision(self):
        self.fail = {NEW}
        with self.assertRaises(r.release_transition.RolledBack):
            r.poll()
        r.poll()
        self.assertEqual(self.actions, [NEW, OLD])
        self.assertEqual(self.old, r.release_source.fingerprint(self.app))
        self.assertFalse(r.read('pending.json'))
        self.assertEqual(r.read('state.json')['rejected'], SHA)

    def test_recovery_of_interrupted_switch_runs_before_network(self):
        self.fail = {OLD, NEW}
        with self.assertRaises(RuntimeError):
            r.poll()
        self.assertTrue(r.read('pending.json'))
        self.fail.clear()
        self.latest.reset_mock()
        with self.assertRaisesRegex(RuntimeError, 'interrupted'):
            r.poll()
        self.latest.assert_not_called()
        self.assertFalse(r.read('pending.json'))
        self.assertEqual(self.actions, [NEW, OLD, OLD])
        self.assertEqual(self.old, r.release_source.fingerprint(self.app))

    def test_activation_is_limited_to_api(self):
        with patch.object(r, 'execute') as command:
            ACTIVATE(NEW)
        self.assertEqual(command.call_args_list[0].args, ('docker', 'image', 'tag', NEW, 'denoti-api:latest'))
        args = command.call_args.args
        self.assertEqual(args[:3], ('docker', 'compose', 'up'))
        self.assertEqual(args[-1], 'api')
        self.assertIn('--no-deps', args)
        self.assertIn('--no-build', args)
        self.assertEqual(args[args.index('--pull') + 1], 'never')


ACTIVATE = r.activate
