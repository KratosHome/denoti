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
  let profileId: string | undefined;
  try {
    await migrate(pool);
    const pair = await provisionPair(pool);
    profileId = pair.profileId;
    const origin = await app.listen({ host: '127.0.0.1', port: 0 });
    const journalOrigin = await journals.listen({ host: '127.0.0.1', port: 0 });
    await writeFile(file, JSON.stringify({ origin, journalOrigin, ...pair }), { mode: 0o600, flag: 'wx' });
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
    const [sample, extra] = [...Object.entries(app.syncTotals()), ...Object.entries(journals.syncTotals())];
    if (extra || !sample || !sample[0].endsWith('/macos/success') || sample[1] !== 1) {
      console.error('Integration test failed. Expected a single opted-in sync result.');
      process.exitCode = 1;
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
    await Promise.all([app.close(), journals.close()]);
    try {
      if (profileId) await pool.query(`
        DELETE FROM denoti.profiles WHERE id = $1 OR id IN (
          SELECT profile_id FROM denoti.login_methods
           WHERE issuer IN ($2, $3, $4) AND subject = 'client-test'
        )
      `, [profileId, google, apple, journalIssuer]);
    } finally {
      await pool.end();
    }
  }
}

run().catch(() => {
  console.error('Integration test failed. Check DENOTI_TEST_DATABASE_URL and Flutter.');
  process.exitCode = 1;
});
