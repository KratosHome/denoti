"""Private bot setup and delivery. No network or real Telegram credentials."""
import contextlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('tg', Path(__file__).with_name('monitor_telegram.py'))
tg = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tg)
BOT = 'ExampleNotifyBot'
TOKEN = '123456:' + 'a' * 35
CODE = 'b' * 24
PRIVATE = dict(type='private', id=19)


class Telegram(unittest.TestCase):
    def setUp(self):
        self.calls = []

    def api(self, token, method, **params):
        self.calls.append(method)
        self.assertEqual(token, TOKEN)
        if method == 'getMe':
            return dict(id=123456, username=BOT, is_bot=True)
        if method == 'getWebhookInfo':
            return dict(url='')
        if method == 'getUpdates':
            self.assertNotIn('offset', params)
            return [{'message': {'chat': PRIVATE, 'from': {'id': 19, 'is_bot': False},
                                 'text': '/start ' + CODE}}]
        if method == 'sendMessage':
            self.assertEqual(params, dict(text='Test', chat_id=19, protect_content=False))
            return dict(message_id=1, chat=PRIVATE)
        self.fail()

    def test_setup_and_permissions(self):
        with patch.object(tg, 'request', self.api), patch.object(tg.os, 'isatty', return_value=True), \
                patch.object(tg.getpass, 'getpass', return_value=TOKEN), tempfile.TemporaryDirectory() as folder, \
                patch.object(tg, 'FILE', Path(folder) / 'bot.json'):
            credentials = tg.pair(BOT, CODE)
            self.assertEqual(credentials, (TOKEN, 19))
            self.assertEqual(self.calls, ['getMe', 'getWebhookInfo', 'getUpdates'])
            tg.save(credentials)
            self.assertTrue(tg.healthy())
            self.assertTrue(tg.send('Test'))
            self.assertEqual(tg.FILE.stat().st_mode & 0o777, 0o600)
            tg.FILE.chmod(0o644)
            self.assertFalse(tg.send('Test'))
            self.assertFalse(tg.healthy())

    def test_wrong_bot_never_reads_updates_or_prints_token(self):
        out = io.StringIO()
        with patch.object(tg, 'request', self.api), patch.object(tg.os, 'isatty', return_value=True), \
                patch.object(tg.getpass, 'getpass', return_value=TOKEN), contextlib.redirect_stderr(out):
            with self.assertRaises(ValueError):
                tg.pair('OtherBot', CODE)
        self.assertEqual(self.calls, ['getMe'] * 3)
        self.assertNotIn(TOKEN, out.getvalue())

    def test_delayed_update_uses_the_same_challenge_after_first_poll(self):
        responses = [[], [{'message': {'chat': PRIVATE, 'from': {'id': 19, 'is_bot': False},
                                        'text': '/start unrelated'}}], OSError()]
        def delayed(token, method, **params):
            if method == 'getUpdates':
                self.assertEqual(params['allowed_updates'], ['message'])
                if responses:
                    response = responses.pop(0)
                    if isinstance(response, OSError):
                        raise response
                    return response
            return self.api(token, method, **params)

        out, err = io.StringIO(), io.StringIO()
        with patch.object(tg, 'request', delayed), patch.object(tg.os, 'isatty', return_value=True), \
                patch.object(tg.getpass, 'getpass', return_value=TOKEN), patch.object(tg.time, 'sleep'), \
                contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            self.assertEqual(tg.pair(BOT, CODE), (TOKEN, 19))
        self.assertEqual(out.getvalue().strip(), 'TELEGRAM_WAITING=yes')
        self.assertEqual(err.getvalue().count('/start ' + CODE), 1)
        self.assertNotIn(TOKEN, err.getvalue())

    def test_reply_must_match_destination(self):
        for reply in [None, {'message_id': 1, 'chat': {'id': 33, 'type': 'private'}},
                      {'message_id': 1, 'chat': {'id': 19, 'type': 'group'}}]:
            with patch.object(tg, 'request', return_value=reply):
                self.assertFalse(tg.send('Test', (TOKEN, 19)))

    def test_no_redirect_or_unsafe_method(self):
        with patch.object(tg.http.client, 'HTTPSConnection') as client:
            with self.assertRaises(ValueError):
                tg.request(TOKEN, 'deleteWebhook')
            client.assert_not_called()
            response = client.return_value.getresponse.return_value
            response.status = 302
            with self.assertRaises(ValueError):
                tg.request(TOKEN, 'getMe')
            client.assert_called_once_with('api.telegram.org', timeout=8)
            response.status = 200
            response.read.return_value = json.dumps({'ok': False, 'result': True}).encode()
            with self.assertRaises(ValueError):
                tg.request(TOKEN, 'getMe')
            self.assertEqual(client.return_value.close.call_count, 2)


if __name__ == '__main__':
    unittest.main()
