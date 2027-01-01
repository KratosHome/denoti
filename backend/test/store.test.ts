import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash, randomUUID } from 'node:crypto';
import { mkdtemp, readFile, rm, stat } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { Pool } from 'pg';
import { migrate, PostgresStore, provisionPair } from '../src/store.js';

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;

function provision(file: string, databaseUrl: string, nodeEnv: string) {
  return spawnSync(process.execPath, ['dist/src/cli.js', 'provision', file], {
    env: { ...process.env, NODE_ENV: nodeEnv, DATABASE_URL: databaseUrl },
    encoding: 'utf8',
    timeout: 10_000,
  });
}

test('credential provisioning is development-only and disallows remote hosts and host overrides', async () => {
  const directory = await mkdtemp(join(tmpdir(), 'denoti-cli-'));
  const file = join(directory, 'pair.json');
  try {
    for (const [databaseUrl, nodeEnv] of [
      ['postgresql://127.0.0.1/test', 'production'],
      ['postgresql://invalid.example/test', 'development'],
      ['postgresql://127.0.0.1/test?host=invalid.example', 'development'],
    ] as const) {
      const result = provision(file, databaseUrl, nodeEnv);
      assert.equal(result.status, 1);
      assert.match(result.stderr, /NODE_ENV=development/);
      await assert.rejects(stat(file), { code: 'ENOENT' });
    }
  } finally {
    await rm(directory, { recursive: true });
  }
});

test('PostgreSQL stores account metadata and enforces device ownership', {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
}, async (t) => {
  const pool = new Pool({ connectionString, max: 2 });
  const profiles: string[] = [];
  t.after(async () => {
    try {
      if (profiles.length) {
        await pool.query('DELETE FROM denoti.profiles WHERE id = ANY($1::uuid[])', [profiles]);
      }
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);
  await migrate(pool);

  const store = new PostgresStore(pool);
  const owner = await provisionPair(pool);
  profiles.push(owner.profileId);
  const other = await provisionPair(pool);
  profiles.push(other.profileId);
  const [phone, desktop] = owner.devices;
  const current = await store.authenticate(phone.token);
  assert.ok(current);
  assert.equal(current.deviceId, phone.deviceId);
  assert.equal(current.profileId, owner.profileId);
  assert.ok(await store.active(current));

  const url = connectionString && new URL(connectionString);
  if (url && ['127.0.0.1', '[::1]'].includes(url.hostname) && !url.search && !url.hash) {
    await t.test('the CLI writes a private file once without logging tokens', async () => {
      const directory = await mkdtemp(join(tmpdir(), 'denoti-pair-'));
      const file = join(directory, 'pair.json');
      try {
        const result = provision(file, url.href, 'development');
        assert.equal(result.status, 0);
        if (process.platform !== 'win32') assert.equal((await stat(file)).mode & 0o777, 0o600);
        const output = await readFile(file, 'utf8');
        const pair = JSON.parse(output) as Awaited<ReturnType<typeof provisionPair>>;
        profiles.push(pair.profileId);
        assert.equal(pair.devices.length, 2);
        for (const { token, deviceId } of pair.devices) {
          assert.equal((await store.authenticate(token))?.deviceId, deviceId);
          assert.ok(!(result.stdout + result.stderr).includes(token));
        }
        assert.equal(provision(file, url.href, 'development').status, 1);
        assert.ok((await readFile(file, 'utf8')) === output);
      } finally {
        await rm(directory, { recursive: true });
      }
    });
  }

  await t.test('credentials are opaque, random, and only their digests are stored', async () => {
    assert.ok(/^[A-Za-z0-9_-]{43}$/.test(phone.token));
    assert.ok(phone.token !== desktop.token);
    assert.equal(await store.authenticate('malformed'), null);
    assert.equal(await store.authenticate('a'.repeat(43)), null);
    const result = await pool.query('SELECT token_digest FROM denoti.sessions WHERE id = $1',
      [current.sessionId]);
    assert.deepEqual(result.rows[0].token_digest, createHash('sha256').update(phone.token).digest());
    // The support receipt table is installed separately and tested in support.test.ts.
    const tables = await pool.query(`
      SELECT table_name FROM information_schema.tables
      WHERE table_schema = 'denoti' AND table_name <> 'support_receipts' ORDER BY table_name
    `);
    assert.deepEqual(tables.rows.map(row => row.table_name),
      ['devices', 'login_methods', 'profiles', 'sessions', 'sync_queue']);
  });

  await t.test('device listing and revocation are profile-scoped', async () => {
    const devices = await store.devices(owner.profileId);
    assert.equal(devices.length, 2);
    for (const { deviceId, platform } of owner.devices) {
      assert.ok(devices.some(device => device.id === deviceId && device.platform === platform));
    }
    const forged = { ...current, profileId: other.profileId };
    assert.equal(await store.active(forged), false);
    await store.revoke(forged);
    assert.ok(await store.active(current));
    await assert.rejects(pool.query(
      'UPDATE denoti.sessions SET profile_id = $1 WHERE id = $2',
      [other.profileId, current.sessionId],
    ), { code: '23503' });
  });

  await t.test('one external identity cannot belong to two profiles', async () => {
    const subject = randomUUID();
    const link = (profileId: string) => pool.query(`
      INSERT INTO denoti.login_methods (profile_id, provider, issuer, subject)
      VALUES ($1, 'google', 'https://accounts.google.com', $2)
    `, [profileId, subject]);
    assert.deepEqual(await store.providers(owner.profileId), []);
    await link(owner.profileId);
    await assert.rejects(link(other.profileId), { code: '23505' });
    assert.deepEqual(await store.providers(owner.profileId), ['google']);
    assert.deepEqual(await store.providers(other.profileId), []);
  });

  await t.test('failed credential delivery rolls back the entire pair', async () => {
    let pending: string | undefined;
    await assert.rejects(provisionPair(pool, async (pair) => {
      pending = pair.profileId;
      throw new Error('test write failure');
    }), /test write failure/);
    assert.ok(pending);
    const result = await pool.query('SELECT id FROM denoti.profiles WHERE id = $1', [pending]);
    assert.equal(result.rowCount, 0);
  });

  await t.test('expiry, session logout and device revocation invalidate active connections', async () => {
    const mac = await store.authenticate(desktop.token);
    assert.ok(mac);
    await pool.query(`
      UPDATE denoti.sessions SET created_at = now() - interval '2 hours',
        expires_at = now() - interval '1 hour' WHERE id = $1
    `, [mac.sessionId]);
    assert.equal(await store.authenticate(desktop.token), null);
    assert.equal(await store.active(mac), false);

    await store.revoke(current);
    await store.revoke(current);
    assert.equal(await store.authenticate(phone.token), null);
    assert.equal(await store.active(current), false);

    const standalone = await store.authenticate(other.devices[0].token);
    assert.ok(standalone);
    await pool.query('UPDATE denoti.devices SET revoked_at = now() WHERE id = $1',
      [standalone.deviceId]);
    assert.equal(await store.active(standalone), false);
    assert.equal(await store.authenticate(other.devices[0].token), null);
    assert.equal((await store.devices(other.profileId)).length, 1);
  });
});
