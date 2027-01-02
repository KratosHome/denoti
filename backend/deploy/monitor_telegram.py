"""Dedicated, private Telegram bot. Credentials never go into argv, env or logs."""
import getpass
import http.client
import json
import os
from pathlib import Path
import re
import stat
import sys
import tempfile
import time
import warnings

FILE = Path('/etc/denoti-monitor/telegram.json')
TOKEN = re.compile(r'[1-9][0-9]{4,19}:[a-zA-Z0-9_-]{30,128}')


def request(token, method, **parameters):
    if not TOKEN.fullmatch(token) or method not in ('getMe', 'getWebhookInfo', 'getUpdates', 'sendMessage'):
        raise ValueError()
    connection = http.client.HTTPSConnection('api.telegram.org', timeout=15 if method == 'getUpdates' else 8)
    try:
        connection.request('POST', f'/bot{token}/{method}', json.dumps(parameters).encode(),
                           {'Content-Type': 'application/json'})
        response = connection.getresponse()
        if response.status != 200:
            raise ValueError()
        data = json.loads(response.read(1024 * 1024))
        if data['ok'] is not True:
            raise ValueError()
        return data['result']
    finally:
        connection.close()


def load():
    info = FILE.lstat()
    if (not stat.S_ISREG(info.st_mode) or info.st_uid != os.geteuid() or info.st_nlink != 1
            or stat.S_IMODE(info.st_mode) != 0o600 or info.st_size > 512):
        raise ValueError()
    token, chat = json.loads(FILE.read_bytes())
    if not TOKEN.fullmatch(token) or type(chat) is not int or chat <= 0:
        raise ValueError()
    return token, chat


def usable(token):
    account = request(token, 'getMe')
    if account.get('is_bot') is not True or account.get('id') != int(token.split(':')[0]):
        raise ValueError()
    return account


def healthy():
    try:
        usable(load()[0])
        return True
    except Exception:
        return False


def send(text, credentials=None):
    try:
        token, chat = credentials or load()
        result = request(token, 'sendMessage', chat_id=chat, text=text, protect_content=False)
        return (result['chat']['id'] == chat and result['chat']['type'] == 'private'
                and type(result['message_id']) is int and result['message_id'] > 0)
    except Exception:
        return False


def match(updates, command):
    for update in updates:
        msg = update.get('message', {})
        chat, sender = msg.get('chat', {}), msg.get('from', {})
        if (msg.get('text') == command and chat.get('type') == 'private'
                and type(chat.get('id')) is int and chat['id'] > 0
                and sender.get('id') == chat['id'] and sender.get('is_bot') is False
                and 'forward_origin' not in msg):
            return chat['id']
    return None


def pair(expected, code):
    if not os.isatty(0) or not re.fullmatch('[A-Za-z0-9_]{5,32}', expected):
        raise ValueError()
    if not re.fullmatch('[a-zA-Z0-9_-]{24,64}', code):
        raise ValueError()
    for attempt in range(3):
        # Never fall back to echoed input on an unsuitable terminal.
        with warnings.catch_warnings():
            warnings.simplefilter('error', getpass.GetPassWarning)
            token = getpass.getpass(f'Токен @{expected} від BotFather (введення приховане): ').strip()
        if not token:
            return None
        try:
            bot = usable(token)
            if bot['username'].lower() == expected.lower():
                break
        except Exception:
            pass
        print('Перевір токен потрібного бота і з’єднання з Telegram.', file=sys.stderr)
    else:
        raise ValueError()
    if request(token, 'getWebhookInfo')['url']:
        print('Цей бот має webhook. Використай окремого бота.', file=sys.stderr)
        raise ValueError()
    username = bot['username']
    if not re.fullmatch('[A-Za-z0-9_]{5,32}', username):
        raise ValueError()
    # Keep the same challenge even if the initial poll is empty or delivery is delayed.
    command = '/start ' + code
    deadline = time.monotonic() + 300
    prompted = False
    while time.monotonic() < deadline:
        try:
            updates = request(token, 'getUpdates', timeout=8 if prompted else 0,
                              limit=100, allowed_updates=['message'])
        except (OSError, http.client.HTTPException):
            time.sleep(3)
            continue
        chat = match(updates, command)
        if chat:
            return token, chat
        if len(updates) >= 100:
            print('Забагато оновлень у бота. Прив’язку зупинено.', file=sys.stderr)
            raise ValueError()
        if not prompted:
            print(f'Очікую повідомлення у приватному чаті https://t.me/{username} протягом 5 хвилин.\n'
                  f'Команда для прив’язки\n{command}', file=sys.stderr, flush=True)
            print('TELEGRAM_WAITING=yes', flush=True)
            prompted = True
        time.sleep(2)
    print('Час прив’язки чату минув.', file=sys.stderr)
    raise TimeoutError()


def save(credentials):
    with tempfile.NamedTemporaryFile(dir=FILE.parent, delete=False) as output:
        tmp = Path(output.name)
        try:
            output.write(json.dumps(credentials).encode())
            output.flush()
            os.fsync(output.fileno())
            os.replace(tmp, FILE)
        finally:
            tmp.unlink(missing_ok=True)
