import assert from 'node:assert/strict';
import { randomBytes, randomUUID } from 'node:crypto';
import { on, once } from 'node:events';
import { test, type TestContext } from 'node:test';
import { setImmediate } from 'node:timers/promises';
import { Pool } from 'pg';
import { WebSocket } from 'ws';
import { buildApp } from '../src/app.js';
import { Inbox } from '../src/inbox.js';
import { migrate, PostgresStore, provisionPair, type Principal } from '../src/store.js';
import { noTrust } from './trust_fixture.js';

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;
const options = {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
  timeout: 30_000,
};
type Device = { token: string; deviceId: string };
const auth = (device: Device) => ({ authorization: 'Bearer ' + device.token });
const change = (target: Device) => ({
  type: 'change', to: target.deviceId, operationId: randomUUID(), ciphertext: randomBytes(48).toString('base64'),
});
const ack = (target: Device, { operationId }: ReturnType<typeof change>) => ({
  type: 'ack', to: target.deviceId, operationId, ciphertext: randomBytes(28).toString('base64'),
});
const forwarded = (sender: Device, { type, ciphertext, operationId }: ReturnType<typeof change>) =>
  ({ type, from: sender.deviceId, ciphertext, operationId });
const unavailable = ({ to, operationId }: ReturnType<typeof change>) =>
  ({ type: 'unavailable', deviceId: to, operationId });

async function fixture(t: TestContext) {
  const pool = new Pool({ connectionString, max: 4, statement_timeout: 5000 });
  const store = new PostgresStore(pool);
  const owners: Principal[] = [];
  const sockets = new Set<WebSocket>();
  let app: Awaited<ReturnType<typeof buildApp>> | undefined;
  let url: string;
  async function stop() {
    for (const ws of sockets) ws.terminate();
    await app?.close();
  }
  t.after(async () => {
    try {
      await stop();
      for (const owner of owners) await store.deleteProfile(owner);
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);
  async function pair() {
    const result = await provisionPair(pool);
    const owner = await store.authenticate(result.devices[0].token);
    assert.ok(owner);
    owners.push(owner);
    return result.devices;
  }
  async function restart(serverStore = new PostgresStore(pool)) {
    await stop();
    app = await buildApp(serverStore);
    url = await app.listen({ host: '127.0.0.1', port: 0 });
  }
  function socket(headers: Record<string, string>, path = '/v2/sync') {
    const ws = new WebSocket(url.replace('http:', 'ws:') + path, { headers });
    sockets.add(ws);
    ws.once('close', () => sockets.delete(ws));
    return ws;
  }
  async function connect(device: Device, online: Device[] = [], path?: string) {
    const ws = socket(auth(device), path);
    const messages = on(ws, 'message', { close: ['close'] });
    const next = async () => {
      const frame = await messages.next();
      assert.ok(!frame.done, 'The relay closed before delivering the expected frame');
      return JSON.parse(frame.value[0].toString());
    };
    const send = (frame: object) => ws.send(JSON.stringify(frame));
    await once(ws, 'open');
    assert.deepEqual(await next(), {
      type: 'ready', deviceId: device.deviceId, onlineDeviceIds: online.map(d => d.deviceId),
    });
    async function enqueue(frame: ReturnType<typeof change>) {
      send(frame);
      const result = await next();
      const { expiresAt } = result;
      assert.deepEqual(result, { type: 'queued', deviceId: frame.to, operationId: frame.operationId, expiresAt });
      assert.equal(new Date(expiresAt).toISOString(), expiresAt);
      return expiresAt;
    }
    return { ws, next, send, enqueue };
  }
  const [phone, mac] = await pair();
  await restart();
  return { phone, mac, pair, connect, socket, restart, store, pool, origin: () => url };
}

test('v2 persists FIFO changes and offline receipts across independent server restarts', options, async t => {
  const { phone, mac, connect, restart } = await fixture(t);
  const a = await connect(phone);
  const first = change(mac), second = change(mac);
  const deadline = await a.enqueue(first);
  await a.enqueue(second);
  assert.equal(await a.enqueue(first), deadline);
  const collision = { ...first, ciphertext: second.ciphertext };
  a.send(collision);
  assert.deepEqual(await a.next(), unavailable(first));

  await restart();
  const b = await connect(mac);
  assert.deepEqual(await b.next(), forwarded(phone, first));
  b.send(ack(phone, second)); // Not delivered yet. An ACK cannot skip the head.
  const reverse = change(phone);
  const reverseDeadline = await b.enqueue(reverse); // Barrier after the out-of-order ACK.
  b.ws.close();
  await once(b.ws, 'close');
  const resumed = await connect(mac);
  assert.deepEqual(await resumed.next(), forwarded(phone, first));
  const savedFirst = ack(phone, first), savedSecond = ack(phone, second);
  resumed.send(savedFirst);
  assert.deepEqual(await resumed.next(), forwarded(phone, second));
  resumed.send(savedSecond);
  assert.equal(await resumed.enqueue(reverse), reverseDeadline);

  await restart();
  const original = await connect(phone);
  assert.deepEqual(await original.next(), forwarded(mac, reverse));
  original.send(collision);
  assert.deepEqual(await original.next(), unavailable(first));
  original.send(first);
  assert.deepEqual(await original.next(), forwarded(mac, savedFirst));
  original.send(second);
  assert.deepEqual(await original.next(), forwarded(mac, savedSecond));
  const fresh = change(mac);
  await original.enqueue(fresh);
  const reopened = await connect(mac, [phone]);
  assert.deepEqual(await reopened.next(), forwarded(phone, fresh));
});

test('v2 settlement removes only a receipt belonging to the original sender', options, async t => {
  const { phone, mac, connect, pool } = await fixture(t);
  const packet = change(mac), barrier = change(mac);
  const settled = { type: 'settled', to: mac.deviceId, operationId: packet.operationId };
  const rows = async () => (await pool.query(`
    SELECT ciphertext, receipt FROM denoti.sync_queue
     WHERE sender_id = $1 AND recipient_id = $2 AND operation_id = $3
  `, [phone.deviceId, mac.deviceId, packet.operationId])).rows;
  const legacy = await connect(phone, [], '/v1/sync');
  const closed = once(legacy.ws, 'close');
  legacy.send(settled);
  assert.equal((await closed)[0], 1008);

  const sender = await connect(phone);
  await sender.enqueue(packet);
  sender.send(settled);
  await sender.enqueue(barrier);
  assert.deepEqual(await rows(), [{ ciphertext: Buffer.from(packet.ciphertext, 'base64'), receipt: null }]);

  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  assert.deepEqual(await receiver.next(), forwarded(phone, packet));
  const receipt = ack(phone, packet);
  receiver.send(receipt);
  assert.deepEqual(await sender.next(), forwarded(mac, receipt));
  assert.deepEqual(await receiver.next(), forwarded(phone, barrier));
  receiver.send({ ...settled, to: phone.deviceId });
  const reverse = change(phone);
  await receiver.enqueue(reverse);
  assert.deepEqual(await sender.next(), forwarded(mac, reverse));
  assert.deepEqual(await rows(), [{ ciphertext: null, receipt: Buffer.from(receipt.ciphertext, 'base64') }]);
  sender.send(settled);
  await sender.enqueue(barrier);
  assert.deepEqual(await rows(), []);
});

test('a failed sender check after ACK commit triggers receipt recovery', options, async t => {
  const { phone, mac, connect, store, restart } = await fixture(t);
  await restart(store);
  const sender = await connect(phone);
  const packet = change(mac);
  await sender.enqueue(packet);
  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await receiver.next(), forwarded(phone, packet));
  const trusted = store.trusted.bind(store);
  let interrupted = false;
  store.trusted = async principal => {
    if (!interrupted && principal.deviceId === phone.deviceId) {
      interrupted = true;
      throw new Error('Transient lookup failure');
    }
    return trusted(principal);
  };
  const receipt = ack(phone, packet);
  const disconnected = once(sender.ws, 'close');
  receiver.send(receipt);
  await disconnected;
  assert.equal(interrupted, true);
  assert.deepEqual(await receiver.next(), { type: 'presence', deviceId: phone.deviceId, online: false });
  const resumed = await connect(phone, [mac]);
  resumed.send(packet);
  assert.deepEqual(await resumed.next(), forwarded(mac, receipt));
  resumed.send({ type: 'settled', to: mac.deviceId, operationId: packet.operationId, confirm: true });
  assert.deepEqual(await resumed.next(), { type: 'cleared', deviceId: mac.deviceId, operationId: packet.operationId });
});

test('confirmed settlement survives a lost response and cannot discard an undelivered change', options, async t => {
  const { phone, mac, connect, pair, restart, pool } = await fixture(t);
  const [foreign] = await pair();
  const packet = change(mac);
  const settle = { type: 'settled', to: packet.to, operationId: packet.operationId, confirm: true };
  const cleared = { type: 'cleared', deviceId: packet.to, operationId: packet.operationId };
  const sender = await connect(phone);
  await sender.enqueue(packet);
  sender.send(settle);
  assert.deepEqual(await sender.next(), unavailable(packet));
  sender.send({ ...settle, to: foreign.deviceId });
  assert.deepEqual(await sender.next(), unavailable({ ...packet, to: foreign.deviceId }));

  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  assert.deepEqual(await receiver.next(), forwarded(phone, packet));
  const receipt = ack(phone, packet);
  receiver.send(receipt);
  assert.deepEqual(await sender.next(), forwarded(mac, receipt));

  const dropped = once(sender.ws, 'message');
  sender.send(settle);
  // Observe the wire response but simulate losing it before the sender records it.
  assert.deepEqual(JSON.parse((await dropped)[0].toString()), cleared);
  const result = await pool.query(`
    SELECT 1 FROM denoti.sync_queue WHERE sender_id = $1 AND recipient_id = $2 AND operation_id = $3
  `, [phone.deviceId, mac.deviceId, packet.operationId]);
  assert.equal(result.rowCount, 0);
  await restart();
  const resumed = await connect(phone);
  resumed.send(settle);
  assert.deepEqual(await resumed.next(), cleared);
  resumed.send(settle);
  assert.deepEqual(await resumed.next(), cleared);
});

test('only a v2 settlement may request confirmation and only with the literal true', options, async t => {
  const { phone, mac, connect } = await fixture(t);
  const settle = { type: 'settled', to: mac.deviceId, operationId: randomUUID(), confirm: true };
  for (const [path, frame] of [
    ['/v1/sync', settle],
    ['/v2/sync', { ...settle, confirm: false }],
    ['/v2/sync', { ...settle, confirm: 'true' }],
    ['/v2/sync', { ...settle, confirm: 1 }],
    ['/v2/sync', { ...settle, type: 'defer' }],
    ['/v2/sync', { ...settle, ciphertext: '' }],
    ['/v2/sync', { ...settle, from: phone.deviceId }],
    ['/v2/sync', { ...settle, to: phone.deviceId }],
  ] as const) {
    const invalid = await connect(phone, [], path);
    const closed = once(invalid.ws, 'close');
    invalid.send(frame);
    assert.equal((await closed)[0], 1008);
  }
});

test('v2 supersession releases a live head and a lost confirmation can be retried after restart', options, async t => {
  const { phone, mac, connect, pair, restart } = await fixture(t);
  const [foreign] = await pair();
  const first = change(mac), second = change(mac), third = change(mac);
  const cancel = { type: 'supersede', to: mac.deviceId, operationId: first.operationId };
  const done = { type: 'superseded', deviceId: mac.deviceId, operationId: first.operationId };
  const sender = await connect(phone);
  sender.send({ ...cancel, to: foreign.deviceId });
  assert.deepEqual(await sender.next(), unavailable({ ...first, to: foreign.deviceId }));
  await sender.enqueue(first);
  await sender.enqueue(second);
  await sender.enqueue(third);
  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  assert.deepEqual(await receiver.next(), forwarded(phone, first));
  sender.send(cancel);
  assert.deepEqual(await sender.next(), done);
  assert.deepEqual(await receiver.next(), forwarded(phone, second));
  sender.send(cancel);
  assert.deepEqual(await sender.next(), done);
  receiver.send(ack(phone, first)); // The old packet was already on the wire.
  const saved = ack(phone, second);
  receiver.send(saved);
  assert.deepEqual(await sender.next(), forwarded(mac, saved));
  assert.deepEqual(await receiver.next(), forwarded(phone, third));

  await restart();
  const retry = await connect(phone);
  retry.send(cancel);
  assert.deepEqual(await retry.next(), done);
  const reopened = await connect(mac, [phone]);
  assert.deepEqual(await reopened.next(), forwarded(phone, third));
});

test('supersede requires the exact three-field v2 command', options, async t => {
  const { phone, mac, connect } = await fixture(t);
  const cancel = { type: 'supersede', to: mac.deviceId, operationId: randomUUID() };
  for (const [path, frame] of [
    ['/v1/sync', cancel],
    ['/v2/sync', { ...cancel, from: phone.deviceId }],
    ['/v2/sync', { ...cancel, confirm: true }],
    ['/v2/sync', { ...cancel, ciphertext: '' }],
    ['/v2/sync', { ...cancel, operationId: 'invalid' }],
    ['/v2/sync', { ...cancel, to: phone.deviceId }],
    ['/v2/sync', { ...cancel, type: 'superseded' }],
  ] as const) {
    const socket = await connect(phone, [], path);
    const closed = once(socket.ws, 'close');
    socket.send(frame);
    assert.equal((await closed)[0], 1008);
  }
});

test('supersession racing a read or ACK cannot send a stale head or release its successor', async t => {
  const recipient = { profileId: randomUUID(), deviceId: randomUUID(), sessionId: randomUUID() };
  const from = randomUUID(), stale = randomUUID(), pending = randomUUID(), next = randomUUID();
  const delivered: string[] = [];
  const ids = [stale, pending, next];
  const inbox = new Inbox({
    ...noTrust,
    async nextChange() {
      const operationId = ids.shift();
      if (!operationId) return null;
      if (operationId === stale) inbox.supersede(from, stale);
      return { operationId, ciphertext: randomBytes(48) };
    },
    async acknowledge() {
      inbox.supersede(from, pending);
      await setImmediate();
      return false;
    },
  }, recipient, frame => { delivered.push(frame.operationId); return true; }, () => assert.fail('Unexpected close'));
  t.after(() => inbox.close());
  inbox.notify(from);
  await setImmediate();
  assert.deepEqual(delivered, [pending]);
  assert.equal(await inbox.acknowledge(from, pending, randomBytes(28)), false);
  assert.deepEqual(delivered, [pending, next]);
  assert.ok(inbox.expects(from, next));
});

test('defer frees a busy inbox for other senders despite concurrent notifications', async t => {
  const recipient = { profileId: randomUUID(), deviceId: randomUUID(), sessionId: randomUUID() };
  const a = randomUUID(), b = randomUUID(), c = randomUUID(), d = randomUUID();
  const delivered: string[] = [];
  const id = randomUUID();
  const inbox = new Inbox({
    ...noTrust,
    async pendingSenders() { return [a, b, c, d]; },
    async nextChange(_, from) {
      inbox.notify(from); // An enqueue raced this read.
      return { operationId: id, ciphertext: randomBytes(48) };
    },
    async acknowledge() { assert.fail('A deferred packet must remain untouched'); },
  }, recipient, frame => { delivered.push(frame.from); return true; }, () => assert.fail('Unexpected close'));
  t.after(() => inbox.close());
  await inbox.start();
  await setImmediate();
  assert.deepEqual(delivered, [a, b]);
  inbox.defer(a, randomUUID());
  inbox.defer(c, id);
  assert.ok(inbox.expects(a, id) && inbox.expects(b, id));
  inbox.defer(a, id);
  inbox.supersede(a, id);
  inbox.notify(a);
  inbox.defer(b, id);
  inbox.notify(b);
  await setImmediate();
  assert.deepEqual(delivered, [a, b, c, d]);
  assert.equal(await inbox.acknowledge(a, id, randomBytes(28)), false);
  inbox.defer(c, id);
  inbox.defer(d, id);
  inbox.notify(a);
  inbox.notify(b);
  await setImmediate();
  assert.deepEqual(delivered, [a, b, c, d]);
});

test('v2 defer leaves changes queued until the receiving socket reconnects', options, async t => {
  const { phone, mac, connect, store } = await fixture(t);
  const first = change(mac), second = change(mac);
  const defer = { type: 'defer', to: phone.deviceId, operationId: first.operationId };
  for (const [path, frame] of [['/v1/sync', defer], ['/v2/sync', { ...defer, ciphertext: '' }]] as const) {
    const invalid = await connect(mac, [], path);
    const closed = once(invalid.ws, 'close');
    invalid.send(frame);
    assert.equal((await closed)[0], 1008);
  }
  const sender = await connect(phone);
  const deadline = await sender.enqueue(first);
  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  assert.deepEqual(await receiver.next(), forwarded(phone, first));
  receiver.send(defer);
  receiver.send(ack(phone, first)); // This socket no longer owns an outstanding delivery.
  const reverse = change(phone);
  await receiver.enqueue(reverse);
  assert.deepEqual(await sender.next(), forwarded(mac, reverse));
  assert.equal(await sender.enqueue(first), deadline);
  await sender.enqueue(second);
  const target = await store.authenticate(mac.token);
  assert.ok(target);
  assert.deepEqual(await store.nextChange(target, phone.deviceId), {
    operationId: first.operationId, ciphertext: Buffer.from(first.ciphertext, 'base64'),
  });
  const receipt = ack(mac, reverse);
  sender.send(receipt);
  assert.deepEqual(await receiver.next(), forwarded(phone, receipt));
  receiver.ws.close();
  await once(receiver.ws, 'close');
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: false });
  const resumed = await connect(mac, [phone]);
  assert.deepEqual(await resumed.next(), forwarded(phone, first));
  resumed.send(ack(phone, first));
  assert.deepEqual(await resumed.next(), forwarded(phone, second));
});

test('a returning receiver can immediately acknowledge more than 100 offline changes', options, async t => {
  const { phone, mac, connect, store } = await fixture(t);
  const sender = await store.authenticate(phone.token);
  const target = await store.authenticate(mac.token);
  assert.ok(sender && target);
  const packets = Array.from({ length: 108 }, () => change(mac));
  for (const { to, operationId, ciphertext } of packets) {
    const result = await store.enqueue(sender, to, operationId, Buffer.from(ciphertext, 'base64'));
    assert.equal(result?.type, 'queued');
  }
  const receiver = await connect(mac);
  for (const packet of packets) {
    assert.deepEqual(await receiver.next(), forwarded(phone, packet));
    receiver.send(ack(phone, packet));
  }
  await receiver.enqueue(change(phone));
  assert.deepEqual(await store.pendingSenders(target), []);
});

test('only v2 connections consume queued packets and see v2 presence', options, async t => {
  const { phone, mac, connect } = await fixture(t);
  const sender = await connect(phone);
  const packet = change(mac);
  await sender.enqueue(packet);
  const legacy = await connect(mac, [], '/v1/sync');
  const transient = change(phone);
  legacy.send(transient);
  assert.deepEqual(await legacy.next(), unavailable(transient));
  legacy.ws.close();
  await once(legacy.ws, 'close');
  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  assert.deepEqual(await receiver.next(), forwarded(phone, packet));
  const receipt = ack(phone, packet);
  receiver.send(receipt);
  assert.deepEqual(await sender.next(), forwarded(mac, receipt));
  const live = change(phone);
  await receiver.enqueue(live);
  assert.deepEqual(await sender.next(), forwarded(mac, live));
});

test('v2 requires native trusted sessions and refuses invalid frames and inaccessible devices', options, async t => {
  const { phone, mac, pair, connect, socket, store, origin } = await fixture(t);
  const [foreign] = await pair();
  const owner = await store.authenticate(phone.token);
  assert.ok(owner);
  const proof = { provider: 'google' as const, issuer: 'https://google.invalid', subject: randomUUID() };
  assert.ok(await store.link(owner, proof));
  const untrusted = await store.signIn(proof, 'ios');
  assert.equal(untrusted.profileId, owner.profileId);
  await assert.rejects(once(socket({}), 'open'), /response: 401/);
  await assert.rejects(once(socket(auth(untrusted)), 'open'), /response: 403/);
  await assert.rejects(once(socket({ ...auth(phone), origin: 'https://site.invalid' }), 'open'), /response: 403/);
  await assert.rejects(once(socket(auth(phone), '/v2/sync?x=1'), 'open'), /response: 400/);
  const malformed = await connect(phone);
  const closed = once(malformed.ws, 'close');
  malformed.send({ ...change(mac), from: foreign.deviceId });
  assert.equal((await closed)[0], 1008);

  const sender = await connect(phone);
  for (const device of [untrusted, foreign]) {
    const packet = change(device);
    sender.send(packet);
    assert.deepEqual(await sender.next(), unavailable(packet));
  }
  const receiver = await connect(mac, [phone]);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  const packet = change(mac);
  await sender.enqueue(packet);
  assert.deepEqual(await receiver.next(), forwarded(phone, packet));
  const revoked = once(receiver.ws, 'close');
  const response = await fetch(origin() + '/v1/trust/' + mac.deviceId, { method: 'DELETE', headers: auth(phone) });
  assert.equal(response.status, 204);
  assert.equal((await revoked)[0], 1008);
  assert.deepEqual(await sender.next(), { type: 'presence', deviceId: mac.deviceId, online: false });
  sender.send(packet);
  assert.deepEqual(await sender.next(), unavailable(packet));
  await assert.rejects(once(socket(auth(mac)), 'open'), /response: 401/);
});
