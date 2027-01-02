"""Offline checks for host network policy, Docker privileges and log rotation."""

from contextlib import redirect_stdout
import io
from pathlib import Path
import runpy
import subprocess
import unittest
from unittest.mock import Mock, patch

audit = runpy.run_path(str(Path(__file__).resolve().parents[1] / 'deploy' / 'audit-server.py'))

UFW = """Status: active
Default: deny (incoming), allow (outgoing), deny (routed)
80/tcp              ALLOW IN    Anywhere
443/tcp             ALLOW IN    Anywhere
443/udp             ALLOW IN    Anywhere
10.173.66.1 22/tcp on wg-denoti  ALLOW IN   10.173.66.2   # Mac
10.173.66.1 22/tcp on wg-denoti  ALLOW IN   10.173.66.3
51820/udp           ALLOW IN    Anywhere
80/tcp (v6)         ALLOW IN    Anywhere (v6)
443/tcp (v6)        ALLOW IN    Anywhere (v6)
443/udp (v6)        ALLOW IN    Anywhere (v6)
51820/udp (v6)      ALLOW IN    Anywhere (v6)
"""
LISTENERS = """tcp LISTEN 0 128 0.0.0.0:22 0.0.0.0:*
tcp LISTEN 0 128 [::]:22 [::]:*
tcp LISTEN 0 128 127.0.0.1:8787 0.0.0.0:*
udp UNCONN 0 0 0.0.0.0:51820 0.0.0.0:*"""
PEERS = 'mac-peer\t10.173.66.2/32\nrecovery-peer\t10.173.66.3/32'
ADDRESS = '[{"flags":["UP","LOWER_UP"],"addr_info":[{"local":"10.173.66.1","prefixlen":32}]}]'


class NetworkPolicyTest(unittest.TestCase):
    def test_only_exact_private_ssh_rules(self):
        valid = audit['firewall_restricted']
        self.assertTrue(valid(UFW))
        for extra in ['22/tcp ALLOW IN Anywhere', '22/tcp (v6) ALLOW IN Anywhere (v6)',
                      '22/tcp LIMIT IN Anywhere', '5432/tcp ALLOW IN 10.173.66.2',
                      '80/tcp ALLOW IN Anywhere']:
            with self.subTest(extra=extra):
                self.assertFalse(valid(UFW + extra))
        for old, new in [('Status: active', 'Status: inactive'), ('deny (incoming)', 'allow (incoming)'),
                         ('10.173.66.3', '10.173.66.2'), ('10.173.66.2', '10.173.66.0/24'),
                         ('on wg-denoti', 'on eth0'), ('10.173.66.1 22/tcp', '22/tcp'),
                         ('51820/udp (v6)', '22/tcp (v6)'), ('Anywhere (v6)', 'Anywhere')]:
            with self.subTest(old=old, new=new):
                self.assertFalse(valid(UFW.replace(old, new, 1)))
        self.assertFalse(valid(UFW.rstrip().rsplit('\n', 1)[0]))

    def network_issues(self, *, listeners=LISTENERS, active='active', enabled='enabled',
                       port='51820', address=ADDRESS, peers=PEERS):
        responses = {
            'ufw status verbose': UFW,
            'ss -H -lntu': listeners,
            'systemctl is-active wg-quick@wg-denoti.service': active,
            'systemctl is-enabled wg-quick@wg-denoti.service': enabled,
            'wg show wg-denoti listen-port': port,
            'ip -j -4 address show dev wg-denoti': address,
            'wg show wg-denoti allowed-ips': peers,
        }
        issues = []
        checks = audit['network_checks']
        with patch.dict(checks.__globals__, issues=issues, run=lambda *args: responses[' '.join(args)]), \
                redirect_stdout(io.StringIO()) as output:
            checks()
        self.assertNotIn('peer', output.getvalue())
        return issues

    def test_live_wireguard_policy(self):
        self.assertEqual(self.network_issues(), [])
        self.assertEqual(self.network_issues(active='inactive'), ['WIREGUARD_SERVICE'])
        self.assertEqual(self.network_issues(enabled='disabled'), ['WIREGUARD_SERVICE'])
        self.assertEqual(self.network_issues(port='22'), ['WIREGUARD_PORT'])
        self.assertEqual(self.network_issues(address=ADDRESS.replace('32', '24')), ['WIREGUARD_ADDRESS'])
        for peers in [PEERS.splitlines()[0], PEERS + '\nextra-peer\t10.173.66.4/32',
                      PEERS.replace('recovery-peer', 'mac-peer'), PEERS.replace('/32', '/24'),
                      PEERS + ' 0.0.0.0/0']:
            self.assertEqual(self.network_issues(peers=peers), ['WIREGUARD_PEERS'])

    def test_missing_service_does_not_abort_the_rest_of_the_audit(self):
        checks = audit['network_checks']
        issues = []
        run = Mock(side_effect=[UFW, LISTENERS, subprocess.CalledProcessError(3, 'systemctl')])
        with patch.dict(checks.__globals__, issues=issues, run=run), redirect_stdout(io.StringIO()):
            checks()
        self.assertEqual(issues, ['WIREGUARD_SERVICE'])

    def test_external_listeners(self):
        self.assertEqual(self.network_issues(listeners=LISTENERS.replace('0.0.0.0:51820', '127.0.0.1:51820')),
                         ['WIREGUARD_PORT'])
        self.assertEqual(self.network_issues(listeners=LISTENERS + '\ntcp LISTEN 0 128 [::]:5432 [::]:*'),
                         ['HOST_PORTS'])


class AuditPolicyTest(unittest.TestCase):
    def test_proxy_permissions(self):
        fields = {'Uid': '10001 10001', 'Gid': '10001 10001', 'NoNewPrivs': '1',
                  'CapEff': '00000400', 'CapBnd': '00000400'}
        restricted = audit['proxy_restricted']
        caps = audit['capabilities']
        for added in [None, ['NET_BIND_SERVICE'], ['CAP_NET_BIND_SERVICE']]:
            self.assertTrue(restricted(fields, caps(added), caps(['ALL']), True))
        self.assertTrue(restricted(dict(fields, CapEff='0'), set(), {'ALL'}, True))
        self.assertFalse(restricted(fields, {'NET_BIND_SERVICE', 'SYS_ADMIN'}, {'ALL'}, True))
        self.assertFalse(restricted(fields, set(), set(), True))
        self.assertFalse(restricted(fields, set(), {'ALL'}, False))
        for key, value in [('Uid', '0 0'), ('Gid', '0 0'), ('NoNewPrivs', '0'),
                           ('CapEff', '401'), ('CapBnd', '401')]:
            self.assertFalse(restricted({**fields, key: value}, set(), {'ALL'}, True))

    def test_log_limits(self):
        bounded = audit['logs_bounded']
        self.assertTrue(bounded('local', None))
        self.assertFalse(bounded('journald', None))
        self.assertTrue(bounded('json-file', {'max-size': '10m', 'max-file': '3'}))
        self.assertTrue(bounded('json-file', {'max-size': '65536'}))
        for options in [None, {}, {'max-size': '0k'}, {'max-size': '-1'},
                        {'max-size': '10m', 'max-file': '0'}, {'max-size': 'invalid'}]:
            self.assertFalse(bounded('json-file', options))


if __name__ == '__main__':
    unittest.main()
