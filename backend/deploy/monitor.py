#!/usr/bin/python3
"""Denoti monitoring. Persist only fixed signal codes, counters and check times."""
import fcntl
import json
import os
from pathlib import Path
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
SERVER = Path('/var/lib/denoti-monitor')
HOST = Path('/etc/denoti-monitor/host')
LABELS = {
    'api': 'API через HTTPS',
    'postgres': 'PostgreSQL',
    'cleanup': 'очищення черги',
    'tls': 'TLS або строк сертифіката',
    'disk': 'вільне місце на VPS',
    'backup': 'копія на VPS',
    'telegram': 'сповіщення Telegram',
    'monitor': 'статус VPS через SSH',
    'public': 'доступність API з Mac',
    'mac_backup': 'резервна копія сервера на Mac',
}
FIRST, PENDING, SENT = 1, 2, 3
BACKUP_FAILURES = {
    'download_failed': 'Не вдалося завантажити резервну копію сервера на Mac.',
    'verification_failed': 'Резервна копія сервера на Mac не пройшла перевірку.',
    'timeout': 'Вичерпано час на отримання й перевірку резервної копії сервера на Mac.',
}


def write_json(path, data, share=False):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        tmp = Path(stream.name)
        try:
            stream.write(json.dumps(data, sort_keys=True).encode())
            stream.flush()
            os.fsync(stream.fileno())
            if share:
                os.chown(tmp, 0, path.parent.stat().st_gid)
                tmp.chmod(0o640)
            os.replace(tmp, path)
        finally:
            tmp.unlink(missing_ok=True)


def update(state, checks, notify, test=False, *, backup_status=None):
    failed, recovered, missed = [], [], []
    # Missing signals are unknown, e.g. when the VPS cannot be reached over SSH.
    for key, ok in checks.items():
        if key not in LABELS or type(ok) is not bool:
            raise ValueError()
        previous = state.get(key)
        if ok:
            if previous == SENT:
                recovered.append(key)
            elif previous == PENDING:
                missed.append(key)
            else:
                state.pop(key, None)
        elif previous is None:
            state[key] = FIRST
        elif previous != SENT:
            state[key] = PENDING
            failed.append(key)

    lines = []
    for prefix, keys, backup_text in [
        ('Збій', failed, BACKUP_FAILURES.get(backup_status,
                                            'Не вдалося підтвердити резервну копію сервера на Mac.')),
        ('Відновлено', recovered, 'Резервну копію сервера на Mac підтверджено.'),
        ('Збій під час недоступності сповіщень, уже відновлено', missed,
         'Була затримка перевірки резервної копії сервера на Mac. Зараз усе гаразд.'),
    ]:
        if 'mac_backup' in keys:
            lines.append(backup_text)
        labels = [LABELS[k] for k in keys if k != 'mac_backup']
        if labels:
            lines.append(prefix + ' — ' + ', '.join(labels))
    if not lines:
        return True
    title = 'Denoti · Тест' if test else 'Denoti'
    if not notify(title + '\n' + '\n'.join(lines)):
        return False
    for key in failed:
        state[key] = SENT
    for key in recovered + missed:
        del state[key]
    return True


def simulate(notify):
    # Same path as real alerts, in-memory state only. No dependency is stopped.
    state, events = {}, []

    def delivery(text):
        if events:
            time.sleep(2)
        events.append(text)
        return notify(text)

    for ok in (False, False, False, True):
        if not update(state, {'api': ok}, delivery, test=True):
            raise RuntimeError()
    if state or len(events) != 2:
        raise RuntimeError()


def run(directory, probe, notify, server=False, retry_backup=None):
    with (directory / '.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        path = directory / 'state.json'
        state = json.loads(path.read_bytes()) if path.exists() else {}
        if not isinstance(state, dict) or any(k not in LABELS or type(v) is not int or
                                              v not in (FIRST, PENDING, SENT) for k, v in state.items()):
            raise ValueError()
        now = int(time.time())
        checks = dict(probe(now))
        status = {'checks': checks}
        if server:
            import monitor_telegram as tg
            delivered = update(state, checks, notify)
            checks['telegram'] = delivered and tg.healthy()
        else:
            backup = checks.get('mac_backup')
            if isinstance(backup, str):
                if backup == 'waiting':
                    # Neither a failure nor a recovery. Keep the current incident open.
                    del checks['mac_backup']
                elif backup in BACKUP_FAILURES:
                    checks['mac_backup'] = False
                else:
                    raise ValueError()
                status['mac_backup_status'] = backup
            delivered = update(state, checks, notify, backup_status=status.get('mac_backup_status'))
        write_json(path, state)
        write_json(directory / 'status.json', {'at': int(time.time()), **status}, share=server)
        if (retry_backup and checks.get('backup') and checks.get('mac_backup') is False
                and state.get('mac_backup') == FIRST):
            retry_backup(now)
        if not delivered and not server:
            raise RuntimeError()


def main(args):
    os.umask(0o077)
    sys.path.insert(0, str(HERE))
    if args == ['server']:
        import monitor_checks
        import monitor_telegram as tg
        host = HOST.read_text().strip()
        run(SERVER, lambda now: monitor_checks.collect(host, now), tg.send, server=True)
    elif len(args) == 3 and args[0] == 'pair':
        import monitor_telegram as tg
        if tg.FILE.exists() and tg.healthy():
            print('TELEGRAM_CONFIGURED=pass')
            return
        credentials = tg.pair(args[1], Path(args[2]).read_text().strip())
        if credentials is None:
            print('TELEGRAM_CONFIGURED=pending')
            return
        simulate(lambda text: tg.send(text, credentials))
        tg.save(credentials)
        print('TELEGRAM_TEST=pass')
        print('TELEGRAM_CONFIGURED=pass')
    elif args == ['mac-test']:
        import monitor_mac
        simulate(monitor_mac.notify)
        print('MAC_TEST=pass')
    elif len(args) == 3 and args[0] == 'mac':
        import monitor_mac
        run(HERE, lambda now: monitor_mac.collect(args[1], args[2], now),
            monitor_mac.notify, retry_backup=monitor_mac.retry_backup)
    else:
        raise ValueError()


if __name__ == '__main__':
    try:
        main(sys.argv[1:])
    except (Exception, KeyboardInterrupt):
        print('MONITOR=failed', file=sys.stderr)
        sys.exit(1)
