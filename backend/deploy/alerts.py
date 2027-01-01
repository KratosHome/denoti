#!/usr/bin/python3
"""Observe releases and VPS health independently of production and its health timer."""
from copy import deepcopy
import fcntl
import json
import os
from pathlib import Path
import sys
import time

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'monitor'), str(HERE.parent / 'release')]
import alerts_ci
import alerts_daily
import alerts_deploy
import monitor
import monitor_telegram

DATA = Path('/var/lib/denoti-alerts')
SOURCES = {
    'ci': ('GitHub Actions', alerts_ci.poll),
    'deploy': ('розгортання API', alerts_deploy.poll),
    'daily': ('звіт сервера', alerts_daily.poll),
}
LIMIT = 256


def collect(state, sources):
    """Persist each observer's cursor together with exactly the notifications it produced."""
    errors, queue = state['errors'], state['queue']
    for key, (name, poll) in sources.items():
        draft = deepcopy(state.get(key, {}))
        try:
            messages = poll(draft)
            if not isinstance(messages, list) or not all(
                    isinstance(m, str) and 0 < len(m) <= 3500 for m in messages):
                raise ValueError()
        except Exception:
            # Do not include exception contents (journal, DB or transport diagnostics).
            errors[key] = min(3, errors.get(key, 0) + 1)
            if errors[key] == 2:
                queue.append('Denoti · Немає даних моніторингу\nНе вдалося перевірити ' + name + '.')
            continue
        if errors.pop(key, 0) >= 2:
            queue.append('Denoti · Моніторинг відновлено\nЗнову доступні дані про ' + name + '.')
        state[key] = draft
        queue.extend(messages)
    if len(queue) > LIMIT:
        queue[:-LIMIT + 1] = ['Denoti · Частину старих сповіщень пропущено через переповнення черги.']


def run(folder, sources, send):
    with (folder / '.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        path = folder / 'state.json'
        state = json.loads(path.read_bytes()) if path.exists() else dict(errors={}, queue=[])
        collect(state, sources)
        state['at'] = int(time.time())
        monitor.write_json(path, state)
        queue = state['queue']
        # Bound each invocation. A failed request keeps that message and everything after it.
        for index in range(min(len(queue), 6)):
            if index:
                time.sleep(1.1)
            if not send(queue[0]):
                break
            queue.pop(0)
            monitor.write_json(path, state)
        for key in sources:
            print(key.upper() + ('=unavailable' if key in state['errors'] else '=ok'))
        print(f'PENDING={len(queue)}')
        return not queue and not state['errors']


if __name__ == '__main__':
    os.umask(0o077)
    try:
        ok = run(DATA, SOURCES, monitor_telegram.send)
    except Exception:
        print('ALERTS=failed', file=sys.stderr)
        sys.exit(1)
    sys.exit(0 if ok else 1)
