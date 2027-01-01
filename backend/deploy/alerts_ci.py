"""Observe release CI independently of the production deployment gate."""
import release_gate as gate

REPO = 'KratosHome/denoti'
REPO_ID = 1498979586
RUNS = 'actions/workflows/denoti-release.yml/runs?branch=main&event=push&per_page=10'
FAILURES = ('failure', 'timed_out')


def _runs():
    try:
        runs = gate._get(REPO, RUNS)['workflow_runs']
        if not isinstance(runs, list) or len(runs) > 10:
            raise ValueError()
        for run in runs:
            if (run['event'] != 'push' or run['head_branch'] != 'main'
                    or run['path'] not in (gate.WORKFLOW, gate.WORKFLOW + '@main',
                                           gate.WORKFLOW + '@refs/heads/main')
                    or not gate.SHA.fullmatch(run['head_sha'])
                    or any(type(run[k]) is not int or run[k] <= 0
                           for k in ('id', 'run_number', 'run_attempt'))
                    or not isinstance(run['status'], str) or 'conclusion' not in run):
                raise ValueError()
            for repo in (run['repository'], run['head_repository']):
                if type(repo['id']) is not int or repo['id'] != REPO_ID or repo['full_name'] != REPO:
                    raise ValueError()
        if len({run['run_number'] for run in runs}) != len(runs):
            raise ValueError()
        return sorted(runs, key=lambda run: run['run_number'])
    except gate.ERRORS:
        raise ValueError('Release CI status unavailable') from None


def _job(run, attempt):
    """Use only known job and step names. Missing details must not suppress a failure."""
    try:
        endpoint = f"actions/runs/{run['id']}/attempts/{attempt}/jobs"
        job, = gate._get(REPO, endpoint)['jobs']
        if (job['name'] == 'Verify backend' and job['status'] == 'completed'
                and job['run_id'] == run['id'] and job['head_sha'] == run['head_sha']
                and job.get('run_attempt', attempt) == attempt and job['conclusion'] in FAILURES):
            step = next((s['name'] for s in job['steps'] if s['name'] in gate.REQUIRED
                         and s['conclusion'] in FAILURES), '')
            return job['conclusion'], step
    except gate.ERRORS:
        pass
    return None, ''


def _message(run, attempt, result, step=''):
    title = {'failure': 'Збірка бекенду не пройшла',
             'timed_out': 'Вичерпано час збірки бекенду',
             'success': 'Збірка бекенду знову успішна'}[result]
    detail = f'\nКрок — {step}' if step else ''
    return (f"Denoti · GitHub Actions\n{title} · main · {run['head_sha'][:7]}{detail}\n"
            f"https://github.com/{REPO}/actions/runs/{run['id']}/attempts/{attempt}")


def poll(state: dict) -> list[str]:
    """Process new attempts in push order. A late older result cannot reopen a newer green run."""
    runs = _runs()
    if not runs:
        return []
    if 'number' not in state:
        runs = runs[-1:]
        number, attempt = runs[0]['run_number'], runs[0]['run_attempt'] - 1
    else:
        number, attempt = state['number'], state['attempt']
    failed = state.get('failed', False)
    messages = []
    # Share the public GitHub API budget with the deployer. At most one extra call per poll.
    details = True
    for run in runs:
        current, retry = run['run_number'], run['run_attempt']
        if (current, retry) <= (number, attempt):
            continue
        result = run['conclusion'] if run['status'] == 'completed' else None
        previous = attempt if current == number else 0
        if details and retry > previous + 1 and not failed and result not in FAILURES:
            # A failed attempt and its rerun may both finish between two checks.
            reason, step = _job(run, retry - 1)
            details = False
            if reason:
                messages.append(_message(run, retry - 1, reason, step))
                failed = True
            number, attempt = current, retry - 1
        if result in FAILURES:
            step = _job(run, retry)[1] if details else ''
            details = False
            messages.append(_message(run, retry, result, step))
            failed = True
        elif result == 'success' and failed:
            messages.append(_message(run, retry, result))
            failed = False
        if run['status'] == 'completed':
            number, attempt = current, retry
    state.update(number=number, attempt=attempt, failed=failed)
    return messages
