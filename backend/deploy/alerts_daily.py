"""Kyiv daily digest and SSH alerts. Only fixed labels and aggregate counts leave the VPS."""
import datetime as dt
import json
from pathlib import Path
import re
import shutil
import subprocess as sp
import time
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

PROC = Path('/proc')
STATUS = Path('/var/lib/denoti-monitor/status.json')
GIB = 1024 ** 3
SSH_THRESHOLD = 20
SSH_LIMIT = 1000
UNKNOWN = 'немає даних'
CHECKS = {'api': 'API', 'postgres': 'PostgreSQL', 'cleanup': 'очищення черги',
          'tls': 'TLS', 'disk': 'диск', 'telegram': 'Telegram'}
PROFILES = b"""
SELECT count(*),
       count(*) FILTER (WHERE p.created_at > statement_timestamp() - interval '24 hours'),
       count(*) FILTER (WHERE EXISTS (
           SELECT 1 FROM denoti.sessions s WHERE s.profile_id = p.id
             AND s.created_at > statement_timestamp() - interval '24 hours'
       ))
FROM denoti.profiles p
WHERE EXISTS (SELECT 1 FROM denoti.login_methods m WHERE m.profile_id = p.id);
"""


def _optional(probe, *args):
    try:
        return probe(*args)
    except Exception:
        # Probe errors can contain DB details or subprocess output.
        return None


def _kyiv(now):
    try:
        zone = ZoneInfo('Europe/Kyiv')
    except ZoneInfoNotFoundError:
        zone = ZoneInfo('Europe/Kiev')
    return dt.datetime.fromtimestamp(now, zone)


def _ticks():
    with (PROC / 'stat').open() as source:
        # The last two guest counters are already included in user and nice.
        user, nice, system, idle, wait, irq, softirq, steal = map(int, source.readline().split()[1:9])
    busy = user + nice + system + irq + softirq + steal
    return busy, busy + idle + wait


def _cpu():
    busy, total = _ticks()
    time.sleep(1)
    end_busy, end_total = _ticks()
    if 0 <= end_busy - busy <= end_total - total and end_total > total:
        return f'{(end_busy - busy) / (end_total - total):.0%} за 1 с'


def _ram():
    fields = dict(re.findall(r'^(MemTotal|MemAvailable):\s+(\d+) kB$', (PROC / 'meminfo').read_text(), re.M))
    total, available = int(fields['MemTotal']), int(fields['MemAvailable'])
    if total > 0 and 0 <= available <= total:
        used = total - available
        return f'{used / total:.0%} ({used / 1024**2:.1f} з {total / 1024**2:.1f} ГіБ)'


def _disk():
    disk = shutil.disk_usage('/')
    return f'вільно {disk.free / GIB:.1f} з {disk.total / GIB:.1f} ГіБ ({disk.free / disk.total:.0%})'


def _profiles():
    import monitor_checks
    row = monitor_checks._query(PROFILES)  # Read-only transaction, statement timeout, no column names.
    if re.fullmatch(rb'\d{1,19}\|\d{1,19}\|\d{1,19}', row):
        total, new, active = map(int, row.split(b'|'))
        if max(new, active) <= total:
            return (f'{total} зареєстровано, нових за 24 год — {new}\n'
                    f'Активні за 24 год — {active} (вхід або оновлення сесії)')


def _status(now):
    with STATUS.open('rb') as stream:
        raw = stream.read(4097)
    if len(raw) > 4096:
        return None
    data = json.loads(raw)
    if type(data['at']) is int and 0 <= now - data['at'] <= 900 and isinstance(data['checks'], dict):
        return data['checks']


def _health(checks):
    failed = [label for key, label in CHECKS.items() if checks.get(key) is False]
    unknown = [label for key, label in CHECKS.items() if type(checks.get(key)) is not bool]
    parts = []
    if failed:
        parts.append('збій — ' + ', '.join(failed))
    if unknown:
        parts.append(UNKNOWN + ' — ' + ', '.join(unknown))
    return '. '.join(parts) or 'API, PostgreSQL, черга, TLS, диск і Telegram у нормі'


def _ssh_events(now):
    # Restrict output inside journald. Do not retrieve usernames, addresses or message bodies.
    result = sp.run([
        'journalctl', '-q', '--no-pager', '-u', 'ssh.service', '-u', 'sshd.service',
        '--since', f'@{now - 600}', '--until', f'@{now}', '-n', str(SSH_LIMIT),
        '--grep=^(Failed (password|publickey|keyboard-interactive(/pam)?) |Invalid user )',
        '-o', 'cat', '--output-fields=PRIORITY',
    ], stdin=sp.DEVNULL, stdout=sp.PIPE, stderr=sp.PIPE, timeout=5)
    # journalctl --grep returns 1 without diagnostics when no entries match.
    if result.returncode == 1 and not result.stderr and not result.stdout:
        return 0
    if result.returncode == 0 and re.fullmatch(rb'(?:[0-7]\n)*', result.stdout):
        return result.stdout.count(b'\n')


def _ssh_count(events):
    if events is None:
        return UNKNOWN
    return f'{SSH_LIMIT}+' if events >= SSH_LIMIT else str(events)


def _digest(local, events):
    checks = _optional(_status, int(time.time())) or {}
    backup = checks.get('backup')
    return '\n'.join([
        f'Denoti · Стан сервера · {local:%d.%m.%Y, %H:%M} (Київ)',
        'Моніторинг — ' + _health(checks),
        'Резервна копія на VPS — ' + ('підтверджено' if backup is True else 'збій' if backup is False else UNKNOWN),
        'CPU — ' + (_optional(_cpu) or UNKNOWN),
        'RAM — ' + (_optional(_ram) or UNKNOWN),
        'Диск VPS — ' + (_optional(_disk) or UNKNOWN),
        'Профілі — ' + (_optional(_profiles) or UNKNOWN),
        'Відмови SSH за 10 хв — ' + _ssh_count(events),
    ])


def poll(state: dict) -> list[str]:
    """Caller persists this source's state and queues returned messages together."""
    now = int(time.time())
    messages = []
    events = _optional(_ssh_events, now)
    if events is not None:
        high = events >= SSH_THRESHOLD
        if high != state.get('ssh_alert', False):
            title = 'Підозріла активність SSH' if high else 'Кількість відмов SSH нижча за поріг'
            messages.append(f'Denoti · {title}\nВідмови SSH за 10 хв — {_ssh_count(events)}. Поріг — {SSH_THRESHOLD}.')
            state['ssh_alert'] = high

    local = _optional(_kyiv, now)
    if local is not None:
        day = local.date()
        previous = state.get('last_report')
        if previous is None or (local.hour >= 9 and previous < day.isoformat()):
            messages.append(_digest(local, events))
            # A first-run preview before 09:00 must not replace this morning's report.
            state['last_report'] = (day if local.hour >= 9 else day - dt.timedelta(days=1)).isoformat()
    return messages
