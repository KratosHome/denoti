#!/usr/bin/env python3
"""Read-only checks for the Ubuntu VPS. Run from backend/ as root. No raw logs or env dumps."""
import datetime as dt
import ipaddress
import json
import os
from pathlib import Path
import re
import stat
import subprocess as sp
import sys

HERE = Path(__file__).resolve().parent
COMPOSE = ['docker', 'compose']
WG_INTERFACE = 'wg-denoti'
WG_SERVER = '10.173.66.1'
WG_CLIENTS = {'10.173.66.2', '10.173.66.3'}
WG_PORT = '51820'
PUBLIC_PORTS = {'80/tcp', '443/tcp', '443/udp', f'{WG_PORT}/udp'}
issues = []
section = 'initialization'


def run(*args, data=None, timeout=30):
    result = sp.run(args, input=data, text=True, stdout=sp.PIPE, stderr=sp.DEVNULL,
                    timeout=timeout, check=True)
    return result.stdout.strip()


def report(key, value):
    if not re.fullmatch(r'[a-zA-Z0-9_.:+,-]{1,100}', str(value)):
        raise ValueError('Unexpected report format')
    print(f'{key}={value}', flush=True)


def check(key, passed):
    report(key, 'pass' if passed else 'review')
    if not passed:
        issues.append(key)


def inspect(cid, field):
    # Request individual runtime fields only. Config.Env can contain passwords.
    return json.loads(run('docker', 'inspect', '--type', 'container',
                          '--format', '{{json .' + field + '}}', cid))


def capabilities(values):
    return {name.upper().removeprefix('CAP_') for name in values or []}


def proxy_restricted(fields, added, dropped, read_only):
    bind_service = 1 << 10  # Linux CAP_NET_BIND_SERVICE
    return (added <= {'NET_BIND_SERVICE'} and 'ALL' in dropped and read_only
            and all(int(fields[key].split()[1]) == 10001 for key in ('Uid', 'Gid'))
            and fields['NoNewPrivs'].strip() == '1'
            and all(int(fields[key], 16) in (0, bind_service) for key in ('CapEff', 'CapBnd')))


def logs_bounded(driver, options):
    if driver != 'json-file':
        return driver == 'local'
    options = options or {}
    # Docker retains one file by default, but has no default json-file size limit.
    return bool(re.fullmatch(r'[1-9][0-9]*(?:[kmgtp]i?)?b?', str(options.get('max-size')), re.I)
                and re.fullmatch(r'[1-9][0-9]*', str(options.get('max-file', '1'))))


def firewall_restricted(status):
    lines = [' '.join(line.partition('#')[0].split()) for line in status.splitlines()]
    expected = {f'{port}{suffix} ALLOW IN Anywhere{suffix}'
                for port in PUBLIC_PORTS for suffix in ('', ' (v6)')}
    expected.update(f'{WG_SERVER} 22/tcp on {WG_INTERFACE} ALLOW IN {ip}' for ip in WG_CLIENTS)
    # LIMIT permits connections too. Duplicates must not mask missing rules.
    permits = [line for line in lines if re.search(r'\b(?:ALLOW|LIMIT)\b', line)]
    return ('Status: active' in lines and any(line.startswith('Default: deny (incoming)') for line in lines)
            and len(permits) == len(expected) and set(permits) == expected)


def network_checks():
    global section
    section = 'firewall'
    check('UFW', firewall_restricted(run('ufw', 'status', 'verbose')))
    # sshd may listen on all addresses. UFW restricts access to the two tunnel peers.
    allowed = PUBLIC_PORTS | {'22/tcp'}
    listeners = []
    for line in run('ss', '-H', '-lntu').splitlines():
        fields = line.split()
        addr, number = fields[4].rsplit(':', 1)
        addr = addr.strip('[]').split('%')[0]
        if addr != '*' and ipaddress.ip_address(addr).is_loopback:
            continue
        listeners.append(f'{number}/{fields[0]}')
    unexpected = sum(port not in allowed for port in listeners)
    report('UNEXPECTED_LISTENERS', unexpected)
    check('HOST_PORTS', unexpected == 0)

    section = 'wireguard'
    unit = f'wg-quick@{WG_INTERFACE}.service'
    # systemctl returns nonzero for an absent, stopped or disabled unit.
    try:
        ready = (run('systemctl', 'is-active', unit) == 'active' and
                 run('systemctl', 'is-enabled', unit) == 'enabled')
    except sp.CalledProcessError:
        ready = False
    check('WIREGUARD_SERVICE', ready)
    if not ready:
        return
    check('WIREGUARD_PORT', run('wg', 'show', WG_INTERFACE, 'listen-port') == WG_PORT and
          f'{WG_PORT}/udp' in listeners)
    links = json.loads(run('ip', '-j', '-4', 'address', 'show', 'dev', WG_INTERFACE))
    check('WIREGUARD_ADDRESS', len(links) == 1 and 'UP' in links[0]['flags'] and
          [(a['local'], a['prefixlen']) for a in links[0]['addr_info']] == [(WG_SERVER, 32)])
    peers = [row.split() for row in run('wg', 'show', WG_INTERFACE, 'allowed-ips').splitlines()]
    check('WIREGUARD_PEERS', len(peers) == len(WG_CLIENTS) and all(len(row) == 2 for row in peers)
          and len({key for key, _ in peers}) == len(peers)
          and {ip for _, ip in peers} == {f'{ip}/32' for ip in WG_CLIENTS})


def host_checks(user):
    global section
    section = 'ssh'
    run('sshd', '-t')
    peer, _, local, port = os.environ['SSH_CONNECTION'].split()
    peer, local = ipaddress.ip_address(peer), ipaddress.ip_address(local)
    for account in ('root', user):
        config = run('sshd', '-T', '-C', f'user={account},host={peer},addr={peer},laddr={local},lport={int(port)}')
        check('SSH_ROOT' if account == 'root' else 'SSH_ADMIN', {
            'permitrootlogin no', 'pubkeyauthentication yes', 'passwordauthentication no',
            'kbdinteractiveauthentication no', 'authenticationmethods publickey',
            'permitemptypasswords no', 'maxauthtries 4', 'port 22'
        } <= set(config.splitlines()))
    check('DOCKER_GROUP', 'docker' not in run('id', '-nG', user).split())
    run('fail2ban-client', 'status', 'sshd')
    check('FAIL2BAN', [int(run('fail2ban-client', 'get', 'sshd', option))
                       for option in ('maxretry', 'findtime', 'bantime')] == [5, 600, 3600])
    section = 'host'
    for service in ['docker.service', 'ssh.service', 'fail2ban.service', 'apt-daily-upgrade.timer']:
        run('systemctl', 'is-active', '--quiet', service)
    apt_conf = run('apt-config', 'dump')
    check('AUTO_UPDATES', all('APT::Periodic::' + setting + ' "1";' in apt_conf
                              for setting in ['Update-Package-Lists', 'Unattended-Upgrade']))
    report('REBOOT_REQUIRED', 'yes' if Path('/var/run/reboot-required').exists() else 'no')
    try:
        import apt
        cache = apt.Cache(memonly=True)
        count = sum(pkg.is_upgradable and any((origin.archive or '').endswith('-security')
                    for version in pkg.versions if version > pkg.installed for origin in version.origins)
                    for pkg in cache if pkg.is_installed)
        report('SECURITY_UPDATES_CACHED', count)
    except Exception:
        report('SECURITY_UPDATES_CACHED', 'unknown')
    settings = Path('.env')
    check('ENV_PERMISSIONS', not settings.is_symlink() and settings.is_file() and
          settings.stat().st_uid == 0 and stat.S_IMODE(settings.stat().st_mode) == 0o600)
    network_checks()


def container_checks():
    global section
    section = 'docker'
    ids = {name: run(*COMPOSE, 'ps', '--quiet', name) for name in ('api', 'db', 'proxy')}
    check('RUNNING_CONTAINERS', len(set(ids.values())) == 3 and
          set(run('docker', 'ps', '--no-trunc', '-q').split()) == set(ids.values()))
    for name, cid in ids.items():
        if not re.fullmatch(r'[a-f0-9]{64}', cid):
            raise ValueError('Unexpected container count')
        section = name
        key = name.upper()
        added = capabilities(inspect(cid, 'HostConfig.CapAdd'))
        check(key + '_ISOLATION', not inspect(cid, 'HostConfig.Privileged')
              and inspect(cid, 'HostConfig.PidMode') != 'host'
              and inspect(cid, 'HostConfig.NetworkMode') != 'host'
              and (not added or (name == 'proxy' and added == {'NET_BIND_SERVICE'}))
              and not any(m['Type'] == 'bind' and (m['RW'] or m['Destination'] not in
                  ['/etc/caddy/Caddyfile', '/docker-entrypoint-initdb.d/denoti.sql'])
                          for m in inspect(cid, 'Mounts')))
        status = Path('/proc', str(inspect(cid, 'State.Pid')), 'status').read_text()
        fields = dict(line.split(':', 1) for line in status.splitlines() if ':' in line)
        root = int(fields['Uid'].split()[1]) == 0
        report(key + '_USER', 'root' if root else 'nonroot')
        if name == 'api':
            check('API_PERMISSIONS', not root and fields['NoNewPrivs'].strip() == '1'
                  and int(fields['CapEff'], 16) == 0 and inspect(cid, 'HostConfig.ReadonlyRootfs'))
            check('API_NETWORK', inspect(cid, 'HostConfig.NetworkMode') == 'container:' + ids['proxy'])
        if name == 'db':
            nets = list(inspect(cid, 'NetworkSettings.Networks'))
            check('DB_NETWORK', not root and len(nets) == 1 and
                  run('docker', 'network', 'inspect', '--format', '{{.Internal}}', nets[0]) == 'true')
        if name == 'proxy':
            restricted = proxy_restricted(fields, added, capabilities(inspect(cid, 'HostConfig.CapDrop')),
                                          inspect(cid, 'HostConfig.ReadonlyRootfs'))
            report('PROXY_PERMISSIONS', 'restricted' if restricted else 'standard')
            ports = inspect(cid, 'NetworkSettings.Ports') or {}
            bindings = {(port, b['HostPort'], b['HostIp']) for port, values in ports.items() for b in values or []}
            check('PROXY_PORTS', bindings == {(port, port.split('/')[0], ip) for port in
                  ('80/tcp', '443/tcp', '443/udp') for ip in ('0.0.0.0', '::')})
        else:
            check(key + '_PRIVATE', not inspect(cid, 'HostConfig.PortBindings'))
        driver = inspect(cid, 'HostConfig.LogConfig.Type')
        bounded = logs_bounded(driver, inspect(cid, 'HostConfig.LogConfig.Config'))
        report(key + '_LOG_ROTATION', 'bounded' if bounded else 'verify')
        with sp.Popen(['docker', 'logs', '--since', '24h', '--tail', '10000', cid],
                      stdout=sp.PIPE, stderr=sp.STDOUT) as logs:
            summary = sp.run([sys.executable, '-I', '-B', HERE / 'check-logs.py'], stdin=logs.stdout,
                             stdout=sp.PIPE, stderr=sp.DEVNULL, check=True, timeout=30)
            if logs.wait(timeout=10) != 0:
                raise RuntimeError('logs unavailable')
            matches = int(summary.stdout)
        report(key + '_LOG_MARKERS', matches)
        check(key + '_LOG_REVIEW', matches == 0)


def database_checks():
    global section
    section = 'postgres'
    psql = [*COMPOSE, 'exec', '-T', '--user', 'postgres', 'db', 'psql', '-X', '-w',
            '-qAt', '-v', 'ON_ERROR_STOP=1', '-d', 'denoti', '-U']
    policy = run(*psql, 'postgres', data="""
        BEGIN READ ONLY;
        SELECT rolcanlogin AND NOT (rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)
          AND NOT EXISTS (SELECT 1 FROM pg_auth_members WHERE member = pg_roles.oid)
          FROM pg_roles WHERE rolname = 'denoti';
        SELECT NOT EXISTS (SELECT 1 FROM pg_hba_file_rules WHERE error IS NOT NULL
            OR (type LIKE 'host%' AND address NOT IN ('127.0.0.1','::1')
                AND auth_method NOT IN ('scram-sha-256','reject')))
          AND EXISTS (SELECT 1 FROM pg_hba_file_rules WHERE type='host' AND address='all'
              AND auth_method='scram-sha-256');
        COMMIT;
    """).splitlines()
    check('DB_ROLE', policy == ['t', 't'])
    checks = run(*psql, 'denoti', data="""
        BEGIN READ ONLY;
        SELECT current_setting('log_statement') = 'none'
           AND current_setting('log_parameter_max_length_on_error') = '0'
           AND current_setting('log_min_duration_statement') = '-1';
        SELECT current_setting('log_error_verbosity') = 'terse'
           AND current_setting('log_parameter_max_length') = '0'
           AND current_setting('log_min_error_statement') = 'panic';
        COMMIT;
    """).splitlines()
    check('DB_STATEMENT_LOGGING', checks[0] == 't')
    report('DB_ERROR_PRIVACY', 'restricted' if checks[1] == 't' else 'standard')


def tls_checks(host):
    global section
    section = 'tls'
    import socket
    import ssl
    for protocol in [ssl.TLSVersion.TLSv1_2, ssl.TLSVersion.TLSv1_3]:
        context = ssl.create_default_context()
        context.minimum_version = context.maximum_version = protocol
        with socket.create_connection(('127.0.0.1', 443), timeout=5) as sock:
            with context.wrap_socket(sock, server_hostname=host) as tls:
                expiry = ssl.cert_time_to_seconds(tls.getpeercert()['notAfter'])
                check(protocol.name.upper(), expiry > dt.datetime.now(dt.timezone.utc).timestamp() + 86400 * 7)
    report('CERT_EXPIRES', dt.datetime.fromtimestamp(expiry, dt.timezone.utc).strftime('%Y-%m-%d'))
    summary = run('bash', 'deploy/check-https.sh', host, '--loopback', timeout=70)
    check('HTTPS', {'HTTP_REDIRECT=308', 'TLS=verified', 'HEALTHZ=200', 'ME_ANON=401', 'WSS_ANON=401'}
          <= set(summary.splitlines()))


if __name__ == '__main__':
    try:
        host_checks(sys.argv[1])
        container_checks()
        database_checks()
        tls_checks(sys.argv[2])
        report('REVIEW_COUNT', len(issues))
        if issues:
            sys.exit(1)
    except Exception:
        report('INCOMPLETE', section)
        sys.exit(2)
