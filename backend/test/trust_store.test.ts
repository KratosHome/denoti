import assert from 'node:assert/strict';
import { createHash, generateKeyPairSync, randomUUID } from 'node:crypto';
import { test } from 'node:test';
import { Pool } from 'pg';
import { buildApp } from '../src/app.js';
import type { Identity } from '../src/oidc.js';
import { migrate, PostgresStore, type Principal } from '../src/store.js';

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;
const key = () => generateKeyPairSync('x25519').publicKey.export({ format: 'jwk' }).x!;
const identity = (): Identity => ({
  provider: 'google', issuer: 'https://google.invalid', subject: randomUUID(),
});

test('device trust, session families and profile lifecycle', {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
  timeout: 30_000,
}, async t => {
  const pool = new Pool({ connectionString, max: 4, statement_timeout: 5000 });
  const store = new PostgresStore(pool);
  const profiles = new Set<string>();
  t.after(async () => {
    try {
      await pool.query('DELETE FROM denoti.profiles WHERE id = ANY($1::uuid[])', [[...profiles]]);
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);
  const login = async (proof = identity()) => {
    const grant = await store.signIn(proof, 'macos');
    profiles.add(grant.profileId);
    return grant;
  };
  const owner = async (proof = identity()) => {
    const grant = await login(proof);
    assert.ok(await store.enroll(grant, key()));
    assert.ok(await store.trusted(grant));
    return grant;
  };
  const expireAccess = async ({ sessionId }: Principal, full = false) => {
    await pool.query(`
      UPDATE denoti.sessions
         SET created_at = now() - interval '31 days', expires_at = now() - interval '30 days',
             refresh_expires_at = CASE WHEN $2 THEN now() - interval '1 hour' ELSE refresh_expires_at END
       WHERE id = $1
    `, [sessionId, full]);
  };

  await t.test('only one concurrent first enrollment can become trusted', async () => {
    const proof = identity();
    const a = await login(proof);
    const b = await login(proof);
    const keys = [key(), key()] as const;
    assert.ok(await store.active(a));
    assert.equal(await store.trusted(a), false);
    assert.deepEqual(await store.trustDevices(a), []);
    assert.equal(await store.enroll(a, ''), false);
    assert.equal(await store.enroll(a, 'A'.repeat(43)), false);
    assert.equal(await store.enroll(a, 'x'.repeat(43)), false);
    assert.equal(await store.enroll(a, Buffer.alloc(32, 255).toString('base64url')), false);
    assert.deepEqual(await Promise.all([store.enroll(a, keys[0]), store.enroll(b, keys[1])]), [true, true]);
    const devices = await store.trustDevices(a);
    assert.equal(devices.length, 2);
    assert.equal(devices.filter(d => d.trusted).length, 1);
    assert.equal((await store.devices(a.profileId)).length, 1);
    for (const [i, actor] of [a, b].entries()) {
      const device = devices.find(d => d.id === actor.deviceId);
      assert.equal(device?.publicKey, keys[i]);
      assert.equal(device?.trusted, await store.trusted(actor));
      assert.ok(await store.enroll(actor, keys[i]!));
      assert.equal(await store.enroll(actor, key()), false);
    }
    const extra = await login(proof);
    assert.equal(await store.enroll(extra, keys[0]), false);
    assert.deepEqual(await store.trustDevices(extra), devices);
  });

  await t.test('the roster updates only the current device capability and reflects it immediately', async () => {
    const proof = identity();
    const a = await owner(proof);
    const b = await login(proof);
    assert.ok(await store.enroll(b, key()));
    const support = async (p: Principal, advertise: boolean) =>
      (await store.trustDevices(p, advertise)).filter(d => d.appRules).map(d => d.id).sort();
    assert.deepEqual(await support(a, true), [a.deviceId]);
    assert.deepEqual(await support(b, true), [a.deviceId, b.deviceId].sort());
    assert.deepEqual(await support({ ...a, sessionId: b.sessionId }, false), []);
    assert.deepEqual(await support(b, false), [a.deviceId]);
    const changed = async (value: boolean) =>
      (await store.trustDevices(a, value)).find(d => d.id === a.deviceId)?.appRulesChanged;
    assert.equal(await changed(true), false);
    assert.equal(await changed(false), true);
    assert.equal(await changed(false), false);
    assert.deepEqual(await support(a, false), []);
  });

  await t.test('account clients enroll concurrently without approving unrelated or legacy devices', async () => {
    const proof = identity();
    const phone = await store.signIn(proof, 'ios');
    profiles.add(phone.profileId);
    const mac = await login(proof);
    const other = await login();
    const first = key(), second = key();
    assert.equal(phone.profileId, mac.profileId);
    assert.notEqual(phone.deviceId, mac.deviceId);
    assert.deepEqual(await Promise.all([
      store.enroll(phone, first, 'account'), store.enroll(mac, second, 'account'),
    ]), [true, true]);
    const legacy = await login(proof);
    assert.ok(await store.enroll(legacy, key()));
    const roster = await store.trustDevices(phone);
    assert.equal(roster.length, 3);
    assert.deepEqual(roster.filter(d => d.trusted).map(d => d.id).sort(), [phone.deviceId, mac.deviceId].sort());
    assert.deepEqual(await store.trustDevices(other), []);
    assert.ok(await store.renew(phone));
    const refresh = await store.renew(mac);
    assert.ok(refresh);
    const rotated = await store.rotate(refresh);
    assert.ok(rotated);
    assert.ok(await store.enroll(rotated, second, 'account'));
    assert.equal(await store.enroll(mac, second, 'account'), false);
    assert.equal(await store.enroll({ ...legacy, sessionId: other.sessionId }, key(), 'account'), false);
    assert.equal(await store.enroll({ ...other, profileId: phone.profileId }, key(), 'account'), false);
    assert.equal(await store.enroll(rotated, key(), 'account'), false);
    assert.equal(await store.enroll(await login(proof), second, 'account'), false);
    assert.equal(await store.trusted(legacy), false);
    assert.ok(await store.revokeDevice(phone, mac.deviceId));
    assert.equal(await store.enroll(rotated, second, 'account'), false);
    assert.equal(await store.trusted(rotated), false);
    assert.equal((await store.trustDevices(phone)).some(d => d.id === mac.deviceId), false);
  });

  await t.test('existing clients can upgrade their own unchanged key with a valid session only', async () => {
    const proof = identity();
    const first = await login(proof), pending = await login(proof), expired = await login(proof);
    const a = key(), b = key(), c = key();
    assert.ok(await store.enroll(first, a));
    assert.ok(await store.enroll(pending, b));
    assert.ok(await store.enroll(expired, c));
    await expireAccess(expired);
    assert.equal(await store.enroll(expired, c, 'account'), false);
    assert.ok(await store.enroll(first, a, 'account'));
    assert.equal(await store.trusted(pending), false);
    await pool.query('UPDATE denoti.devices SET pending_until = now() - interval \'1 minute\' WHERE id = $1',
      [pending.deviceId]);
    assert.equal(await store.enroll(pending, key(), 'account'), false);
    assert.ok(await store.enroll(pending, b, 'account'));
    assert.ok(await store.enroll(pending, b, 'account'));
    assert.ok(await store.trusted(pending));
    assert.equal((await store.trustDevices(first)).find(d => d.id === pending.deviceId)?.publicKey, b);
  });

  await t.test('same-account clients discover one another after an API restart and respect revocation', async t => {
    const proof = identity();
    const phone = await store.signIn(proof, 'ios');
    profiles.add(phone.profileId);
    const mac = await login(proof);
    const other = await login();
    const headers = (token: string) => ({ authorization: 'Bearer ' + token, 'x-denoti-account-sync': 'v1' });
    let app = await buildApp(store);
    t.after(() => app.close());
    const compatible = async (token: string) => {
      const response = await app.inject({ url: '/v1/trust', headers: headers(token) });
      assert.equal(response.statusCode, 200);
      return response.json().devices.filter((d: { accountSync: boolean }) => d.accountSync)
        .map((d: { id: string }) => d.id).sort();
    };
    for (const { token } of [phone, mac, other]) {
      const response = await app.inject({
        method: 'POST', url: '/v1/trust/account', headers: headers(token), payload: { publicKey: key() },
      });
      assert.equal(response.statusCode, 204);
    }
    const pair = [phone.deviceId, mac.deviceId].sort();
    assert.deepEqual(await compatible(phone.token), pair);
    assert.deepEqual(await compatible(mac.token), pair);
    assert.deepEqual(await compatible(other.token), [other.deviceId]);
    await app.close();
    app = await buildApp(store);
    assert.deepEqual(await compatible(phone.token), [phone.deviceId]);
    assert.deepEqual(await compatible(mac.token), pair);
    assert.deepEqual(await compatible(phone.token), pair);
    const revoked = await app.inject({
      method: 'DELETE', url: '/v1/trust/' + mac.deviceId, headers: headers(phone.token),
    });
    assert.equal(revoked.statusCode, 204);
    assert.deepEqual(await compatible(phone.token), [phone.deviceId]);
    const retry = await app.inject({
      method: 'POST', url: '/v1/trust/account', headers: headers(mac.token), payload: { publicKey: key() },
    });
    assert.equal(retry.statusCode, 401);
  });

  await t.test('approval is bound to live principals, exact keys and one profile', async () => {
    const proof = identity();
    const current = await owner(proof);
    const pending = await login(proof);
    const other = await owner();
    const foreignKey = key();
    const target = key();
    const apple: Identity = { provider: 'apple', issuer: 'https://apple.invalid', subject: randomUUID() };
    assert.ok(await store.enroll(pending, target));
    assert.equal(await store.renew(pending), null);
    assert.equal(await store.link(pending, apple), false);
    assert.equal(await store.deleteProfile(pending), false);
    assert.equal(await store.revokeDevice(pending, current.deviceId), false);
    assert.equal(await store.approve(pending, pending.deviceId, target), false);
    assert.equal(await store.approve(other, pending.deviceId, target), false);
    assert.equal(await store.approve(current, pending.deviceId, foreignKey), false);
    assert.equal(await store.revokeDevice(current, other.deviceId), false);
    for (const field of ['deviceId', 'profileId', 'sessionId']) {
      const forged = { ...current, [field]: randomUUID() };
      assert.deepEqual(await store.trustDevices(forged), []);
      assert.equal(await store.approve(forged, pending.deviceId, target), false);
      assert.equal(await store.enroll(forged, key()), false);
      assert.equal(await store.trusted(forged), false);
      assert.equal(await store.renew(forged), null);
      assert.equal(await store.revokeDevice(forged, pending.deviceId), false);
      assert.equal(await store.deleteProfile(forged), false);
    }
    assert.equal(await store.trusted(pending), false);
    assert.ok(await store.approve(current, pending.deviceId, target));
    assert.ok(await store.approve(current, pending.deviceId, target));
    assert.equal(await store.approve(current, pending.deviceId, foreignKey), false);
    assert.ok(await store.trusted(pending));
    assert.equal((await store.devices(pending.profileId)).length, 2);
    assert.ok(await store.link(pending, apple));
    assert.equal((await store.trustDevices(other)).length, 1);
  });

  await t.test('pending keys expire, cannot silently extend while live and can be resubmitted', async () => {
    const proof = identity();
    const current = await owner(proof);
    const pending = await login(proof);
    const target = key();
    assert.ok(await store.enroll(pending, target));
    const limit = async () => (await pool.query(`
      SELECT pending_until FROM denoti.devices WHERE id = $1
    `, [pending.deviceId])).rows[0].pending_until;
    const original = await limit();
    assert.ok(await store.enroll(pending, target));
    assert.deepEqual(await limit(), original);
    await pool.query(`
      UPDATE denoti.devices SET pending_until = now() - interval '1 second' WHERE id = $1
    `, [pending.deviceId]);
    assert.equal((await store.trustDevices(current)).length, 1);
    assert.equal(await store.approve(current, pending.deviceId, target), false);
    assert.ok(await store.enroll(pending, target));
    assert.equal((await store.trustDevices(current)).length, 2);
    await expireAccess(pending);
    assert.equal(await store.approve(current, pending.deviceId, target), false);
    assert.equal((await store.trustDevices(current)).length, 1);
    assert.equal(await store.enroll(pending, target), false);
  });

  await t.test('single issuance, digest-only storage and retained replay detection across rotations', async () => {
    const proof = identity();
    const current = await owner(proof);
    const results = await Promise.all([store.renew(current), store.renew(current)]);
    assert.equal(results.filter(Boolean).length, 1);
    const first = results.find(Boolean)!;
    const row = (await pool.query(`
      SELECT refresh_digest, refresh_expires_at > now() + interval '29 days' AS lifetime
        FROM denoti.sessions WHERE id = $1
    `, [current.sessionId])).rows[0];
    assert.deepEqual(row.refresh_digest, createHash('sha256').update(first).digest());
    assert.ok(row.lifetime);
    assert.equal(await store.rotate(current.token), null);
    assert.equal(await store.authenticate(first), null);
    await expireAccess(current);
    assert.equal(await store.trusted(current), false);
    const pending = await login(proof);
    const target = key();
    assert.ok(await store.enroll(pending, target));
    assert.equal(await store.trusted(pending), false);
    const next = await store.rotate(first);
    assert.ok(next);
    assert.notEqual(next.refreshToken, first);
    assert.notEqual(next.token, current.token);
    assert.equal(next.deviceId, current.deviceId);
    assert.notEqual(next.sessionId, current.sessionId);
    assert.equal(next.profileId, current.profileId);
    assert.ok(await store.trusted(next));
    assert.equal(await store.renew(next), null);
    assert.ok(await store.approve(next, pending.deviceId, target));
    const latest = await store.rotate(next.refreshToken);
    assert.ok(latest);
    assert.equal(await store.authenticate(next.token), null);
    assert.ok(await store.trusted(latest));
    assert.equal(await store.rotate(first), null);
    assert.equal(await store.trusted(latest), false);
    assert.equal(await store.authenticate(latest.token), null);
    assert.equal(await store.rotate(latest.refreshToken), null);
    assert.equal(await store.renew(latest), null);
    assert.ok(await store.trusted(pending));
  });

  await t.test('concurrent use of one refresh token revokes the winning grant too', async () => {
    const current = await owner();
    const first = (await store.renew(current))!;
    const results = await Promise.all([store.rotate(first), store.rotate(first)]);
    assert.equal(results.filter(Boolean).length, 1);
    const issued = results.find(Boolean)!;
    assert.equal(await store.authenticate(issued.token), null);
    assert.equal(await store.rotate(issued.refreshToken), null);
  });

  await t.test('idle expiry cannot revive a prior device or block a fresh enrollment', async () => {
    const proof = identity();
    const retired = await owner(proof);
    const refresh = (await store.renew(retired))!;
    await expireAccess(retired, true);
    assert.equal(await store.rotate(refresh), null);
    const fresh = await owner(proof);
    assert.equal((await store.trustDevices(fresh)).length, 1);
    assert.equal(await store.renew(retired), null);
    assert.equal(await store.rotate(refresh), null);
  });

  await t.test('logout still wins if rotation completed after authenticating the request', async () => {
    const current = await owner();
    const next = await store.rotate((await store.renew(current))!);
    assert.ok(next);
    await store.revoke(current);
    assert.equal(await store.trusted(next), false);
    assert.equal(await store.rotate(next.refreshToken), null);
  });

  await t.test('remote revocation and logout terminate the whole device, preserving the profile', async () => {
    const proof = identity();
    const current = await owner(proof);
    const peer = await login(proof);
    const target = key();
    assert.ok(await store.enroll(peer, target));
    assert.ok(await store.approve(current, peer.deviceId, target));
    const refresh = (await store.renew(peer))!;
    const [revoked, rotated] = await Promise.all([
      store.revokeDevice(current, peer.deviceId), store.rotate(refresh),
    ]);
    assert.ok(revoked);
    if (rotated) assert.equal(await store.trusted(rotated), false);
    assert.equal(await store.trusted(peer), false);
    assert.equal(await store.authenticate(peer.token), null);
    assert.equal(await store.rotate(refresh), null);
    assert.equal(await store.approve(current, peer.deviceId, target), false);
    assert.equal((await store.trustDevices(current)).length, 1);
    const ownRefresh = (await store.renew(current))!;
    await store.revoke(current);
    assert.equal(await store.rotate(ownRefresh), null);
    const fresh = await owner(proof);
    assert.equal(fresh.profileId, current.profileId);
    assert.equal((await store.trustDevices(fresh)).length, 1);
  });

  await t.test('deleting a profile cascades to each login method, device and session', async () => {
    const proof = identity();
    const current = await owner(proof);
    const extra = await login(proof);
    const token = (await store.renew(current))!;
    assert.ok(await store.deleteProfile(current));
    assert.equal(await store.deleteProfile(current), false);
    assert.equal(await store.rotate(token), null);
    assert.equal(await store.authenticate(extra.token), null);
    for (const table of ['login_methods', 'devices', 'sessions']) {
      assert.equal((await pool.query('SELECT 1 FROM denoti.' + table + ' WHERE profile_id = $1',
        [current.profileId])).rowCount, 0);
    }
    assert.notEqual((await owner(proof)).profileId, current.profileId);
  });
});
