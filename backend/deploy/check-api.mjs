// Run via stdin inside the API container. Never log connection details or response bodies.
import { readFile } from 'node:fs/promises';
import { randomBytes } from 'node:crypto';
import { Client } from 'pg';

let step = 'runtime';
function check(condition) {
  if (!condition) throw new Error();
}

async function request(path, status, headers) {
  step = path;
  const response = await fetch('http://127.0.0.1:8787' + path, {
    headers, redirect: 'error', signal: AbortSignal.timeout(5000),
  });
  check(response.status === status && response.headers.get('cache-control') === 'no-store');
  return response.json();
}

try {
  const runtime = await readFile('/proc/self/status', 'utf8');
  check(process.getuid() !== 0 && process.env.NODE_ENV === 'production');
  check(/^NoNewPrivs:\s+1$/m.test(runtime) && /^CapEff:\s+0+$/m.test(runtime));

  step = 'database';
  const db = new Client({
    connectionString: process.env.DATABASE_URL, connectionTimeoutMillis: 5000, statement_timeout: 5000,
  });
  try {
    await db.connect();
    const { rows } = await db.query(`
      SELECT current_user = 'denoti' AND current_database() = 'denoti'
        AND count(*) = 5 AND bool_and(tableowner = current_user) AS valid
      FROM pg_tables WHERE schemaname = 'denoti'
        AND tablename IN ('profiles','login_methods','devices','sessions','sync_queue')`);
    check(rows[0].valid);
    step = 'schema';
    await db.query(`
      SELECT d.trusted_at, d.pending_until, d.public_key, d.app_rules,
             s.refresh_digest, s.refresh_expires_at, q.ciphertext, q.receipt, q.expires_at
      FROM denoti.devices d, denoti.sessions s, denoti.sync_queue q LIMIT 0`);
    const indexes = await db.query(`
      SELECT to_regclass('denoti.devices_profile_key') IS NOT NULL
        AND to_regclass('denoti.sessions_refresh') IS NOT NULL
        AND to_regclass('denoti.sync_inbox') IS NOT NULL
        AND to_regclass('denoti.sync_expiry') IS NOT NULL AS valid`);
    check(indexes.rows[0].valid);
  } finally {
    await db.end();
  }

  check((await request('/healthz', 200)).status === 'ok');
  const { providers } = await request('/v1/auth/providers', 200);
  check(Array.isArray(providers));
  // A correctly formatted, unknown token exercises the real session lookup.
  const authorization = 'Bearer ' + randomBytes(32).toString('base64url');
  check((await request('/v1/me', 401, { authorization })).error === 'unauthorized');
  for (const path of ['/v1/sync', '/v2/sync']) {
    check((await request(path, 401)).error === 'unauthorized');
  }
  console.log('NODE=' + process.version);
  console.log('API_RUNTIME=nonroot-restricted');
  console.log('DB_ROLE=denoti');
  console.log('DB_SCHEMA=001-004');
  console.log('DB_TABLES=5');
  console.log('HEALTHZ=200');
  console.log('AUTH_PROVIDERS=' + providers.length);
  console.log('UNKNOWN_SESSION=401');
  console.log('SYNC_UNAUTHENTICATED=401');
} catch {
  console.error('API check failed at ' + step);
  process.exitCode = 1;
}
