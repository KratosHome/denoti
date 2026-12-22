"""Offline regression checks for the aggregate log audit."""

from pathlib import Path
import subprocess
import sys
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'deploy' / 'check-logs.py'


class LogAuditTest(unittest.TestCase):
    def check(self, lines, expected):
        result = subprocess.run([sys.executable, str(SCRIPT)], input=b'\n'.join(lines),
                                capture_output=True, check=True)
        self.assertEqual(result.stdout, f'{expected}\n'.encode())
        self.assertEqual(result.stderr, b'')

    def test_empty_and_routine_logs(self):
        self.check([], 0)
        self.check([
            b'FATAL: password authentication failed for user "postgres"',
            b'LOG: database system is ready to accept connections',
            b'{"logger":"tls","msg":"finished cleaning storage units"}',
            b'{"msg":"serving initial configuration","code":200}',
            b'GET /v1/auth/providers 200',
            b'{"token":null,"password":"***","authorization":"[REDACTED]"}',
            b'{"Authorization":["REDACTED"],"Cookie":["REDACTED"]}',
            b'Authorization: Bearer ***',
            b'UPDATE denoti.sync_queue SET receipt = $1 WHERE position = $2',
        ], 0)

    def test_each_line_counted_only_once(self):
        markers = [
            b'Authorization: Bearer synthetic',
            b'GET /v1/auth/callback/google?code=synthetic&state=test',
            b'POST state=test',
            b'{"idToken":"test","refreshToken":"synthetic"}',
            rb'{\"access_token\":\"test\"}',
            b'GOOGLE_CLIENT_SECRET=synthetic',
            b'{"clientSecret":"synthetic"}',
            b'POSTGRES_PASSWORD=test',
            b'postgresql://user:synthetic@db/example',
            b'-----BEGIN PRIVATE KEY-----',
            b'{"body":{"example":"synthetic"}}',
            b'{"journal":"synthetic"}',
            b'{"journalEntry":"synthetic"}',
            b'\xff{"ciphertext":"synthetic"}',
            b"DETAIL: parameters: $1 = 'synthetic', $2 = 'test'",
            b'DETAIL: Failing row contains (synthetic).',
            b'DETAIL: Key (id)=(synthetic) already exists.',
        ]
        self.check(markers + [b'OK'], len(markers))


if __name__ == '__main__':
    unittest.main()
