import assert from 'node:assert/strict';
import { generateKeyPairSync, randomBytes, randomUUID } from 'node:crypto';
import { test } from 'node:test';
import { Pool } from 'pg';
import { buildApp } from '../src/app.js';
import { migrate, PostgresStore, provisionPair, type Principal } from '../src/store.js';

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;

test('PostgreSQL deferred delivery', {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
  timeout: 30_000,
}, async t => {
  const pool = new Pool({ connectionString, max: 4, statement_timeout: 5000 });
  const store = new PostgresStore(pool);
  const profiles: string[] = [];
  t.after(async () => {
    try {
      await pool.query('DELETE FROM denoti.profiles WHERE id = ANY($1::uuid[])', [profiles]);
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);
  const pair = async () => {
    const { profileId, devices } = await provisionPair(pool);
    profiles.push(profileId);
    const phone = await store.authenticate(devices[0].token);
    const mac = await store.authenticate(devices[1].token);
    assert.ok(phone && mac);
    return { phone, mac, profileId, devices };
  };
  const count = async (profileId: string) => (await pool.query(
    'SELECT 1 FROM denoti.sync_queue WHERE profile_id = $1', [profileId],
  )).rowCount;
  const enrollThird = async (owner: Principal) => {
    const identity = { provider: 'google', issuer: 'https://google.invalid', subject: randomUUID() } as const;
    assert.ok(await store.link(owner, identity));
    const third = await store.signIn(identity, 'linux');
    const key = generateKeyPairSync('x25519').publicKey.export({ format: 'jwk' }).x!;
    assert.ok(await store.enroll(third, key));
    return { third, key };
  };
  const expireGrants = async (device: Principal) => {
    await pool.query(`
      UPDATE denoti.sessions SET created_at = now() - interval '31 days', expires_at = now() - interval '30 days',
             refresh_expires_at = now() - interval '1 hour'
       WHERE id = $1
    `, [device.sessionId]);
    assert.equal(await store.active(device), false);
  };

  await t.test('concurrent retries preserve one deadline and only the original bytes recover the receipt', async () => {
    const { phone, mac, profileId } = await pair();
    const id = randomUUID(), change = randomBytes(65564), receipt = randomBytes(28);
    const enqueue = () => store.enqueue(phone, mac.deviceId, id, change);
    const [first, second] = await Promise.all([enqueue(), enqueue()]);
    assert.ok(first?.type === 'queued');
    assert.deepEqual(second, first);
    assert.equal(await count(profileId), 1);
    assert.equal(await store.enqueue(phone, mac.deviceId, id, randomBytes(29)), null);
    assert.deepEqual(await store.nextChange(mac, phone.deviceId), { operationId: id, ciphertext: change });
    assert.ok(await store.acknowledge(mac, phone.deviceId, id, receipt));
    assert.deepEqual(await enqueue(), { type: 'ack', ciphertext: receipt });
    assert.equal(await store.enqueue(phone, mac.deviceId, id, randomBytes(29)), null);
    assert.deepEqual(await store.pendingSenders(mac), []);
    const { rows } = await pool.query(`
      SELECT ciphertext, receipt, expires_at,
             expires_at BETWEEN now() + interval '719 hours' AND now() + interval '720 hours' AS lifetime
        FROM denoti.sync_queue WHERE profile_id = $1
    `, [profileId]);
    assert.deepEqual(rows, [{ ciphertext: null, receipt, expires_at: new Date(first.expiresAt), lifetime: true }]);
  });

  await t.test('only trusted devices in the same profile can exchange each recipient’s own copy', async () => {
    const { phone, mac, profileId } = await pair();
    const { phone: foreign } = await pair();
    const { third, key } = await enrollThird(phone);
    const id = randomUUID(), change = randomBytes(29), other = randomBytes(30), receipt = randomBytes(28);
    assert.ok(await store.enqueue(phone, mac.deviceId, id, change));
    for (const invalid of [foreign, third, { ...mac, sessionId: phone.sessionId }]) {
      assert.equal(await store.enqueue(invalid, phone.deviceId, id, other), null);
      assert.equal(await store.settle(invalid, phone.deviceId, id), false);
      assert.equal(await store.supersede(invalid, phone.deviceId, id), false);
      assert.deepEqual(await store.pendingSenders(invalid), []);
      assert.equal(await store.nextChange(invalid, phone.deviceId), null);
      assert.equal(await store.acknowledge(invalid, phone.deviceId, id, receipt), false);
    }
    for (const to of [foreign, third, phone]) {
      assert.equal(await store.enqueue(phone, to.deviceId, id, other), null);
      assert.equal(await store.settle(phone, to.deviceId, id), false);
      assert.equal(await store.supersede(phone, to.deviceId, id), false);
    }
    assert.ok(await store.approve(phone, third.deviceId, key));
    assert.ok(await store.enqueue(phone, third.deviceId, id, other));
    assert.ok(await store.acknowledge(mac, phone.deviceId, id, receipt));
    assert.equal(await store.settle(phone, third.deviceId, id), false);
    assert.deepEqual(await store.enqueue(phone, mac.deviceId, id, change), { type: 'ack', ciphertext: receipt });
    assert.deepEqual(await store.pendingSenders(third), [phone.deviceId]);
    assert.deepEqual(await store.nextChange(third, phone.deviceId), { operationId: id, ciphertext: other });
    assert.ok(await store.revokeDevice(phone, mac.deviceId));
    assert.equal(await store.enqueue(phone, mac.deviceId, id, change), null);
    assert.equal(await store.settle(phone, mac.deviceId, id), false);
    assert.equal(await store.supersede(phone, mac.deviceId, id), false);
    assert.equal(await count(profileId), 1);
    assert.ok(await store.deleteProfile(phone));
    assert.equal(await count(profileId), 0);
  });

  await t.test('settlement is idempotent and scoped to the profile, direction, recipient and operation', async () => {
    const { phone, mac, profileId } = await pair();
    const other = await pair();
    const id = randomUUID(), next = randomUUID(), change = randomBytes(48), receipt = randomBytes(28);
    for (const [from, to, operation] of [
      [phone, mac, id], [mac, phone, id], [phone, mac, next], [other.phone, other.mac, id],
    ] as const) {
      assert.ok(await store.enqueue(from, to.deviceId, operation, change));
      assert.equal(await store.settle(from, to.deviceId, operation), false);
      assert.ok(await store.acknowledge(to, from.deviceId, operation, receipt));
    }
    assert.equal(await store.settle({ ...phone, sessionId: mac.sessionId }, mac.deviceId, id), false);
    assert.equal(await store.settle({ ...phone, profileId: other.profileId }, mac.deviceId, id), false);
    assert.equal(await count(profileId), 3);
    const settle = () => store.settle(phone, mac.deviceId, id);
    assert.deepEqual(await Promise.all([settle(), settle()]), [true, true]);
    assert.equal(await count(profileId), 2);
    assert.equal(await count(other.profileId), 1);
    const saved = { type: 'ack', ciphertext: receipt };
    assert.deepEqual(await store.enqueue(phone, mac.deviceId, next, change), saved);
    assert.deepEqual(await store.enqueue(mac, phone.deviceId, id, change), saved);
    assert.deepEqual(await store.enqueue(other.phone, other.mac.deviceId, id, change), saved);
  });

  await t.test('supersession removes one ciphertext or receipt and leaves every other route intact', async () => {
    const { phone, mac, profileId } = await pair();
    const { third, key } = await enrollThird(phone);
    assert.ok(await store.approve(phone, third.deviceId, key));
    const other = await pair();
    const id = randomUUID(), tail = randomUUID(), change = randomBytes(48);
    for (const [from, to, op] of [
      [phone, mac, id], [phone, third, id], [third, mac, id], [mac, phone, id],
      [other.phone, other.mac, id], [phone, mac, tail],
    ] as const) {
      assert.ok(await store.enqueue(from, to.deviceId, op, change));
    }
    assert.equal(await store.supersede({ ...phone, sessionId: third.sessionId }, mac.deviceId, id), false);
    assert.equal(await store.supersede({ ...phone, profileId: other.profileId }, mac.deviceId, id), false);
    assert.equal(await count(profileId), 5);
    const remove = () => store.supersede(phone, mac.deviceId, id);
    assert.deepEqual(await Promise.all([remove(), remove()]), [true, true]);
    assert.equal(await count(profileId), 4);
    assert.equal(await store.acknowledge(mac, phone.deviceId, id, randomBytes(28)), false);
    assert.deepEqual(await store.nextChange(mac, phone.deviceId), { operationId: tail, ciphertext: change });
    for (const [from, to] of [[phone, third], [third, mac], [mac, phone], [other.phone, other.mac]] as const) {
      assert.deepEqual(await store.nextChange(to, from.deviceId), { operationId: id, ciphertext: change });
    }
    assert.ok(await store.acknowledge(mac, phone.deviceId, tail, randomBytes(28)));
    assert.ok(await store.supersede(phone, mac.deviceId, tail));
    assert.equal(await count(profileId), 3);
  });

  await t.test('expiry permits cancellation by known ID without restoring peer visibility or authorization', async () => {
    const { phone, mac, profileId } = await pair();
    const id = randomUUID(), change = randomBytes(48);
    assert.ok(await store.renew(mac));
    assert.ok(await store.enqueue(phone, mac.deviceId, id, change));
    await pool.query(`
      UPDATE denoti.sync_queue SET expires_at = now() - interval '1 second' WHERE profile_id = $1
    `, [profileId]);
    await expireGrants(mac);
    assert.equal((await store.trustDevices(phone)).some(d => d.id === mac.deviceId), false);
    assert.equal((await store.devices(profileId, phone)).some(d => d.id === mac.deviceId), false);
    assert.equal(await store.supersede(mac, phone.deviceId, id), false);
    assert.ok(await store.supersede(phone, mac.deviceId, id));
    assert.equal(await count(profileId), 0);
    assert.ok(await store.supersede(phone, mac.deviceId, id));
    assert.equal(await store.enqueue(phone, mac.deviceId, randomUUID(), change), null);
  });

  await t.test('rotation preserves pending changes while logout purges both directions', async () => {
    const { phone, mac, profileId } = await pair();
    const refresh = await store.renew(mac);
    assert.ok(refresh);
    await pool.query(`
      UPDATE denoti.sessions SET created_at = now() - interval '2 hours', expires_at = now() - interval '1 hour'
       WHERE id = $1
    `, [mac.sessionId]);
    const id = randomUUID(), change = randomBytes(29);
    assert.ok(await store.enqueue(phone, mac.deviceId, id, change));
    assert.equal(await store.nextChange(mac, phone.deviceId), null);
    const rotated = await store.rotate(refresh);
    assert.ok(rotated);
    assert.deepEqual(await store.nextChange(rotated, phone.deviceId), { operationId: id, ciphertext: change });
    assert.ok(await store.enqueue(rotated, phone.deviceId, randomUUID(), change));
    await Promise.all([store.revoke(rotated), store.enqueue(phone, mac.deviceId, randomUUID(), change)]);
    assert.equal(await count(profileId), 0);
    assert.equal(await store.enqueue(phone, mac.deviceId, id, change), null);
  });

  await t.test('only the pending recipient retains an expired sender in both device lists until ACK', async t => {
    const { phone, mac, profileId, devices } = await pair();
    const { third, key } = await enrollThird(mac);
    assert.ok(await store.approve(mac, third.deviceId, key));
    const pinned = (await store.trustDevices(mac)).find(d => d.id === phone.deviceId);
    assert.ok(pinned?.trusted);
    const app = await buildApp(store);
    t.after(() => app.close());
    const senderIn = async (url: string, token: string) => {
      const result = await app.inject({ url, headers: { authorization: 'Bearer ' + token } });
      assert.equal(result.statusCode, 200);
      return result.json().devices.find((d: { id: string }) => d.id === phone.deviceId);
    };
    const id = randomUUID(), change = randomBytes(88);
    assert.ok(await store.renew(phone));
    assert.ok(await store.enqueue(phone, mac.deviceId, id, change));
    assert.ok(await store.enqueue(phone, third.deviceId, id, change));
    await pool.query(`
      UPDATE denoti.sync_queue SET expires_at = now() - interval '1 second'
       WHERE profile_id = $1 AND recipient_id = $2
    `, [profileId, third.deviceId]);
    await expireGrants(phone);
    assert.equal((await store.devices(profileId)).some(d => d.id === phone.deviceId), false);
    assert.deepEqual(await store.devices(profileId, { ...mac, sessionId: third.sessionId }), []);
    assert.deepEqual(await store.devices(randomUUID(), mac), []);
    assert.equal(await senderIn('/v1/trust', third.token), undefined);
    assert.equal(await senderIn('/v1/devices', third.token), undefined);
    const { appRules, ...legacy } = pinned;
    assert.equal(appRules, false);
    assert.deepEqual(await senderIn('/v1/trust', devices[1].token), legacy);
    assert.deepEqual(await senderIn('/v1/devices', devices[1].token), { id: phone.deviceId, platform: 'ios' });
    assert.equal(await store.enqueue(mac, phone.deviceId, randomUUID(), change), null);
    assert.deepEqual(await store.pendingSenders(mac), [phone.deviceId]);
    assert.deepEqual(await store.nextChange(mac, phone.deviceId), { operationId: id, ciphertext: change });
    assert.ok(await store.acknowledge(mac, phone.deviceId, id, randomBytes(28)));
    assert.equal(await senderIn('/v1/trust', devices[1].token), undefined);
    assert.equal(await senderIn('/v1/devices', devices[1].token), undefined);
    assert.equal(await store.enqueue(phone, mac.deviceId, id, change), null);
  });

  await t.test('only the original sender can recover an ACK after recipient grant expiry until settlement', async () => {
    const { phone, mac, profileId } = await pair();
    const { third, key } = await enrollThird(phone);
    assert.ok(await store.approve(phone, third.deviceId, key));
    const pinned = (await store.trustDevices(phone)).find(d => d.id === mac.deviceId);
    assert.ok(pinned?.trusted);
    const id = randomUUID(), pending = randomUUID(), change = randomBytes(88), receipt = randomBytes(28);
    assert.ok(await store.renew(mac));
    for (const sender of [phone, third]) {
      assert.ok(await store.enqueue(sender, mac.deviceId, id, change));
      assert.ok(await store.acknowledge(mac, sender.deviceId, id, receipt));
    }
    assert.ok(await store.enqueue(phone, mac.deviceId, pending, change));
    await pool.query(`
      UPDATE denoti.sync_queue SET expires_at = now() - interval '1 second'
       WHERE profile_id = $1 AND sender_id = $2
    `, [profileId, third.deviceId]);
    await expireGrants(mac);
    const peer = (d: { id: string }) => d.id === mac.deviceId;
    assert.equal((await store.devices(profileId)).some(peer), false);
    assert.equal((await store.devices(profileId, third)).some(peer), false);
    assert.equal((await store.trustDevices(third)).some(peer), false);
    assert.equal(await store.enqueue(third, mac.deviceId, id, change), null);
    assert.deepEqual((await store.trustDevices(phone)).find(peer), pinned);
    assert.deepEqual((await store.devices(profileId, phone)).find(peer), { id: mac.deviceId, platform: 'macos' });
    assert.equal(await store.enqueue(phone, mac.deviceId, randomUUID(), change), null);
    assert.equal(await store.enqueue(phone, mac.deviceId, pending, change), null);
    assert.equal(await store.enqueue(phone, mac.deviceId, id, randomBytes(88)), null);
    assert.deepEqual(await store.enqueue(phone, mac.deviceId, id, change), { type: 'ack', ciphertext: receipt });
    assert.ok(await store.settle(phone, mac.deviceId, id));
    assert.equal((await store.trustDevices(phone)).some(peer), false);
    assert.equal((await store.devices(profileId, phone)).some(peer), false);
    assert.equal(await store.enqueue(phone, mac.deviceId, id, change), null);
  });

  await t.test('a full queue allows exact retries, ACKs and settlement without dropping undelivered data', async () => {
    const { phone, mac, profileId } = await pair();
    const id = randomUUID(), change = randomBytes(29);
    const enqueue = (op: string) => store.enqueue(phone, mac.deviceId, op, change);
    const first = await enqueue(id);
    assert.ok(first?.type === 'queued');
    await pool.query(`
      INSERT INTO denoti.sync_queue(profile_id, sender_id, recipient_id, operation_id, digest, receipt)
      SELECT $1, $2, $3, gen_random_uuid(), $4, $5 FROM generate_series(1, 16383)
    `, [profileId, phone.deviceId, mac.deviceId, randomBytes(32), randomBytes(28)]);
    assert.equal(await enqueue(randomUUID()), null);
    assert.deepEqual(await enqueue(id), first);
    const receipt = randomBytes(28);
    assert.ok(await store.acknowledge(mac, phone.deviceId, id, receipt));
    assert.deepEqual(await enqueue(id), { type: 'ack', ciphertext: receipt });
    await store.settle(phone, mac.deviceId, id);
    assert.ok(await enqueue(randomUUID()));
    await pool.query(`
      UPDATE denoti.sync_queue SET expires_at = now() - interval '1 second'
       WHERE profile_id = $1 AND receipt IS NOT NULL
    `, [profileId]);
    await store.purgeQueue();
    assert.equal(await count(profileId), 1);
  });

  await t.test('only the first live change can be acknowledged and cleanup removes expired data and receipts', async () => {
    const { phone, mac, profileId } = await pair();
    const delivered = randomUUID(), pending = randomUUID(), live = randomUUID(), change = randomBytes(29);
    assert.ok(await store.enqueue(phone, mac.deviceId, delivered, change));
    assert.ok(await store.enqueue(phone, mac.deviceId, pending, change));
    assert.equal(await store.acknowledge(mac, phone.deviceId, pending, randomBytes(28)), false);
    assert.ok(await store.acknowledge(mac, phone.deviceId, delivered, randomBytes(28)));
    assert.ok(await store.enqueue(mac, phone.deviceId, live, change));
    await pool.query(`
      UPDATE denoti.sync_queue SET expires_at = now() - interval '1 second'
       WHERE profile_id = $1 AND recipient_id = $2
    `, [profileId, mac.deviceId]);
    assert.deepEqual(await store.pendingSenders(mac), []);
    assert.equal(await store.nextChange(mac, phone.deviceId), null);
    assert.equal(await store.acknowledge(mac, phone.deviceId, pending, randomBytes(28)), false);
    await store.purgeQueue();
    assert.equal(await count(profileId), 1);
    assert.deepEqual(await store.nextChange(phone, mac.deviceId), { operationId: live, ciphertext: change });
  });
});
