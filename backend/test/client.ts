import { spawn } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { once } from 'node:events';
import { mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Pool } from 'pg';
import { buildApp } from '../src/app.js';
import type { LoginProvider } from '../src/oidc.js';
import { migrate, PostgresStore, provisionPair } from '../src/store.js';

// Flutter validates these URLs but only calls back to the local Fastify instance.
function testProvider(provider: 'apple' | 'google', issuer: string): LoginProvider {
  const endpoint = provider === 'apple'
    ? 'https://appleid.apple.com/auth/authorize'
    : 'https://accounts.google.com/o/oauth2/v2/auth';
  return {
    authorization: ({ state, nonce }) => endpoint + '?' + new URLSearchParams({ state, nonce }),
    async exchange({ code, nonce }) {
      if (code !== nonce) throw new Error('Unexpected test code');
      return { provider, issuer, subject: 'client-test' };
    },
  };
}

// Inspect delivery state and simulate expiry only for this test issuer.
// Never expose ciphertext, receipts or database credentials to Flutter.
async function queueServer(pool: Pool, issuer: string) {
  const server = await buildApp(new PostgresStore(pool), {
    google: testProvider('google', issuer),
  });
  server.route<{ Params: { profileId: string; deviceId?: string } }>({
    method: ['GET', 'POST'], url: '/test/queue/:profileId/:deviceId?',
    async handler(request) {
      const scope = `profile_id IN (
        SELECT profile_id FROM denoti.login_methods
         WHERE issuer = $1 AND subject = 'client-test' AND profile_id = $2
      )`;
      const ids = [issuer, request.params.profileId];
      if (request.method === 'POST') {
        if (request.params.deviceId) {
          const session = await pool.query(`
            UPDATE denoti.sessions
               SET created_at = created_at - interval '31 days',
                   expires_at = expires_at - interval '31 days',
                   refresh_expires_at = refresh_expires_at - interval '31 days'
             WHERE ${scope} AND device_id = $3 AND revoked_at IS NULL AND refresh_digest IS NOT NULL
          `, [...ids, request.params.deviceId]);
          if (session.rowCount !== 1) throw new Error('Missing trusted session');
        }
        const expired = await pool.query(`
          UPDATE denoti.sync_queue SET expires_at = statement_timestamp() - interval '1 second'
           WHERE position = (SELECT min(position) FROM denoti.sync_queue
                              WHERE ${scope} AND ciphertext IS NOT NULL)
        `, ids);
        if (expired.rowCount !== 1) throw new Error('Missing queued change');
        await pool.query(`
          DELETE FROM denoti.sync_queue WHERE ${scope} AND expires_at <= statement_timestamp()
        `, ids);
      }
      const { rows } = await pool.query<{ operation_id: string; acknowledged: boolean }>(`
        SELECT operation_id, receipt IS NOT NULL AS acknowledged
          FROM denoti.sync_queue WHERE ${scope} ORDER BY position
      `, ids);
      return rows;
    },
  });
  return server;
}

// Run the actual Dart client against a transient loopback server. Only the
// generated test credentials reach Flutter. The pair key never leaves Dart.
async function run() {
  const connectionString = process.env.DENOTI_TEST_DATABASE_URL;
  if (!connectionString) throw new Error('Missing test database');
  const dir = await mkdtemp(join(tmpdir(), 'denoti-relay-'));
  const file = join(dir, 'credentials.json');
  const pool = new Pool({ connectionString, max: 4, connectionTimeoutMillis: 5000 });
  const google = `https://google-${randomUUID()}.invalid`;
  const apple = `https://apple-${randomUUID()}.invalid`;
  const app = await buildApp(new PostgresStore(pool), {
    google: testProvider('google', google),
    apple: testProvider('apple', apple),
  });
  // Keep the journal scenarios separate from the many sign-in/trust checks.
  // Each loopback API enforces the same per-IP limits as production.
  const journalIssuer = `https://journal-${randomUUID()}.invalid`;
  const journals = await buildApp(new PostgresStore(pool), {
    google: testProvider('google', journalIssuer),
  });
  const expiryIssuer = `https://expiry-${randomUUID()}.invalid`;
  const replayIssuer = `https://replay-${randomUUID()}.invalid`;
  const expiry = await queueServer(pool, expiryIssuer);
  const replay = await queueServer(pool, replayIssuer);
  const servers = [app, journals, expiry, replay];
  let profileId: string | undefined;
  try {
    await migrate(pool);
    const pair = await provisionPair(pool);
    profileId = pair.profileId;
    const origin = await app.listen({ host: '127.0.0.1', port: 0 });
    const journalOrigin = await journals.listen({ host: '127.0.0.1', port: 0 });
    const expiryOrigin = await expiry.listen({ host: '127.0.0.1', port: 0 });
    const replayOrigin = await replay.listen({ host: '127.0.0.1', port: 0 });
    await writeFile(file, JSON.stringify({ origin, journalOrigin, expiryOrigin, replayOrigin, ...pair }), {
      mode: 0o600, flag: 'wx',
    });
    const env = Object.fromEntries(Object.entries(process.env).filter(([name]) =>
      !/^(DATABASE_URL$|DENOTI_|GOOGLE_|APPLE_|MICROSOFT_)/.test(name)));
    const child = spawn('flutter', ['test', '--no-pub', '--reporter', 'expanded',
      'test/sync_integration_test.dart'], {
      cwd: '../denoti', env: { ...env, DENOTI_TEST_PAIR: file }, stdio: 'inherit', timeout: 120_000,
    });
    const [code] = await once(child, 'close');
    if (code !== 0) {
      process.exitCode = 1;
      return;
    }
    // Only the simulated Mac opts in. Multiple deliveries in one session
    // produce a single sample. The opted-out phone must never be counted.
    const [sample, extra] = servers.flatMap(server => Object.entries(server.syncTotals()));
    if (extra || !sample || !sample[0].endsWith('/macos/success') || sample[1] !== 1) {
      console.error('Integration test failed. Expected a single opted-in sync result.');
      process.exitCode = 1;
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
    await Promise.all(servers.map(server => server.close()));
    try {
      if (profileId) await pool.query(`
        DELETE FROM denoti.profiles WHERE id = $1 OR id IN (
          SELECT profile_id FROM denoti.login_methods
           WHERE issuer IN ($2, $3, $4, $5, $6) AND subject = 'client-test'
        )
      `, [profileId, google, apple, journalIssuer, expiryIssuer, replayIssuer]);
    } finally {
      await pool.end();
    }
  }
}

run().catch(() => {
  console.error('Integration test failed. Check DENOTI_TEST_DATABASE_URL and Flutter.');
  process.exitCode = 1;
});
