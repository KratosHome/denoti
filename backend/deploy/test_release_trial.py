"""Exercise the real transition utility without starting any Docker resources."""
from pathlib import Path
import subprocess as sp
import unittest
from unittest.mock import patch

import release_trial as trial

DB, OLD, NEW = ['sha256:' + char * 64 for char in 'abc']
CHECKER = Path(__file__).with_name('check-api.mjs')


class TrialTests(unittest.TestCase):
    def setUp(self):
        self.ids = {}
        self.checked = []
        self.removed = []
        self.fail_at = None
        self.changed_at = None
        self.snapshots = 0
        run = patch.object(trial.sp, 'run', side_effect=self.command)
        self.run = run.start()
        self.addCleanup(run.stop)

    def command(self, argv, *, input, stdout, stderr, timeout, check):
        self.assertEqual(argv[0], 'docker')
        self.assertTrue(check and 0 < timeout <= 45)
        self.assertEqual((stdout, stderr), (sp.PIPE, sp.DEVNULL))
        args = argv[1:]
        output = ''
        if args[:2] == ['network', 'create']:
            self.assertEqual(args[2], '--internal')
            self.network = args[3]
            self.marker = self.network.split('-')[-1]
            self.assertRegex(self.marker, '^[a-f0-9]{32}$')
            output = 'f' * 64
        elif args[0] == 'create':
            for flag in ['--pull=never', '--read-only', '--cap-drop=ALL',
                         '--security-opt=no-new-privileges', '--log-driver=none']:
                self.assertIn(flag, args)
            self.assertEqual(args[args.index('--network') + 1], self.network)
            self.assertFalse(set(args) & {'--mount', '-v', '--volume', '--env-file', '-p', '--publish'})
            output = str(len(self.ids) + 1) * 64
            if '--user=postgres' in args:
                self.assertEqual(args[-3], DB)
                self.assertIn('--network-alias=trial-db', args)
                self.assertTrue(args[args.index('--tmpfs') + 1].startswith('/var/lib/postgresql/data:'))
                self.ids[output] = DB
            else:
                self.assertIn('--user=node', args)
                url = args[args.index('--env') + 1]
                self.assertRegex(url, r'^DATABASE_URL=postgresql://denoti:[a-z0-9]+@trial-db:5432/denoti$')
                self.assertEqual(url, getattr(self, 'url', url))
                self.url = url
                self.ids[output] = args[-1]
        elif args[0] == 'start':
            self.assertIn(args[1], self.ids)
        elif args[0] == 'inspect':
            output = self.ids[args[-1]]
        elif args[0] == 'exec' and 'node' in args:
            self.checked.append(self.ids[args[2]])
            self.assertIn(CHECKER.read_bytes(), input)
            self.assertIn(self.url.split('=', 1)[1].encode(), input)
            if len(self.checked) == self.fail_at:
                raise sp.CalledProcessError(1, argv)
        elif args[0] == 'exec' and 'psql' in args:
            self.assertEqual(self.ids[args[2]], DB)
            if b'pg_control_system' in input:
                self.snapshots += 1
                output = ('555' if self.changed_at == self.snapshots else '123') + '|' + self.marker
            elif b'CREATE ROLE' in input:
                self.assertIn(b'NOSUPERUSER', input)
            else:
                self.assertIn(self.marker.encode(), input)
        elif args[0] == 'exec':
            self.assertIn('pg_isready', args[-1])
        elif args[0] == 'rm':
            self.assertIn(args[-1], self.ids)
            self.removed.append(args[-1])
        elif args[:2] == ['network', 'rm']:
            self.assertEqual(args[-1], 'f' * 64)
            self.assertCountEqual(self.removed, self.ids.keys())
        else:
            self.fail('Unexpected Docker operation')
        return sp.CompletedProcess(argv, 0, output.encode())

    def assert_clean(self):
        self.assertEqual(self.run.call_args.args[0], ['docker', 'network', 'rm', 'f' * 64])
        self.assertEqual(self.removed[-1], '1' * 64)

    def test_rollback_requires_all_three_images_verified(self):
        trial.trial(DB, OLD, NEW, CHECKER)
        self.assertEqual(self.checked, [OLD, NEW, OLD])
        self.assertEqual(self.snapshots, 4)
        self.assert_clean()

    def test_real_candidate_failure_is_not_a_successful_drill(self):
        self.fail_at = 2
        with self.assertRaisesRegex(RuntimeError, 'Trial image failed verification'):
            trial.trial(DB, OLD, NEW, CHECKER)
        self.assertEqual(self.checked, [OLD, NEW, OLD])
        self.assert_clean()

    def test_candidate_database_change_fails(self):
        self.changed_at = 3
        with self.assertRaisesRegex(RuntimeError, 'Trial image failed verification'):
            trial.trial(DB, OLD, NEW, CHECKER)
        self.assert_clean()

    def test_rollback_database_change_fails(self):
        self.changed_at = 4
        with self.assertRaisesRegex(RuntimeError, 'Trial database changed'):
            trial.trial(DB, OLD, NEW, CHECKER)
        self.assert_clean()

    def test_rollback_health_failure_is_propagated(self):
        self.fail_at = 3
        with self.assertRaisesRegex(RuntimeError, 'Trial Docker command failed'):
            trial.trial(DB, OLD, NEW, CHECKER)
        self.assert_clean()

    def test_reject_mutable_image_before_docker(self):
        with self.assertRaises(ValueError):
            trial.trial(DB, OLD, 'denoti:latest', CHECKER)
        self.run.assert_not_called()
