"""Use disposable state and synthetic messages. No requests to GitHub or Telegram."""
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import Mock, patch

import alerts


class Delivery(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.folder = Path(tmp.name)
        self.path = self.folder / 'state.json'
        self.send = Mock(return_value=True)
        for item in (patch('builtins.print'), patch.object(alerts.time, 'sleep')):
            item.start()
            self.addCleanup(item.stop)

    def cycle(self, **sources):
        return alerts.run(self.folder, {k: (k, poll) for k, poll in sources.items()}, self.send)

    def state(self):
        return json.loads(self.path.read_bytes())

    def test_delivery_failure_keeps_cursor_and_unsent_messages(self):
        def deploy(state):
            if state.get('seen'):
                return []
            state['seen'] = True
            return ['failure', 'rollback']

        self.send.side_effect = [True, False, True]
        self.assertFalse(self.cycle(deploy=deploy))
        self.assertEqual(self.state()['queue'], ['rollback'])
        self.assertTrue(self.state()['deploy']['seen'])
        self.assertEqual(self.path.stat().st_mode & 0o777, 0o600)
        self.assertTrue(self.cycle(deploy=deploy))
        self.assertTrue(self.cycle(deploy=deploy))
        self.assertEqual([c.args[0] for c in self.send.call_args_list], ['failure', 'rollback', 'rollback'])

    def test_error_discards_partial_cursor_and_preserves_other_sources(self):
        def broken(state):
            state['cursor'] = 'do-not-store'
            raise ValueError('sensitive details')

        for _ in range(3):
            self.assertFalse(self.cycle(ci=broken, daily=lambda _: ['report']))
        self.assertNotIn('ci', self.state())
        self.assertTrue(self.cycle(ci=lambda _: ['success']))
        self.assertTrue(self.cycle(ci=lambda _: []))
        messages = [c.args[0] for c in self.send.call_args_list]
        self.assertEqual(messages.count('report'), 3)
        self.assertEqual(len(messages), 6)
        self.assertIn('Немає даних', messages[1])
        self.assertIn('відновлено', messages[-2])
        self.assertNotIn('sensitive', ''.join(messages) + self.path.read_text())

    def test_queue_is_bounded_and_drained_in_order(self):
        messages = [str(i) for i in range(alerts.LIMIT + 20)]
        self.assertFalse(self.cycle(ci=lambda _: messages))
        self.assertEqual(len(self.state()['queue']), alerts.LIMIT - 6)
        self.assertIn('пропущено', self.send.call_args_list[0].args[0])
        self.assertEqual(self.state()['queue'][-1], messages[-1])

    def test_corrupt_state_never_replays_old_messages(self):
        self.path.write_text('bad json')
        with self.assertRaises(ValueError):
            self.cycle(daily=lambda _: ['report'])
        self.send.assert_not_called()
