import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Pool } from 'pg';
import { buildApp } from '../src/app.js';
import { migrate, PostgresStore, provisionPair } from '../src/store.js';

// Run the actual Dart client against a transient loopback server. Only the
// generated test credentials reach Flutter. The pair key never leaves Dart.
async function run() {
  const connectionString = process.env.DENOTI_TEST_DATABASE_URL;
  if (!connectionString) throw new Error('Missing test database');
  const dir = await mkdtemp(join(tmpdir(), 'denoti-relay-'));
  const file = join(dir, 'credentials.json');
  const pool = new Pool({ connectionString, max: 4, connectionTimeoutMillis: 5000 });
  const app = await buildApp(new PostgresStore(pool));
  let profileId: string | undefined;
  try {
    await migrate(pool);
    const pair = await provisionPair(pool);
    profileId = pair.profileId;
    const origin = await app.listen({ host: '127.0.0.1', port: 0 });
    await writeFile(file, JSON.stringify({ origin, ...pair }), { mode: 0o600, flag: 'wx' });
    const { DATABASE_URL, DENOTI_TEST_DATABASE_URL, ...env } = process.env;
    const child = spawn('flutter', ['test', '--no-pub', '--reporter', 'expanded',
      'test/sync_integration_test.dart'], {
      cwd: '../denoti', env: { ...env, DENOTI_TEST_PAIR: file }, stdio: 'inherit', timeout: 120_000,
    });
    const [code] = await once(child, 'close');
    if (code !== 0) process.exitCode = 1;
  } finally {
    await rm(dir, { recursive: true, force: true });
    await app.close();
    try {
      if (profileId) await pool.query('DELETE FROM denoti.profiles WHERE id = $1', [profileId]);
    } finally {
      await pool.end();
    }
  }
}

run().catch(() => {
  console.error('Integration test failed. Check DENOTI_TEST_DATABASE_URL and Flutter.');
  process.exitCode = 1;
});
