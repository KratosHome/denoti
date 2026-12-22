"""Read-only GitHub Actions checks. The VPS separately pins the workflow bytes."""
import http.client
import json
import re
import ssl
from typing import Optional

WORKFLOW = '.github/workflows/denoti-release.yml'
REQUIRED = (
    'Check out revision', 'Set up Node.js', 'Install dependencies',
    'Type-check backend', 'Test backend with PostgreSQL',
    'Test deployment tools', 'Build API image',
)
SHA = re.compile('[0-9a-f]{40}')
REPO = re.compile('[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9_.-]{1,100}')
MAX_BYTES = 512 * 1024
ERRORS = (http.client.HTTPException, OSError, ValueError, TypeError, KeyError,
          RecursionError, OverflowError)


def _get(repo, endpoint):
    connection = http.client.HTTPSConnection('api.github.com', timeout=8,
                                            context=ssl.create_default_context())
    try:
        connection.request('GET', f'/repos/{repo}/{endpoint}', headers={
            'Accept': 'application/vnd.github+json',
            'User-Agent': 'Denoti-release-check',
            'X-GitHub-Api-Version': '2026-03-10',
            'Cache-Control': 'no-cache',
        })
        response = connection.getresponse()
        if response.status != 200:
            raise ValueError()
        length = response.length
        body = response.read(MAX_BYTES + 1)
        if len(body) > MAX_BYTES or (length is not None and length != len(body)):
            raise ValueError()
        return json.loads(body)
    finally:
        connection.close()


def _success(record):
    return record['status'] == 'completed' and record['conclusion'] == 'success'


def _run(repo, repo_id):
    if (not REPO.fullmatch(repo) or repo.split('/')[1] in ('.', '..')
            or type(repo_id) is not int or repo_id <= 0):
        return None
    # Filtering by success here could select an older run after a failed push.
    data = _get(repo, 'actions/workflows/denoti-release.yml/runs?branch=main&event=push&per_page=1')
    runs = data['workflow_runs']
    if not isinstance(runs, list) or len(runs) != 1:
        return None
    run = runs[0]
    if (not _success(run) or run['event'] != 'push' or run['head_branch'] != 'main'
            or not SHA.fullmatch(run['head_sha'])
            or run['path'] not in (WORKFLOW, WORKFLOW + '@main', WORKFLOW + '@refs/heads/main')):
        return None
    for source in (run['repository'], run['head_repository']):
        if (type(source['id']) is not int or source['id'] != repo_id
                or source['full_name'] != repo):
            return None
    if any(type(run[k]) is not int or run[k] <= 0 for k in ('id', 'run_attempt')):
        return None
    return run


def latest(repo: str, repo_id: int) -> Optional[str]:
    """Discover candidates cheaply. Never use this preliminary result to activate an image."""
    try:
        run = _run(repo, repo_id)
        return run['head_sha'] if run else None
    except ERRORS:
        return None


def _job_ok(data, run):
    jobs = data['jobs']
    if data['total_count'] != 1 or not isinstance(jobs, list) or len(jobs) != 1:
        return False
    job = jobs[0]
    if (job['name'] != 'Verify backend' or job['run_id'] != run['id']
            or job['head_sha'] != run['head_sha'] or not _success(job)
            or job.get('run_attempt', run['run_attempt']) != run['run_attempt']):
        return False
    # Ignore GitHub's auxiliary setup/cleanup steps, never a missing or skipped test.
    steps = job['steps']
    return (isinstance(steps, list)
            and [s['name'] for s in steps if s['name'] in REQUIRED] == list(REQUIRED)
            and all(_success(s) for s in steps if s['name'] in REQUIRED))


def verified(repo: str, repo_id: int, sha: str) -> bool:
    """Recheck CI for this attempt and check the exact main tip last, just before activation."""
    try:
        if not SHA.fullmatch(sha):
            return False
        run = _run(repo, repo_id)
        if not run or run['head_sha'] != sha:
            return False
        jobs = _get(repo, f"actions/runs/{run['id']}/attempts/{run['run_attempt']}/jobs")
        if not _job_ok(jobs, run):
            return False
        branch = _get(repo, 'branches/main')
        return branch['name'] == 'main' and branch['commit']['sha'] == sha
    except ERRORS:
        return False
