import assert from 'node:assert/strict';
import { createHash, generateKeyPairSync, randomUUID } from 'node:crypto';
import { test } from 'node:test';
import { Pool } from 'pg';
import type { Identity } from '../src/oidc.js';
import { migrate, PostgresStore, type Platform } from '../src/store.js';

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;

test('verified identities and session grants', {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
  timeout: 30_000,
}, async t => {
  const pool = new Pool({ connectionString, max: 4, statement_timeout: 5000 });
  const store = new PostgresStore(pool);
  const profiles = new Set<string>();
  const signIn = async (identity: Identity, platform: Platform = 'ios') => {
    const grant = await store.signIn(identity, platform);
    profiles.add(grant.profileId);
    return grant;
  };
  t.after(async () => {
    try {
      await pool.query('DELETE FROM denoti.profiles WHERE id = ANY($1::uuid[])', [[...profiles]]);
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);

  function identity(provider: Identity['provider']): Identity {
    return { provider, issuer: 'https://' + provider + '.example', subject: randomUUID() };
  }

  await t.test('simultaneous first logins create one profile and independent one-hour grants', async () => {
    const proof = identity('apple');
    const sessions = await Promise.all([signIn(proof), signIn(proof, 'macos'), signIn(proof)]);
    assert.equal(new Set(sessions.map(s => s.profileId)).size, 1);
    assert.equal(new Set(sessions.map(s => s.deviceId)).size, 3);
    assert.equal(new Set(sessions.map(s => s.sessionId)).size, 3);
    assert.equal(new Set(sessions.map(s => s.token)).size, 3);
    for (const { token, expiresAt, ...principal } of sessions) {
      assert.ok(/^[a-zA-Z0-9_-]{43}$/.test(token));
      assert.deepEqual(await store.authenticate(token), principal);
      const { rows } = await pool.query(`
        SELECT token_digest, expires_at, expires_at - created_at = interval '1 hour' AS one_hour
        FROM denoti.sessions WHERE id = $1
      `, [principal.sessionId]);
      assert.equal(rows[0].one_hour, true);
      assert.equal(rows[0].expires_at.toISOString(), expiresAt);
      assert.deepEqual(rows[0].token_digest, createHash('sha256').update(token).digest());
      assert.deepEqual(await store.providers(principal.profileId), ['apple']);
    }
  });

  await t.test('issuer and subject identify the user regardless of a shared email', async () => {
    const first = { ...identity('microsoft'), email: 'same@example.invalid' };
    const owner = await signIn(first);
    const otherTenant = await signIn({ ...first, issuer: 'https://tenant.example' });
    const otherSubject = await signIn({ ...first, subject: randomUUID() });
    assert.notEqual(otherTenant.profileId, owner.profileId);
    assert.notEqual(otherSubject.profileId, owner.profileId);
    await assert.rejects(signIn({ ...first, provider: 'google' }));
    assert.deepEqual(await store.devices(owner.profileId), []);
    const publicKey = generateKeyPairSync('x25519').publicKey.export({ format: 'jwk' });
    assert.ok(await store.enroll(owner, publicKey.x!));
    assert.equal((await store.devices(owner.profileId)).length, 1);
  });

  await t.test('a failed device insert rolls back the new identity', async () => {
    const proof = identity('google');
    await assert.rejects(signIn(proof, 'invalid' as Platform), { code: '23514' });
    const result = await pool.query(
      'SELECT 1 FROM denoti.login_methods WHERE issuer = $1 AND subject = $2',
      [proof.issuer, proof.subject],
    );
    assert.equal(result.rowCount, 0);
  });

  await t.test('linking is idempotent and never transfers an identity or replaces a provider', async () => {
    const owner = await signIn(identity('apple'));
    const outsider = await signIn(identity('apple'));
    const proof = identity('google');
    const other = identity('google');
    assert.equal(await store.link(owner, proof), true);
    assert.equal(await store.link(owner, proof), true);
    assert.equal(await store.link(outsider, proof), false);
    assert.equal(await store.link(owner, other), false);
    assert.equal(await store.link(owner, { ...proof, provider: 'microsoft' }), false);
    assert.equal((await signIn(proof, 'android')).profileId, owner.profileId);
    assert.notEqual((await signIn(other)).profileId, owner.profileId);
    assert.deepEqual(await store.providers(owner.profileId), ['apple', 'google']);
    assert.deepEqual(await store.providers(outsider.profileId), ['apple']);
  });

  await t.test('only one of two profiles can claim a new identity', async () => {
    const owners = [await signIn(identity('google')), await signIn(identity('apple'))];
    const proof = identity('microsoft');
    const linked = await Promise.all(owners.map(owner => store.link(owner, proof)));
    assert.equal(linked.filter(Boolean).length, 1);
    assert.equal((await signIn(proof, 'windows')).profileId, owners[linked.indexOf(true)]!.profileId);
  });

  await t.test('a login racing a link never strands or transfers an identity', async () => {
    const owner = await signIn(identity('apple'));
    const proof = identity('microsoft');
    const [grant, linked] = await Promise.all([signIn(proof), store.link(owner, proof)]);
    assert.equal(grant.profileId === owner.profileId, linked);
    assert.equal((await signIn(proof)).profileId, grant.profileId);
  });

  await t.test('forged, signed-out, expired and revoked principals cannot link', async () => {
    const owner = await signIn(identity('google'));
    const proof = identity('apple');
    for (const key of ['sessionId', 'profileId', 'deviceId']) {
      assert.equal(await store.link({ ...owner, [key]: randomUUID() }, proof), false);
    }
    await store.revoke(owner);
    assert.equal(await store.link(owner, proof), false);
    const expired = await signIn(identity('google'));
    await pool.query(`
      UPDATE denoti.sessions SET created_at = now() - interval '2 hours',
        expires_at = now() - interval '1 hour' WHERE id = $1
    `, [expired.sessionId]);
    assert.equal(await store.link(expired, proof), false);
    const disabled = await signIn(identity('google'));
    await pool.query('UPDATE denoti.devices SET revoked_at = now() WHERE id = $1', [disabled.deviceId]);
    assert.equal(await store.link(disabled, proof), false);
  });
});
