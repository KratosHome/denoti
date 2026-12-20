import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { on, once } from 'node:events';
import { test, type TestContext } from 'node:test';
import { WebSocket } from 'ws';
import { noTrust } from './trust_fixture.js';
import { buildApp } from '../src/app.js';
import type { Principal, TrustStore } from '../src/store.js';

const profileId = randomUUID();
const phone = { profileId, deviceId: randomUUID(), sessionId: randomUUID() };
const mac = { profileId, deviceId: randomUUID(), sessionId: randomUUID() };
const foreign = { profileId: randomUUID(), deviceId: randomUUID(), sessionId: randomUUID() };
const credentials = new Map([phone, mac, foreign].map((principal, n) =>
  [Buffer.alloc(32, n + 1).toString('base64url'), principal] as const));
const auth = (device: Principal) => ({
  authorization: 'Bearer ' + [...credentials].find(([, value]) => value === device)![0],
});

function packet(type: 'change' | 'ack', target: Principal, operationId: string) {
  return { type, to: target.deviceId, operationId,
    ciphertext: Buffer.alloc(type === 'change' ? 29 : 28, 1).toString('base64') };
}

async function listen(t: TestContext) {
  const revoked = new Set<string>();
  const store: TrustStore = {
    ...noTrust,
    async trusted() { return true; },
    async signIn() { throw new Error('No login providers'); },
    async link() { return false; },
    async authenticate(token) {
      if (token === 'x'.repeat(43)) throw new Error('private storage detail ' + token);
      const device = credentials.get(token);
      return device && !revoked.has(device.sessionId) ? device : null;
    },
    async active(device) { return !revoked.has(device.sessionId); },
    async revoke(device) { revoked.add(device.sessionId); },
    async providers(id) { return id === profileId ? ['apple'] : []; },
    async devices(id) {
      return [...credentials.values()].filter(p => p.profileId === id)
        .map(p => ({ id: p.deviceId, platform: p === phone ? 'ios' : 'macos' }));
    },
  };
  const app = await buildApp(store);
  const url = await app.listen({ host: '127.0.0.1', port: 0 });
  const sockets = new Set<WebSocket>();
  t.after(async () => {
    for (const socket of sockets) socket.terminate();
    await app.close();
  });
  function socket(headers: Record<string, string>, path = '/v1/sync') {
    const ws = new WebSocket(url.replace('http:', 'ws:') + path, { headers });
    sockets.add(ws);
    return ws;
  }
  async function connect(device: Principal, online: Principal[] = []) {
    const ws = socket(auth(device));
    const messages = on(ws, 'message');
    const next = async () => JSON.parse((await messages.next()).value[0].toString());
    await once(ws, 'open');
    assert.deepEqual(await next(), {
      type: 'ready', deviceId: device.deviceId, onlineDeviceIds: online.map(p => p.deviceId),
    });
    return { ws, next, send: (value: object) => ws.send(JSON.stringify(value)) };
  }
  return { url, socket, connect, store };
}

const options = { timeout: 10_000 };

test('HTTP exposes only the authenticated profile and never echoes credentials or errors', options, async t => {
  const { url } = await listen(t);
  const headers = auth(phone);
  assert.deepEqual(await (await fetch(url + '/healthz')).json(), { status: 'ok' });
  const me = await fetch(url + '/v1/me', { headers });
  assert.equal(me.headers.get('cache-control'), 'no-store');
  assert.deepEqual(await me.json(), { ...phone, providers: ['apple'] });
  assert.deepEqual(await (await fetch(url + '/v1/devices', { headers })).json(), {
    devices: [{ id: phone.deviceId, platform: 'ios' }, { id: mac.deviceId, platform: 'macos' }],
  });
  for (const [path, init, status, error] of [
    ['/v1/me', {}, 401, 'unauthorized'],
    ['/v1/me', { headers: { ...headers, origin: 'https://site.invalid' } }, 403, 'forbidden'],
    ['/v1/me?token=private', { headers }, 400, 'bad_request'],
    ['/v1/session', { method: 'DELETE', headers, body: 'private' }, 400, 'bad_request'],
    ['/v1/sync', { headers }, 426, 'upgrade_required'],
    ['/v1/journal', { headers }, 404, 'not_found'],
    ['/v1/me', { headers: { authorization: 'Bearer ' + 'x'.repeat(43) } }, 503, 'unavailable'],
  ] as const) {
    const response = await fetch(url + path, init);
    assert.equal(response.status, status, path);
    assert.deepEqual(await response.json(), { error });
    assert.equal(response.headers.get('access-control-allow-origin'), null);
  }
});

test('WebSocket upgrades require a bearer session, exact path and native client', options, async t => {
  const { socket } = await listen(t);
  const headers = auth(phone);
  for (const [path, request, status] of [
    ['/v1/sync', {}, 401],
    ['/v1/sync', { cookie: headers.authorization }, 401],
    ['/v1/sync', { authorization: 'Bearer ' + 'z'.repeat(43) }, 401],
    ['/v1/sync', { ...headers, origin: 'https://site.invalid' }, 403],
    ['/v1/sync', { ...headers, 'sec-fetch-site': 'same-origin' }, 403],
    ['/v1/sync?token=private', headers, 400],
    ['/v1/me', headers, 400],
  ] as const) {
    await assert.rejects(once(socket(request, path), 'open'), new RegExp('response: ' + status));
  }
});

test('offline and foreign peers are indistinguishable, with no replay on connect', options, async t => {
  const { connect } = await listen(t);
  const a = await connect(phone);
  const outsider = await connect(foreign);
  for (const target of [mac, foreign]) {
    const operationId = randomUUID();
    a.send(packet('change', target, operationId));
    assert.deepEqual(await a.next(), { type: 'unavailable', deviceId: target.deviceId, operationId });
  }
  const b = await connect(mac, [phone]);
  assert.deepEqual(await a.next(), { type: 'presence', deviceId: mac.deviceId, online: true });
  const op = randomUUID();
  outsider.send(packet('change', phone, op));
  assert.deepEqual(await outsider.next(), { type: 'unavailable', deviceId: phone.deviceId, operationId: op });
  const fresh = packet('change', mac, op);
  a.send(fresh);
  assert.deepEqual(await b.next(), {
    type: 'change', from: phone.deviceId, operationId: op, ciphertext: fresh.ciphertext,
  });
});

test('only the matching recipient ACK clears a pending change', options, async t => {
  const { connect } = await listen(t);
  const a = await connect(phone);
  const b = await connect(mac, [phone]);
  await a.next();
  const first = randomUUID(), second = randomUUID();
  a.send(packet('change', mac, first));
  assert.equal((await b.next()).operationId, first);
  a.send(packet('change', mac, second));
  assert.deepEqual(await a.next(), { type: 'unavailable', deviceId: mac.deviceId, operationId: second });
  b.send(packet('ack', phone, second));
  const saved = packet('ack', phone, first);
  b.send(saved);
  assert.deepEqual(await a.next(), {
    type: 'ack', from: mac.deviceId, operationId: first, ciphertext: saved.ciphertext,
  });
  b.send(saved);
  b.send(packet('change', phone, second));
  assert.equal((await a.next()).type, 'change');
});

test('disconnect discards pending relay state and revocation closes the session', options, async t => {
  const { url, connect, socket } = await listen(t);
  const a = await connect(phone);
  const b = await connect(mac, [phone]);
  await a.next();
  const operationId = randomUUID();
  a.send(packet('change', mac, operationId));
  await b.next();
  b.ws.terminate();
  assert.deepEqual(await a.next(), { type: 'unavailable', deviceId: mac.deviceId, operationId });
  assert.deepEqual(await a.next(), { type: 'presence', deviceId: mac.deviceId, online: false });
  const reconnected = await connect(mac, [phone]);
  await a.next();
  reconnected.send(packet('ack', phone, operationId));
  const closed = once(reconnected.ws, 'close');
  const result = await fetch(url + '/v1/session', { method: 'DELETE', headers: auth(mac) });
  assert.equal(result.status, 204);
  assert.equal((await closed)[0], 1008);
  assert.deepEqual(await a.next(), { type: 'presence', deviceId: mac.deviceId, online: false });
  await assert.rejects(once(socket(auth(mac)), 'open'), /response: 401/);
});

test('the relay rechecks recipient access before forwarding a new change', options, async t => {
  const { connect, store } = await listen(t);
  const a = await connect(phone);
  const b = await connect(mac, [phone]);
  await a.next();
  await store.revoke(mac);
  const closed = once(b.ws, 'close');
  const operationId = randomUUID();
  a.send(packet('change', mac, operationId));
  assert.equal((await closed)[0], 1008);
  assert.deepEqual(await a.next(), { type: 'presence', deviceId: mac.deviceId, online: false });
  assert.deepEqual(await a.next(), { type: 'unavailable', deviceId: mac.deviceId, operationId });
});

test('invalid frames close the connection without delivering content', options, async t => {
  const { connect } = await listen(t);
  const change = packet('change', mac, randomUUID());
  for (const [frame, code] of [
    ['bad JSON', 1008],
    [Buffer.from(JSON.stringify(change)), 1008],
    [JSON.stringify({ ...change, to: phone.deviceId }), 1008],
    [JSON.stringify({ ...change, from: foreign.deviceId }), 1008],
    [JSON.stringify({ ...change, ciphertext: 'plaintext' }), 1008],
    [JSON.stringify({ ...change, ciphertext: Buffer.alloc(65565).toString('base64') }), 1008],
    ['x'.repeat(96 * 1024 + 1), 1009],
  ] as const) {
    const { ws } = await connect(phone);
    const closed = once(ws, 'close');
    ws.send(frame);
    assert.equal((await closed)[0], code);
  }
});
