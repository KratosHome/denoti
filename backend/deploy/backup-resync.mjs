// Run via stdin from /app in the isolated restore drill. No production credentials.
import assert from 'node:assert/strict';
import { generateKeyPairSync, randomBytes, randomUUID } from 'node:crypto';
import { Pool } from 'pg';
import { PostgresStore } from './dist/src/store.js';

const profileId = '27d00700-bacc-4000-8000-000000000001';
const identity = { provider: 'google', issuer: 'https://restore.invalid', subject: 'denoti-drill' };
const phase = process.argv[2];
let step = 'isolation';

async function pair(store) {
  const enroll = async platform => {
    const grant = await store.signIn(identity, platform);
    assert.equal(grant.profileId, profileId);
    const auth = await store.authenticate(grant.token);
    assert.ok(auth);
    const key = generateKeyPairSync('x25519').publicKey.export({ format: 'jwk' }).x;
    assert.ok(await store.enroll(auth, key));
    return { auth, key };
  };
  const phone = await enroll('ios');
  const mac = await enroll('macos');
  assert.ok(await store.trusted(phone.auth));
  assert.equal(await store.trusted(mac.auth), false);
  assert.ok(await store.approve(phone.auth, mac.auth.deviceId, mac.key));
  assert.ok(await store.trusted(mac.auth));
  return [phone.auth, mac.auth];
}

async function exchange(store, from, to) {
  const operationId = randomUUID();
  const ciphertext = randomBytes(48);
  const receipt = randomBytes(28);
  const send = () => store.enqueue(from, to.deviceId, operationId, ciphertext);
  assert.equal((await send())?.type, 'queued');
  assert.deepEqual(await store.pendingSenders(to), [from.deviceId]);
  assert.deepEqual(await store.nextChange(to, from.deviceId), { operationId, ciphertext });
  assert.ok(await store.acknowledge(to, from.deviceId, operationId, receipt));
  // A reconnecting sender retries the original envelope to recover the ACK.
  assert.deepEqual(await send(), { type: 'ack', ciphertext: receipt });
  assert.ok(await store.settle(from, to.deviceId, operationId));
  assert.equal(await store.nextChange(to, from.deviceId), null);
}

async function drill(pool, database) {
  const { rows } = await pool.query(`
    SELECT current_user = 'denoti' AND current_database() = $1 AND inet_server_addr() IS NULL
      AND NOT EXISTS (SELECT FROM denoti.devices)
      AND NOT EXISTS (SELECT FROM denoti.sessions)
      AND NOT EXISTS (SELECT FROM denoti.sync_queue) AS isolated`, [database]);
  assert.ok(rows[0].isolated);

  if (phase === 'seed') {
    step = 'synthetic profile';
    // Never claim or modify a pre-existing identity, even in the disposable copy.
    await pool.query(`
      WITH created AS (INSERT INTO denoti.profiles (id) VALUES ($1) RETURNING id)
      INSERT INTO denoti.login_methods (profile_id, provider, issuer, subject)
      SELECT id, $2, $3, $4 FROM created`, [profileId, identity.provider, identity.issuer, identity.subject]);
  }

  step = 'profile and trust';
  const store = new PostgresStore(pool);
  const [phone, mac] = await pair(store);
  if (phase === 'seed') {
    step = 'pending delivery';
    const result = await store.enqueue(phone, mac.deviceId, randomUUID(), randomBytes(48));
    assert.equal(result?.type, 'queued');
    assert.deepEqual(await store.pendingSenders(mac), [phone.deviceId]);
    return;
  }

  step = 'iOS to macOS';
  await exchange(store, phone, mac);
  step = 'macOS to iOS';
  await exchange(store, mac, phone);
  step = 'queue cleanup';
  assert.equal((await pool.query('SELECT 1 FROM denoti.sync_queue LIMIT 1')).rowCount, 0);
}

try {
  assert.ok(!('DATABASE_URL' in process.env));
  assert.ok(process.argv.length === 3 && (phase === 'seed' || phase === 'verify'));
  const database = phase === 'seed' ? 'denoti_restore_test' : 'denoti_resync_test';
  const pool = new Pool({
    host: '/socket', port: 5432, user: 'denoti', database, max: 1,
    connectionTimeoutMillis: 5000, statement_timeout: 5000,
  });
  pool.on('error', () => { process.exitCode = 1; });
  try {
    await drill(pool, database);
  } finally {
    await pool.end();
  }
} catch {
  console.error('Resync drill failed at ' + step);
  process.exitCode = 1;
}
