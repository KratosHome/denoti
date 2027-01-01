"""Observe real API deployments without changing the release service or its state."""
import json
from pathlib import Path
import re
import subprocess as sp

DATA = Path('/var/lib/denoti-release')
UNIT = 'denoti-release.service'
SHA = re.compile('[a-f0-9]{40}')
STAGES = {
    'start': 'запуск служби оновлення',
    'discover': 'пошук нової версії',
    'ci': 'перевірка результату GitHub Actions',
    'source': 'перевірка файлів релізу',
    'build': 'збірка образу Docker',
    'trial': 'тестове розгортання',
    'prepare': 'підготовка до перемикання',
    'confirm': 'повторна перевірка версії',
    'promote': 'перемикання API',
}
PHASES = set(STAGES) | {'rolled_back', 'recover'}
TITLE = 'Denoti · VPS\n'


def _read(*args):
    return sp.run(args, stdin=sp.DEVNULL, stdout=sp.PIPE, stderr=sp.DEVNULL,
                  timeout=5, check=True).stdout


def _journal(cursor):
    raw = _read('journalctl', '--no-pager', '--quiet', '--unit=' + UNIT, '--lines=256',
                '--output=json', '--output-fields=_SYSTEMD_UNIT,_UID,_PID,UNIT,UNIT_RESULT,MESSAGE')
    if len(raw) > 2 * 1024 * 1024:
        raise ValueError()
    events = []
    last = cursor
    for line in raw.splitlines():
        row = json.loads(line)
        last = row['__CURSOR']
        if not isinstance(last, str) or not 0 < len(last) <= 512:
            raise ValueError()
        if last == cursor:
            events.clear()
        elif row.get('_SYSTEMD_UNIT') == UNIT and row.get('_UID') == '0':
            text = row.get('MESSAGE')
            if isinstance(text, str) and len(text) <= 64:
                events.append(text)
        elif (row.get('_PID') == '1' and row.get('UNIT') == UNIT
              and row.get('UNIT_RESULT') not in (None, 'success')):
            events.append('unit_failed')
    return last, events


def _failure(state, phase, restored):
    # A successful rollback also exits nonzero. Never infer recovery from a
    # later zero exit: a normal poll may simply have skipped the rejected SHA.
    messages = []
    if phase in ('rolled_back', 'recover', 'promote'):
        if not state.get('rollback'):
            messages.append(TITLE + 'Не вдалося оновити API під час перемикання версії.')
        if restored:
            messages.append(TITLE + 'Відкат завершено. Попередню версію API відновлено й перевірено.')
        elif not state.get('rollback'):
            messages.append(TITLE + 'Не вдалося підтвердити відкат API. Перевір службу розгортання.')
        state['rollback'] = not restored
    elif state.get('failed') != phase:
        messages.append(TITLE + 'Розгортання API не вдалося. Етап — ' + STAGES[phase] + '.')
    state['failed'] = phase
    return messages


def _deployed(state, revision):
    state.pop('failed', None)
    state['rollback'] = False
    if revision == state['revision']:
        return []
    state['revision'] = revision
    return [TITLE + 'API успішно оновлено й перевірено · ' + revision[:7]]


def poll(state: dict) -> list[str]:
    active = _read('systemctl', 'show', '--property=ActiveState', '--value', UNIT).strip()
    cursor, events = _journal(state.get('cursor'))
    with (DATA / 'state.json').open('rb') as stream:
        raw = stream.read(8193)
    if len(raw) > 8192:
        raise ValueError()
    live = json.loads(raw)
    revision, rejected = live['revision'], live.get('rejected')
    if not SHA.fullmatch(revision) or (rejected is not None and not SHA.fullmatch(rejected)):
        raise ValueError()
    pending = (DATA / 'pending.json').exists()
    idle = active in (b'inactive', b'failed')
    if 'cursor' not in state:
        # Baseline history, retaining the last stage for a currently failed job.
        state.update(revision=revision, rejected=rejected)
        markers = ('PHASE=', 'RELEASE_FAILED=') if active == b'failed' else ('PHASE=',)
        events = [e for e in events if e.startswith(markers)][-1:] if active != b'inactive' else []
    if pending and idle:
        events.append('RELEASE_FAILED=promote')
    elif active == b'failed':
        events.append('unit_failed')

    messages = []
    confirmed = False
    phase = state.get('phase', 'start')
    for index, event in enumerate(events):
        key, _, value = event.partition('=')
        if key == 'PHASE' and value in PHASES:
            phase = value
        elif event == 'RUNTIME=unchanged':
            phase = 'start'
            state.pop('failed', None)
        elif key == 'DEPLOYED' and SHA.fullmatch(value):
            phase = 'start'
            messages.extend(_deployed(state, value))
        elif (key == 'RELEASE_FAILED' and value in PHASES) or (event == 'unit_failed' and phase):
            failure = value or phase
            # release.py intentionally raises after restoring the old image.
            # Another recovery means pending.json survived the previous try.
            following = next((e for e in events[index + 1:] if e in
                              ('PHASE=discover', 'PHASE=recover')), None)
            recovered = following == 'PHASE=discover' or (not following and not pending and rejected is not None)
            restored = failure == 'rolled_back' or (failure == 'recover' and recovered)
            confirmed |= restored
            already_restored = (restored and rejected and state.get('rejected') == rejected
                                and state.get('rollback') is False)
            if not already_restored:
                messages.extend(_failure(state, failure, restored))
            phase = None  # Ignore the corresponding systemd failure notice.

    # A journal rotation can remove the outcome while the release state survives.
    if confirmed:
        state['rejected'] = rejected
    if idle and not pending:
        if rejected and rejected != state.get('rejected'):
            messages.extend(_failure(state, 'rolled_back', True))
        if revision != state['revision']:
            messages.extend(_deployed(state, revision))
        state['rejected'] = rejected
    state.update(cursor=cursor, phase=phase)
    return messages
