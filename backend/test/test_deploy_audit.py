"""Offline checks for Docker privilege and log rotation policy."""

from pathlib import Path
import runpy
import unittest

audit = runpy.run_path(str(Path(__file__).resolve().parents[1] / 'deploy' / 'audit-server.py'))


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
