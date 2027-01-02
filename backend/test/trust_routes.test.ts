import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { EventEmitter, once } from 'node:events';
import type { Socket } from 'node:net';
import { test, type TestContext } from 'node:test';
import { setImmediate } from 'node:timers/promises';
import { WebSocket } from 'ws';
import { buildApp } from '../src/app.js';
import type { Principal, TrustStore } from '../src/store.js';
import { noTrust } from './trust_fixture.js';

const opaque = (n: number) => Buffer.alloc(32, n).toString('base64url');
const phone = { profileId: randomUUID(), deviceId: randomUUID(), sessionId: randomUUID() };
const mac = { ...phone, deviceId: randomUUID(), sessionId: randomUUID() };
const foreign = { profileId: randomUUID(), deviceId: randomUUID(), sessionId: randomUUID() };
const sessions = new Map([phone, mac, foreign].map((p, i) => [opaque(i + 1), p]));
const bearer = (n: number) => ({ authorization: 'Bearer ' + opaque(n) });
const target = { deviceId: mac.deviceId, publicKey: opaque(4) };
const refreshToken = opaque(5);
const grant = { ...phone, sessionId: randomUUID(), token: opaque(6), refreshToken: opaque(7),
  expiresAt: new Date(Date.now() + 3600000).toISOString() };
const rotate = '/v1/session/rotate';
const renew = '/v1/session/refresh-token';
const account = '/v1/trust/account';
const accountHeader = { 'x-denoti-account-sync': 'v1' };

async function suite(t: TestContext, roster?: TrustStore['trustDevices']) {
  const trusted = new Set<Principal>([phone, foreign]);
  const supportsRules = new Set<string>();
  const renewed: Principal = { ...phone, sessionId: grant.sessionId };
  const calls: string[] = [];
  let rotated = false;
  const store: TrustStore = {
    ...noTrust,
    async authenticate(token) {
      if (rotated && token === grant.token) return renewed;
      if (rotated && token === opaque(1)) return null;
      return sessions.get(token) ?? null;
    },
    async active() { return true; },
    async trusted(p) { return trusted.has(p); },
    async providers() { return []; },
    async devices() { return []; },
    async signIn() { throw new Error('No test provider'); },
    async link() { return false; },
    async revoke() {},
    async trustDevices(p, appRules) {
      if (roster) return roster(p, appRules);
      if (appRules) supportsRules.add(p.deviceId);
      else supportsRules.delete(p.deviceId);
      return p.profileId !== phone.profileId ? [] : [
        { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: trusted.has(mac),
          appRules: supportsRules.has(mac.deviceId) },
      ];
    },
    async enroll(p, key, mode) {
      calls.push('enroll');
      if (p !== mac || key !== target.publicKey) return false;
      if (mode === 'account') trusted.add(p);
      return true;
    },
    async approve(p, id, key) {
      calls.push('approve');
      if (p !== phone || id !== mac.deviceId || key !== target.publicKey) return false;
      trusted.add(mac);
      return true;
    },
    async renew(p) {
      calls.push('renew');
      return p === phone ? refreshToken : null;
    },
    async rotate(value) {
      calls.push('rotate');
      if (value === opaque(8)) throw new Error('Sensitive error ' + value);
      if (value !== refreshToken || rotated) return null;
      rotated = true;
      trusted.delete(phone);
      trusted.add(renewed);
      return grant;
    },
    async revokeDevice(p, id) {
      calls.push('revoke');
      return p === phone && id === mac.deviceId;
    },
    async deleteProfile(p) {
      calls.push('delete');
      return p === phone || p === renewed;
    },
  };
  const app = await buildApp(store);
  const sockets = new Set<WebSocket>();
  t.after(async () => {
    for (const ws of sockets) ws.terminate();
    // Injected streams have no TCP peer to finish a closing handshake.
    for (const ws of app.websocketServer.clients) ws.terminate();
    await app.close();
  });
  async function queued(n: number, events?: string, path = '/v2/sync') {
    await app.ready();
    const frames: unknown[] = [];
    const ws = await app.injectWS(path, {
      headers: { ...bearer(n), ...(events && { 'x-denoti-roster-events': events }) },
      socket: { remoteAddress: '127.0.0.1' } as Socket,
    }, {
      onInit(socket) {
        socket.on('message', bytes => frames.push(JSON.parse(bytes.toString())));
      },
    });
    sockets.add(ws);
    return { ws, frames };
  }
  function socket(base: string, account: number) {
    const ws = new WebSocket(base.replace('http:', 'ws:') + '/v1/sync', { headers: bearer(account) });
    sockets.add(ws);
    return ws;
  }
  const post = (url: string, payload?: object, headers: Record<string, string> = bearer(1)) =>
    app.inject({ method: 'POST', url, payload, headers });
  const del = (url: string, headers: Record<string, string> = bearer(1)) =>
    app.inject({ method: 'DELETE', url, headers });
  return { app, calls, post, del, socket, queued, store };
}

const rosterFrames = (frames: unknown[]) =>
  frames.filter(frame => (frame as { type: string }).type === 'roster');
const hint = (revision: number) => ({ type: 'roster', revision });

test('a lone v2 subscriber discovers the first account peer and its changed capabilities once',
  { timeout: 5000 }, async t => {
    const { app, queued, post, del } = await suite(t);
    const watcher = await queued(1, 'v1');
    const outside = await queued(3, 'v1');
    await setImmediate();
    assert.deepEqual(watcher.frames, [
      { type: 'ready', deviceId: phone.deviceId, onlineDeviceIds: [], rosterRevision: 0 },
    ]);
    const enroll = (key: string) => post(account, { publicKey: key }, bearer(2));
    assert.equal((await enroll(opaque(8))).statusCode, 409);
    assert.equal((await enroll(target.publicKey)).statusCode, 204);
    assert.equal((await enroll(target.publicKey)).statusCode, 204);
    await setImmediate();
    assert.deepEqual(rosterFrames(watcher.frames), [hint(1)]);
    const other = await queued(2, 'v1');
    const advertise = async (categories: string, folders = true) => {
      const headers = {
        ...bearer(2), ...accountHeader, 'x-denoti-categories': categories,
        ...(folders && { 'x-denoti-note-folders': 'v1', 'x-denoti-note-sort': 'v1' }),
      };
      const res = await app.inject({ url: '/v1/trust', headers });
      assert.equal(res.statusCode, 200);
      assert.ok(!('appRulesChanged' in res.json().devices[0]));
      await setImmediate();
    };
    await advertise('v1');
    await advertise('v1');
    assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
    const token = 'v1.' + 'a'.repeat(32);
    await advertise(token);
    await advertise(token, false);
    await advertise(token, false);
    assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2), hint(3), hint(4)]);
    assert.deepEqual(rosterFrames(other.frames), []);
    assert.equal((await del('/v1/trust/' + mac.deviceId)).statusCode, 204);
    await setImmediate();
    assert.notEqual(other.ws.readyState, WebSocket.OPEN);
    assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2), hint(3), hint(4), hint(5)]);
    assert.deepEqual(rosterFrames(outside.frames), []);
  });

test('manual enrollment, approval and logout yield hints only on a negotiated v2 connection',
  { timeout: 5000 }, async t => {
    const { queued, post, del } = await suite(t);
    const watcher = await queued(1, 'v1');
    assert.equal((await post('/v1/trust', { publicKey: target.publicKey }, bearer(2))).statusCode, 204);
    assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
    await setImmediate();
    assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
    const legacy = await queued(2);
    await setImmediate();
    assert.deepEqual(legacy.frames[0], { type: 'ready', deviceId: mac.deviceId, onlineDeviceIds: [phone.deviceId] });
    assert.equal((await del('/v1/session', bearer(2))).statusCode, 204);
    await setImmediate();
    assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2), hint(3)]);
    assert.deepEqual(rosterFrames(legacy.frames), []);
    for (const [path, version] of [['/v1/sync', 'v1'], ['/v2/sync', 'future'], ['/v2/sync', undefined]] as const) {
      const peer = await queued(1, version, path);
      assert.equal((await del('/v1/session', bearer(2))).statusCode, 204);
      await setImmediate();
      assert.deepEqual(peer.frames, [{ type: 'ready', deviceId: phone.deviceId, onlineDeviceIds: [] }]);
    }
  });

test('logout closes a concurrently rotated device before a pending queue read can deliver',
  { timeout: 5000 }, async t => {
    const { store, post, del, queued } = await suite(t);
    assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
    const peer = await queued(2);
    const unrelated = await queued(3);
    const gate = new EventEmitter();
    const started = once(gate, 'logout');
    store.revoke = async auth => {
      gate.emit('logout', auth);
      await once(gate, 'commit');
    };
    const logout = Promise.resolve(del('/v1/session'));
    assert.deepEqual(await started, [phone]);
    assert.equal((await post(rotate, { refreshToken }, {})).statusCode, 200);
    const reading = once(gate, 'read');
    store.pendingSenders = async () => [mac.deviceId];
    store.nextChange = async () => {
      gate.emit('read');
      await once(gate, 'release');
      return { operationId: randomUUID(), ciphertext: Buffer.alloc(48, 1) };
    };
    const renewed = await queued(6);
    await reading;
    gate.emit('commit');
    assert.equal((await logout).statusCode, 204);
    gate.emit('release');
    await setImmediate();
    assert.deepEqual(renewed.frames, [
      { type: 'ready', deviceId: phone.deviceId, onlineDeviceIds: [mac.deviceId] },
    ]);
    assert.notEqual(renewed.ws.readyState, WebSocket.OPEN);
    assert.deepEqual(peer.frames.at(-1), { type: 'presence', deviceId: phone.deviceId, online: false });
    assert.equal(peer.ws.readyState, WebSocket.OPEN);
    assert.equal(unrelated.ws.readyState, WebSocket.OPEN);
  });

test('ACK remains recoverable after sender rotation until the new socket settles it',
  { timeout: 5000 }, async t => {
    const { store, post, queued } = await suite(t);
    assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
    const operationId = randomUUID();
    const ciphertext = Buffer.alloc(48, 1);
    const ack = Buffer.alloc(28, 2);
    let receipt: Buffer | undefined;
    store.pendingSenders = async auth => auth === mac ? [phone.deviceId] : [];
    store.nextChange = async () => receipt ? null : { operationId, ciphertext };
    store.acknowledge = async (auth, from, id, bytes) => {
      if (auth !== mac || from !== phone.deviceId || id !== operationId) return false;
      receipt = bytes;
      return true;
    };
    store.enqueue = async (auth, to, id, bytes) =>
      auth.sessionId === grant.sessionId && to === mac.deviceId && id === operationId &&
      bytes.equals(ciphertext) && receipt ? { type: 'ack', ciphertext: receipt } : null;
    store.settle = async (auth, to, id) => {
      if (auth.sessionId !== grant.sessionId || to !== mac.deviceId || id !== operationId) return false;
      receipt = undefined;
      return true;
    };

    const old = await queued(1);
    const recipient = await queued(2);
    assert.equal((await post(rotate, { refreshToken }, {})).statusCode, 200);
    await setImmediate();
    assert.notEqual(old.ws.readyState, WebSocket.OPEN);
    assert.equal(recipient.ws.readyState, WebSocket.OPEN);
    assert.deepEqual(recipient.frames[1], {
      type: 'change', from: phone.deviceId, operationId, ciphertext: ciphertext.toString('base64'),
    });
    recipient.ws.send(JSON.stringify({
      type: 'ack', to: phone.deviceId, operationId, ciphertext: ack.toString('base64'),
    }));
    await setImmediate();
    assert.deepEqual(receipt, ack);
    await assert.rejects(queued(1), /Unexpected server response: 401/);
    const sender = await queued(6);
    const route = { to: mac.deviceId, operationId };
    sender.ws.send(JSON.stringify({ type: 'change', ...route, ciphertext: ciphertext.toString('base64') }));
    await setImmediate();
    assert.deepEqual(sender.frames.at(-1), {
      type: 'ack', from: mac.deviceId, operationId, ciphertext: ack.toString('base64'),
    });
    assert.deepEqual(receipt, ack);
    sender.ws.send(JSON.stringify({ type: 'settled', ...route, confirm: true }));
    await setImmediate();
    assert.deepEqual(sender.frames.at(-1), { type: 'cleared', deviceId: mac.deviceId, operationId });
    assert.equal(receipt, undefined);
  });

test('trust routes require native bearer requests and reject unrecognized request data', async t => {
  const { app, post, del, calls } = await suite(t);
  const path = '/v1/trust/' + mac.deviceId;
  for (const [headers, expected] of [
    [{}, 401], [bearer(9), 401], [{ ...bearer(1), origin: 'https://site.invalid' }, 403],
    [{ ...bearer(1), 'sec-fetch-site': 'same-origin' }, 403],
  ] as const) {
    assert.equal((await app.inject({ url: '/v1/trust', headers })).statusCode, expected);
    assert.equal((await post('/v1/trust', { publicKey: target.publicKey }, headers)).statusCode, expected);
    assert.equal((await post(account, { publicKey: target.publicKey }, headers)).statusCode, expected);
    assert.equal((await post('/v1/trust/approve', target, headers)).statusCode, expected);
    assert.equal((await post(renew, undefined, headers)).statusCode, expected);
    assert.equal((await del(path, headers)).statusCode, expected);
    assert.equal((await del('/v1/me', headers)).statusCode, expected);
  }
  for (const payload of [
    {}, [], { publicKey: opaque(0) }, { publicKey: 'Z'.repeat(43) }, { publicKey: null },
    { publicKey: target.publicKey, seed: 'private' }, { publicKey: 'too short' },
  ]) {
    assert.equal((await post('/v1/trust', payload)).statusCode, 400);
    assert.equal((await post(account, payload)).statusCode, 400);
  }
  assert.equal((await post(account, target, bearer(2))).statusCode, 400);
  assert.equal((await post(account, { publicKey: target.publicKey, profileId: phone.profileId })).statusCode, 400);
  assert.equal((await post(account + '?mode=account', { publicKey: target.publicKey })).statusCode, 400);
  for (const payload of [
    { ...target, code: 'private' }, { ...target, deviceId: 'bad' },
    { ...target, deviceId: phone.deviceId }, { ...target, publicKey: opaque(0) },
  ]) {
    assert.equal((await post('/v1/trust/approve', payload)).statusCode, 400);
  }
  assert.equal((await post(renew, { anything: true })).statusCode, 400);
  assert.equal((await del('/v1/trust/' + phone.deviceId)).statusCode, 400);
  assert.equal((await del('/v1/trust/invalid')).statusCode, 400);
  assert.equal((await del('/v1/me?token=secret')).statusCode, 400);
  assert.equal((await app.inject({ url: '/v1/me', method: 'DELETE', headers: bearer(1),
    payload: { secret: 'private' } })).statusCode, 400);
  assert.deepEqual(calls, []);
});

test('account enrollment authorizes the signed-in device and preserves legacy response shapes', async t => {
  const { app, post } = await suite(t);
  const roster = async (n: number, headers: Record<string, string>) => {
    const response = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(response.statusCode, 200);
    return response.json().devices;
  };
  const enabled = { ...accountHeader, 'x-denoti-sync-features': 'app-rules-v1' };
  const body = { publicKey: target.publicKey };
  const entry = { id: mac.deviceId, platform: 'macos', ...body, trusted: true };
  assert.equal((await post(account, body, bearer(3))).statusCode, 409);
  assert.equal((await post(account, { publicKey: opaque(9) }, bearer(2))).statusCode, 409);
  assert.deepEqual(await roster(2, enabled), [{ ...entry, trusted: false, accountSync: false, appRules: true }]);
  assert.equal((await app.inject({ url: '/v2/sync', headers: bearer(2) })).statusCode, 403);
  for (let i = 0; i < 2; i++) {
    const response = await post(account, body, bearer(2));
    assert.equal(response.statusCode, 204);
    assert.equal(response.body, '');
    assert.equal(response.headers['cache-control'], 'no-store');
  }
  assert.equal((await app.inject({ url: '/v2/sync', headers: bearer(2) })).statusCode, 426);
  assert.deepEqual(await roster(1, enabled), [{ ...entry, accountSync: true, appRules: true }]);
  assert.deepEqual(await roster(1, accountHeader), [{ ...entry, accountSync: true }]);
  assert.deepEqual(await roster(3, enabled), []);
  assert.deepEqual(await roster(1, { 'x-denoti-account-sync': 'v2' }), [entry]);
  assert.deepEqual(await roster(1, { 'x-denoti-sync-features': 'app-rules-v1' }), [{ ...entry, appRules: true }]);
  assert.deepEqual(await roster(2, {}), [entry]);
  assert.deepEqual(await roster(1, enabled), [{ ...entry, accountSync: false, appRules: false }]);
  assert.deepEqual(await roster(2, enabled), [{ ...entry, accountSync: true, appRules: true }]);
});

test('a pending or legacy device cannot be opted in by a different device', async t => {
  const { app, post } = await suite(t);
  const supported = async (n: number) => {
    const response = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...accountHeader } });
    return response.json().devices[0].accountSync;
  };
  assert.equal(await supported(2), false);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.equal(await supported(1), false);
  assert.equal((await post(account, { publicKey: target.publicKey }, bearer(1))).statusCode, 409);
  assert.equal(await supported(1), false);
  assert.equal(await supported(2), true);
  assert.equal(await supported(1), true);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.equal(await supported(1), false);
  assert.equal(await supported(2), true);
});

test('app rule support is negotiated independently for each requesting device', async t => {
  const { app } = await suite(t);
  const roster = async (account: number, features?: string) => {
    const headers = { ...bearer(account), ...(features && { 'X-Denoti-Sync-Features': features }) };
    const result = await app.inject({ url: '/v1/trust', headers });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const legacy = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: false };
  const feature = 'app-rules-v1';
  assert.deepEqual(await roster(1, feature), [{ ...legacy, appRules: false }]);
  assert.deepEqual(await roster(2, feature), [{ ...legacy, appRules: true }]);
  assert.deepEqual(await roster(1), [legacy]);
  assert.deepEqual(await roster(1, feature), [{ ...legacy, appRules: true }]);
  assert.deepEqual(await roster(3, feature), []);
  assert.deepEqual(await roster(2, 'app-rules-v1,other'), [legacy]);
  assert.deepEqual(await roster(1, feature), [{ ...legacy, appRules: false }]);
  await roster(2, feature);
  assert.deepEqual(await roster(2), [legacy]);
  assert.deepEqual(await roster(1, feature), [{ ...legacy, appRules: false }]);
});

test('area entry support requires a trusted advertisement and keeps older rosters unchanged', async t => {
  const { app, post } = await suite(t);
  const legacy = { ...accountHeader, 'x-denoti-sync-features': 'app-rules-v1' };
  const current = { ...legacy, 'x-denoti-area-entries': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey,
    trusted: true, accountSync: true, appRules: true };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.equal((await roster(2))[0].areaEntries, false);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.equal((await roster(1))[0].areaEntries, false);
  assert.deepEqual(await roster(2), [{ ...entry, areaEntries: true }]);
  assert.deepEqual(await roster(1, legacy), [entry]);
  assert.deepEqual(await roster(1), [{ ...entry, areaEntries: true }]);
  assert.deepEqual(await roster(3), []);
  for (const older of [legacy, { ...legacy, 'x-denoti-area-entries': 'v2' }]) {
    assert.deepEqual(await roster(2, older), [entry]);
    assert.deepEqual(await roster(1), [{ ...entry, areaEntries: false }]);
    assert.deepEqual(await roster(2), [{ ...entry, areaEntries: true }]);
  }
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.equal((await roster(1))[0].areaEntries, false);
  assert.equal((await roster(2))[0].areaEntries, true);
  assert.equal((await roster(1))[0].areaEntries, true);
});

test('goal sync needs both advertisements from each trusted device without changing older responses', async t => {
  const { app, post } = await suite(t);
  const areas = { 'x-denoti-area-entries': 'v1' };
  const goals = { 'x-denoti-goals': 'v1' };
  const current = { ...areas, ...goals };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const supported = { ...entry, areaEntries: true, goals: true };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.deepEqual(await roster(2), [{ ...entry, trusted: false, areaEntries: false, goals: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [{ ...entry, areaEntries: false, goals: false }]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1, areas), [{ ...entry, areaEntries: true }]);
  assert.deepEqual(await roster(1, goals), [entry]);
  assert.deepEqual(await roster(1), [supported]);
  assert.deepEqual(await roster(3), []);
  for (const older of [areas, { ...areas, 'x-denoti-goals': 'v2' }]) {
    assert.deepEqual(await roster(2, older), [{ ...entry, areaEntries: true }]);
    assert.deepEqual(await roster(1), [{ ...entry, areaEntries: true, goals: false }]);
    assert.deepEqual(await roster(2), [supported]);
  }
  assert.deepEqual(await roster(2, goals), [entry]);
  assert.deepEqual(await roster(1), [{ ...entry, areaEntries: false, goals: false }]);
  assert.deepEqual(await roster(2), [supported]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [{ ...entry, areaEntries: false, goals: false }]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1), [supported]);
});

test('reminders require a trusted advertisement with both area and goal support', async t => {
  const { app, post } = await suite(t);
  const areas = { 'x-denoti-area-entries': 'v1' };
  const goals = { ...areas, 'x-denoti-goals': 'v1' };
  const reminders = { 'x-denoti-reminders': 'v1' };
  const current = { ...goals, ...reminders };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const existing = { ...entry, areaEntries: true, goals: true };
  const supported = { ...existing, reminders: true };
  const disabled = { ...entry, areaEntries: false, goals: false, reminders: false };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1, goals), [existing]);
  assert.deepEqual(await roster(1), [supported]);
  assert.deepEqual(await roster(3), []);
  for (const older of [goals, { ...goals, 'x-denoti-reminders': 'v2' }]) {
    assert.deepEqual(await roster(2, older), [existing]);
    assert.deepEqual(await roster(1), [{ ...existing, reminders: false }]);
    assert.deepEqual(await roster(2), [supported]);
  }
  assert.deepEqual(await roster(2, { ...areas, ...reminders }), [{ ...entry, areaEntries: true }]);
  assert.deepEqual(await roster(1), [{ ...disabled, areaEntries: true }]);
  assert.deepEqual(await roster(2, { ...reminders, 'x-denoti-goals': 'v1' }), [entry]);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1), [supported]);
});

test('alarm sync requires the complete trusted advertisement and preserves reminder-only clients', async t => {
  const { app, post } = await suite(t);
  const areas = { 'x-denoti-area-entries': 'v1' };
  const goals = { ...areas, 'x-denoti-goals': 'v1' };
  const reminders = { ...goals, 'x-denoti-reminders': 'v1' };
  const current = { ...reminders, 'x-denoti-alarms': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const existing = { ...entry, areaEntries: true, goals: true, reminders: true };
  const supported = { ...existing, alarms: true };
  const disabled = { ...entry, areaEntries: false, goals: false, reminders: false, alarms: false };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1, reminders), [existing]);
  assert.deepEqual(await roster(1), [supported]);
  assert.deepEqual(await roster(3), []);
  for (const older of [reminders, { ...current, 'x-denoti-alarms': 'v2' }]) {
    assert.deepEqual(await roster(2, older), [existing]);
    assert.deepEqual(await roster(1), [{ ...existing, alarms: false }]);
    assert.deepEqual(await roster(2), [supported]);
  }
  assert.deepEqual(await roster(2, { ...goals, 'x-denoti-alarms': 'v1' }),
    [{ ...entry, areaEntries: true, goals: true }]);
  assert.deepEqual(await roster(1), [{ ...disabled, areaEntries: true, goals: true }]);
  assert.deepEqual(await roster(2, { ...current, 'x-denoti-goals': 'v2' }), [{ ...entry, areaEntries: true }]);
  assert.deepEqual(await roster(1), [{ ...disabled, areaEntries: true }]);
  assert.deepEqual(await roster(2, { ...current, 'x-denoti-area-entries': 'v2' }), [entry]);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1), [supported]);
});

test('counter settings and alarms negotiate independently without revealing private settings', async t => {
  const { app, post } = await suite(t);
  const goals = { 'x-denoti-area-entries': 'v1', 'x-denoti-goals': 'v1' };
  const reminders = { ...goals, 'x-denoti-reminders': 'v1' };
  const alarms = { ...reminders, 'x-denoti-alarms': 'v1' };
  const counter = { ...reminders, 'x-denoti-counter': 'v1' };
  const current = { ...alarms, ...counter };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const existing = { ...entry, areaEntries: true, goals: true, reminders: true };
  const supported = { ...existing, alarms: true, counter: true };
  const disabled = { ...entry, areaEntries: false, goals: false, reminders: false, alarms: false, counter: false };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2, counter), [{ ...existing, counter: true }]);
  assert.deepEqual(await roster(1), [{ ...supported, alarms: false }]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1, reminders), [existing]);
  assert.deepEqual(await roster(1, alarms), [{ ...existing, alarms: true }]);
  assert.deepEqual(await roster(1, counter), [{ ...existing, counter: true }]);
  assert.deepEqual(await roster(1), [supported]);
  assert.deepEqual(await roster(3), []);
  for (const older of [alarms, { ...current, 'x-denoti-counter': 'v2' }]) {
    assert.deepEqual(await roster(2, older), [{ ...existing, alarms: true }]);
    assert.deepEqual(await roster(1), [{ ...supported, counter: false }]);
    assert.deepEqual(await roster(2), [supported]);
  }
  assert.deepEqual(await roster(2, { ...goals, 'x-denoti-counter': 'v1' }),
    [{ ...entry, areaEntries: true, goals: true }]);
  assert.deepEqual(await roster(1), [{ ...disabled, areaEntries: true, goals: true }]);
  assert.deepEqual(await roster(2), [supported]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [disabled]);
});

test('relationship support requires the counter chain and preserves the +74 roster on downgrade', async t => {
  const { app, post } = await suite(t);
  const reminders = { 'x-denoti-area-entries': 'v1', 'x-denoti-goals': 'v1', 'x-denoti-reminders': 'v1' };
  const counter = { ...reminders, 'x-denoti-counter': 'v1' };
  const legacy = { ...counter, 'x-denoti-alarms': 'v1' };
  const current = { ...counter, 'x-denoti-relationships': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const existing = { ...entry, areaEntries: true, goals: true, reminders: true };
  const supported = { ...existing, counter: true, relationships: true };
  const disabled = { ...entry, areaEntries: false, goals: false, reminders: false, counter: false, relationships: false };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [supported]);
  assert.deepEqual(await roster(1, legacy), [{ ...existing, alarms: false, counter: true }]);
  assert.deepEqual(await roster(1), [supported]);
  const all = { ...legacy, ...current };
  assert.deepEqual(await roster(2, all), [{ ...supported, alarms: true }]);
  assert.deepEqual(await roster(1, all), [{ ...supported, alarms: true }]);
  assert.deepEqual(await roster(3), []);
  for (const old of [legacy, { ...legacy, 'x-denoti-relationships': 'v2' }]) {
    assert.deepEqual(await roster(2, old), [{ ...existing, alarms: true, counter: true }]);
    assert.deepEqual(await roster(1), [{ ...supported, relationships: false }]);
    assert.deepEqual(await roster(2), [supported]);
  }
  assert.deepEqual(await roster(2, { ...reminders, 'x-denoti-relationships': 'v1' }), [existing]);
  assert.deepEqual(await roster(1), [{ ...existing, counter: false, relationships: false }]);
  assert.deepEqual(await roster(2, { ...current, 'x-denoti-reminders': 'v2' }),
    [{ ...entry, areaEntries: true, goals: true }]);
  assert.deepEqual(await roster(1), [{ ...disabled, areaEntries: true, goals: true }]);
  assert.deepEqual(await roster(2), [supported]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [disabled]);
});

test('attachment opt-in is independent, trusted, revocable and invisible to +75 clients', async t => {
  const { app, post } = await suite(t);
  const optedIn = { 'x-denoti-attachments': 'v1' };
  const legacy = {
    'x-denoti-area-entries': 'v1', 'x-denoti-goals': 'v1', 'x-denoti-reminders': 'v1',
    'x-denoti-alarms': 'v1', 'x-denoti-counter': 'v1', 'x-denoti-relationships': 'v1',
  };
  const roster = async (n: number, headers: Record<string, string> = optedIn) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const enabled = { ...entry, attachments: true };
  const disabled = { ...entry, attachments: false };
  const compatible = { ...entry, areaEntries: true, goals: true, reminders: true,
    alarms: true, counter: true, relationships: true };
  assert.equal((await app.inject({ url: '/v1/trust', headers: optedIn })).statusCode, 401);
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [enabled]);
  assert.deepEqual(await roster(1), [enabled]);
  assert.deepEqual(await roster(3), []);
  assert.deepEqual(await roster(2, { ...legacy, ...optedIn }), [{ ...compatible, attachments: true }]);
  assert.deepEqual(await roster(1, legacy), [compatible]);
  assert.deepEqual(await roster(2, legacy), [compatible]);
  assert.deepEqual(await roster(1, { ...legacy, ...optedIn }), [{ ...compatible, attachments: false }]);
  const disabledHeaders: Record<string, string>[] = [{}, { 'x-denoti-attachments': 'v2' }];
  for (const off of disabledHeaders) {
    assert.deepEqual(await roster(2), [enabled]);
    assert.deepEqual(await roster(2, off), [entry]);
    assert.deepEqual(await roster(1), [disabled]);
  }
  assert.deepEqual(await roster(2), [enabled]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [disabled]);
});

test('preference support is independent, trusted and invisible to +76 clients', async t => {
  const { app, post } = await suite(t);
  const preferences = { 'x-denoti-preferences': 'v1' };
  const attachments = { 'x-denoti-attachments': 'v1' };
  const both = { ...attachments, ...preferences };
  const roster = async (n: number, headers: Record<string, string> = preferences) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const enabled = { ...entry, preferences: true };
  const disabled = { ...entry, preferences: false };
  assert.equal((await app.inject({ url: '/v1/trust', headers: preferences })).statusCode, 401);
  const invalid = await post('/v1/trust', {
    publicKey: target.publicKey, preferences: { theme: 'dark', language: 'uk' },
  }, bearer(2));
  assert.equal(invalid.statusCode, 400);
  assert.deepEqual(invalid.json(), { error: 'bad_request' });
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [enabled]);
  assert.deepEqual(await roster(1, both), [{ ...enabled, attachments: false }]);
  assert.deepEqual(await roster(3), []);
  assert.deepEqual(await roster(2, both), [{ ...enabled, attachments: true }]);
  assert.deepEqual(await roster(1, attachments), [{ ...entry, attachments: true }]);
  assert.deepEqual(await roster(1, {}), [entry]);
  assert.deepEqual(await roster(1), [enabled]);
  for (const legacy of [attachments, { ...attachments, 'x-denoti-preferences': 'v2' }]) {
    assert.deepEqual(await roster(2, legacy), [{ ...entry, attachments: true }]);
    assert.deepEqual(await roster(1, both), [{ ...disabled, attachments: true }]);
    assert.deepEqual(await roster(2), [enabled]);
  }
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [enabled]);
  assert.deepEqual(await roster(1), [enabled]);
});

test('holiday support extends base preferences only for trusted peers on the same profile and key', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: false };
  const { app, post } = await suite(t, async () => [{ ...peer, appRules: false }]);
  const base = { 'x-denoti-preferences': 'v1' };
  const extension = { 'x-denoti-holiday-preferences': 'v1' };
  const updated = { ...base, ...extension };
  const roster = async (n: number, headers: Record<string, string> = updated) => {
    const response = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(response.statusCode, 200);
    return response.json().devices;
  };
  const unavailable = () => [{ ...peer, preferences: false, holidayPreferences: false }];
  const standard = () => [{ ...peer, preferences: true, holidayPreferences: false }];
  const supported = () => [{ ...peer, preferences: true, holidayPreferences: true }];
  assert.equal((await app.inject({ url: '/v1/trust', headers: updated })).statusCode, 401);
  const invalid = await post('/v1/trust', {
    publicKey: target.publicKey, holidayPreferences: { enabled: true, region: 'UA' },
  }, bearer(2));
  assert.equal(invalid.statusCode, 400);
  assert.deepEqual(invalid.json(), { error: 'bad_request' });
  assert.deepEqual(await roster(2), unavailable());
  peer.trusted = true;
  assert.deepEqual(await roster(1), unavailable());
  assert.deepEqual(await roster(2), supported());
  assert.deepEqual(await roster(1), supported());
  assert.deepEqual(await roster(1, base), [{ ...peer, preferences: true }]);
  assert.deepEqual(await roster(1, {}), [peer]);
  assert.deepEqual(await roster(3), unavailable());
  peer.publicKey = opaque(9);
  assert.deepEqual(await roster(1), unavailable());
  peer.publicKey = target.publicKey;
  assert.deepEqual(await roster(1), supported());
  for (const value of ['', 'v2', 'V1', 'v1, v1']) {
    assert.deepEqual(await roster(2, { ...base, 'x-denoti-holiday-preferences': value }), [{ ...peer, preferences: true }]);
    assert.deepEqual(await roster(1), standard());
    assert.deepEqual(await roster(2), supported());
    assert.deepEqual(await roster(2, { ...extension, 'x-denoti-preferences': value }), [peer]);
    assert.deepEqual(await roster(1), unavailable());
    assert.deepEqual(await roster(2), supported());
  }
  assert.deepEqual(await roster(2, base), [{ ...peer, preferences: true }]);
  assert.deepEqual(await roster(1), standard());
  assert.deepEqual(await roster(2, extension), [peer]);
  assert.deepEqual(await roster(1), unavailable());
  assert.deepEqual(await roster(2), supported());
  peer.trusted = false;
  assert.deepEqual(await roster(1), unavailable());
  assert.deepEqual(await roster(2), unavailable());
  peer.trusted = true;
  assert.deepEqual(await roster(1), unavailable());
  assert.deepEqual(await roster(2), supported());
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1), unavailable());
  assert.deepEqual(await roster(2), supported());
});

test('restoring trust requires new advertisements before peers can use previous capabilities', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true };
  const owner = { id: phone.deviceId, platform: 'ios' as const, publicKey: opaque(8), trusted: true };
  const { app, queued } = await suite(t, async () => [owner, peer].map(d => ({ ...d, appRules: false })));
  const watcher = await queued(1, 'v1');
  const roster = async (n: number) => {
    const response = await app.inject({ url: '/v1/trust', headers: {
      ...bearer(n), 'x-denoti-preferences': 'v1', 'x-denoti-holiday-preferences': 'v1', 'x-denoti-stats-preferences': 'v1',
      'x-denoti-attachments': 'v1', 'x-denoti-note-folders': 'v1', 'x-denoti-categories': 'v1',
    } });
    assert.equal(response.statusCode, 200);
    await setImmediate();
    return response.json().devices[1];
  };
  const active = { ...peer, preferences: true, holidayPreferences: true, statsPreferences: true,
    attachments: true, noteFolders: true, categories: 'v1' };
  assert.deepEqual(await roster(2), active);
  assert.deepEqual(await roster(1), active);
  peer.trusted = false;
  await roster(2);
  peer.trusted = true;
  assert.deepEqual(await roster(1), { ...peer, preferences: false, holidayPreferences: false, statsPreferences: false,
    attachments: false, noteFolders: false });
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1)]);
  assert.deepEqual(await roster(2), active);
  assert.deepEqual(await roster(1), active);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
});

test('holiday preferences and note capabilities can be advertised and withdrawn independently', async t => {
  const { app, post } = await suite(t);
  const preferences = { 'x-denoti-preferences': 'v1', 'x-denoti-holiday-preferences': 'v1' };
  const notes = { 'x-denoti-note-folders': 'v1', 'x-denoti-note-sort': 'v1', 'x-denoti-note-folder-colors': 'v1' };
  const all = { ...preferences, ...notes };
  const roster = async (n: number, headers: Record<string, string>) => {
    const response = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(response.statusCode, 200);
    return response.json().devices;
  };
  const peer = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const themes = { preferences: true, holidayPreferences: true };
  const folders = { noteFolders: true, noteSort: true, noteFolderColors: true };
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(2, all), [{ ...peer, ...themes, ...folders }]);
  assert.deepEqual(await roster(1, all), [{ ...peer, ...themes, ...folders }]);
  assert.deepEqual(await roster(2, notes), [{ ...peer, ...folders }]);
  assert.deepEqual(await roster(1, all), [{ ...peer, ...folders, preferences: false, holidayPreferences: false }]);
  assert.deepEqual(await roster(2, preferences), [{ ...peer, ...themes }]);
  assert.deepEqual(await roster(1, all), [{ ...peer, ...themes, noteFolders: false, noteSort: false, noteFolderColors: false }]);
});

test('note folders require a compatible trusted peer and stay invisible to older rosters', async t => {
  const { app, post } = await suite(t);
  const folders = { 'x-denoti-note-folders': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = folders) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  assert.equal((await app.inject({ url: '/v1/trust', headers: folders })).statusCode, 401);
  assert.equal((await post('/v1/trust', { publicKey: target.publicKey, noteFolders: ['private'] }, bearer(2))).statusCode, 400);
  assert.deepEqual(await roster(2), [{ ...entry, trusted: false, noteFolders: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [{ ...entry, noteFolders: false }]);
  assert.deepEqual(await roster(2), [{ ...entry, noteFolders: true }]);
  assert.deepEqual(await roster(1), [{ ...entry, noteFolders: true }]);
  assert.deepEqual(await roster(1, {}), [entry]);
  assert.deepEqual(await roster(3), []);
  assert.deepEqual(await roster(2, { 'x-denoti-note-folders': 'v2' }), [entry]);
  assert.deepEqual(await roster(1), [{ ...entry, noteFolders: false }]);
});

test('note sorting needs both advertisements and never changes the folder-only roster', async t => {
  const { app, post } = await suite(t);
  const folders = { 'x-denoti-note-folders': 'v1' };
  const sort = { 'x-denoti-note-sort': 'v1' };
  const both = { ...folders, ...sort };
  const roster = async (n: number, headers: Record<string, string> = both) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const legacy = { ...entry, noteFolders: true };
  const enabled = { ...legacy, noteSort: true };
  assert.equal((await app.inject({ url: '/v1/trust', headers: both })).statusCode, 401);
  assert.equal((await post('/v1/trust', { publicKey: target.publicKey, noteSort: 'manual' }, bearer(2))).statusCode, 400);
  assert.deepEqual(await roster(2), [{ ...entry, trusted: false, noteFolders: false, noteSort: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [{ ...entry, noteFolders: false, noteSort: false }]);
  assert.deepEqual(await roster(2), [enabled]);
  assert.deepEqual(await roster(1), [enabled]);
  assert.deepEqual(await roster(1, folders), [legacy]);
  assert.deepEqual(await roster(1, sort), [entry]);
  assert.deepEqual(await roster(3), []);
  for (const headers of [folders, { ...folders, 'x-denoti-note-sort': 'v2' }]) {
    assert.deepEqual(await roster(2, headers), [legacy]);
    assert.deepEqual(await roster(1), [{ ...legacy, noteSort: false }]);
    assert.deepEqual(await roster(2), [enabled]);
  }
  assert.deepEqual(await roster(2, sort), [entry]);
  assert.deepEqual(await roster(1), [{ ...entry, noteFolders: false, noteSort: false }]);
});

test('folder colors require folders and remain independent of sorting on upgrades and downgrades', async t => {
  const { app, post } = await suite(t);
  const folders = { 'x-denoti-note-folders': 'v1' };
  const colors = { 'x-denoti-note-folder-colors': 'v1' };
  const previous = { ...folders, 'x-denoti-note-sort': 'v1' };
  const current = { ...previous, ...colors };
  const roster = async (n: number, headers: Record<string, string> = current) => {
    const result = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const entry = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true };
  const legacy = { ...entry, noteFolders: true, noteSort: true };
  const disabled = { ...entry, noteFolders: false, noteSort: false, noteFolderColors: false };
  assert.equal((await app.inject({ url: '/v1/trust', headers: current })).statusCode, 401);
  assert.equal((await post('/v1/trust', { publicKey: target.publicKey, color: 1 }, bearer(2))).statusCode, 400);
  assert.deepEqual(await roster(2), [{ ...disabled, trusted: false }]);
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.deepEqual(await roster(1), [disabled]);
  assert.deepEqual(await roster(2), [{ ...legacy, noteFolderColors: true }]);
  assert.deepEqual(await roster(1, previous), [legacy]);
  assert.deepEqual(await roster(1, folders), [{ ...entry, noteFolders: true }]);
  assert.deepEqual(await roster(1, colors), [entry]);
  assert.deepEqual(await roster(1), [{ ...legacy, noteFolderColors: true }]);
  assert.deepEqual(await roster(3), []);
  for (const headers of [previous, { ...previous, 'x-denoti-note-folder-colors': 'v2' }]) {
    assert.deepEqual(await roster(2, headers), [legacy]);
    assert.deepEqual(await roster(1), [{ ...legacy, noteFolderColors: false }]);
    assert.deepEqual(await roster(2, { ...folders, ...colors }), [{ ...entry, noteFolders: true, noteFolderColors: true }]);
    assert.deepEqual(await roster(1), [{ ...legacy, noteSort: false, noteFolderColors: true }]);
  }
  assert.deepEqual(await roster(2, colors), [entry]);
  assert.deepEqual(await roster(1), [disabled]);
});

test('category revisions are visible only to trusted clients for the same profile and exact key', async t => {
  const owner = { id: phone.deviceId, platform: 'ios' as const, publicKey: opaque(9), trusted: true };
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: false };
  const { app, post } = await suite(t, async p => [
    { ...owner, id: p.profileId === phone.profileId ? phone.deviceId : foreign.deviceId, appRules: false },
    { ...peer, appRules: false },
  ]);
  const roster = async (n: number, value?: string, extra: Record<string, string> = {}) => {
    const headers = { ...bearer(n), ...extra, ...(value !== undefined && { 'x-denoti-categories': value }) };
    const result = await app.inject({ url: '/v1/trust', headers });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  };
  const first = 'v1.0123456789abcdef0123456789abcdef';
  const next = 'v1.' + 'b'.repeat(32);
  const active = { ...owner, categories: 'v1' };
  assert.equal((await app.inject({ url: '/v1/trust', headers: { 'x-denoti-categories': first } })).statusCode, 401);
  const invalid = await post('/v1/trust', { publicKey: peer.publicKey, categories: ['notes'] }, bearer(2));
  assert.equal(invalid.statusCode, 400);
  assert.deepEqual(invalid.json(), { error: 'bad_request' });
  assert.deepEqual(await roster(1, 'v1'), [active, peer]);
  assert.deepEqual(await roster(2, first), [owner, peer]);
  peer.trusted = true;
  assert.deepEqual(await roster(1, 'v1'), [active, peer]);
  assert.deepEqual(await roster(2, first), [active, { ...peer, categories: first }]);
  assert.deepEqual(await roster(1, 'v1'), [active, { ...peer, categories: first }]);
  assert.deepEqual((await roster(3, 'v1'))[1], peer);
  peer.publicKey = opaque(10);
  assert.deepEqual((await roster(1, 'v1'))[1], peer);
  peer.publicKey = target.publicKey;
  assert.deepEqual(await roster(2, next), [active, { ...peer, categories: next }]);
  assert.deepEqual(await roster(1, 'v1'), [active, { ...peer, categories: next }]);
  const legacy = { 'x-denoti-preferences': 'v1' };
  assert.deepEqual(await roster(2, undefined, legacy), [
    { ...owner, preferences: false }, { ...peer, preferences: true },
  ]);
  assert.deepEqual(await roster(1, 'v1', legacy), [
    { ...active, preferences: true }, { ...peer, preferences: true },
  ]);
  for (const unsupported of [undefined, '', 'v2', 'V1', 'v1.', 'v1, v1', 'v1.notes', 'v1.' + 'a'.repeat(31),
    'v1.' + 'a'.repeat(33), 'v1.' + 'A'.repeat(32), 'v1.' + 'z'.repeat(32), 'v1x' + '0'.repeat(32)]) {
    assert.deepEqual(await roster(2, next), [active, { ...peer, categories: next }]);
    assert.deepEqual(await roster(2, unsupported), [owner, peer]);
    assert.deepEqual(await roster(1, 'v1'), [active, peer]);
  }
  assert.deepEqual(await roster(2, next), [active, { ...peer, categories: next }]);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  t.mock.timers.tick(30 * 24 * 60 * 60 * 1000 + 100);
  assert.deepEqual(await roster(1, 'v1'), [active, peer]);
  assert.deepEqual(await roster(2, 'v1'), [active, { ...peer, categories: 'v1' }]);
});

test('category markers require fresh advertisements after a restart or a +77 downgrade', async t => {
  const devices = [
    { id: phone.deviceId, platform: 'ios' as const, publicKey: opaque(9), trusted: true, appRules: true },
    { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true, appRules: true },
  ];
  const { app: first } = await suite(t, async () => devices);
  const legacy = {
    ...accountHeader, 'x-denoti-sync-features': 'app-rules-v1', 'x-denoti-area-entries': 'v1',
    'x-denoti-goals': 'v1', 'x-denoti-reminders': 'v1', 'x-denoti-alarms': 'v1',
    'x-denoti-counter': 'v1', 'x-denoti-relationships': 'v1', 'x-denoti-preferences': 'v1',
  };
  const roster = async (app: typeof first, n: number, marker?: string) => {
    const headers = { ...bearer(n), ...legacy, ...(marker && { 'x-denoti-categories': marker }) };
    const response = await app.inject({ url: '/v1/trust', headers });
    assert.equal(response.statusCode, 200);
    return response.json().devices;
  };
  const [owner, peer] = devices.map(device => ({
    ...device, accountSync: true, areaEntries: true, goals: true, reminders: true,
    alarms: true, counter: true, relationships: true, preferences: true,
  }));
  const active = { ...owner, categories: 'v1' };
  const old = 'v1.' + 'a'.repeat(32);
  const next = 'v1.' + 'b'.repeat(32);
  await roster(first, 2, old);
  assert.deepEqual(await roster(first, 1, 'v1'), [active, { ...peer, categories: old }]);
  await first.close();

  const { app } = await suite(t, async () => devices);
  const restarted = await roster(app, 1, 'v1');
  assert.deepEqual(restarted[0], active);
  assert.equal(Object.hasOwn(restarted[1], 'categories'), false);
  assert.deepEqual(await roster(app, 2, next), [active, { ...peer, categories: next }]);
  assert.deepEqual(await roster(app, 2), [owner, peer]);
  assert.deepEqual(await roster(app, 1, 'v1'), [active, peer]);
  assert.deepEqual(await roster(app, 2, next), [active, { ...peer, categories: next }]);
  assert.deepEqual(await roster(app, 1), [owner, peer]);
  assert.deepEqual(await roster(app, 1, 'v1'), [active, { ...peer, categories: next }]);
});

test('only the trusted owner can approve the exact key or manage the profile', async t => {
  const { app, post, del } = await suite(t);
  assert.equal((await post('/v1/trust', { publicKey: target.publicKey }, bearer(2))).statusCode, 204);
  assert.equal((await post('/v1/trust', { publicKey: opaque(9) }, bearer(2))).statusCode, 409);
  const roster = () => app.inject({ url: '/v1/trust', headers: bearer(1) });
  const pending = await roster();
  assert.equal(pending.headers['cache-control'], 'no-store');
  assert.deepEqual(pending.json(), { devices: [
    { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: false },
  ] });
  assert.deepEqual((await app.inject({ url: '/v1/trust', headers: bearer(3) })).json(), { devices: [] });
  assert.equal((await post('/v1/trust/approve', target, bearer(3))).statusCode, 409);
  assert.equal((await post('/v1/trust/approve', { ...target, publicKey: opaque(9) })).statusCode, 409);
  assert.equal((await post('/v1/trust/approve', { ...target, deviceId: phone.deviceId }, bearer(2))).statusCode, 409);
  assert.equal((await post(renew, undefined, bearer(2))).statusCode, 409);
  assert.equal((await del('/v1/trust/' + phone.deviceId, bearer(2))).statusCode, 403);
  assert.equal((await del('/v1/trust/' + mac.deviceId, bearer(3))).statusCode, 403);
  assert.equal((await del('/v1/me', bearer(2))).statusCode, 403);
  for (const url of ['/v1/devices', '/v1/sync']) {
    assert.equal((await app.inject({ url, headers: bearer(2) })).statusCode, 403);
  }
  assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
  assert.equal((await roster()).json().devices[0].trusted, true);
  assert.equal((await app.inject({ url: '/v1/devices', headers: bearer(2) })).statusCode, 200);
});

test('refresh credentials stay out of URLs, headers, cache and error details', async t => {
  const { post, calls } = await suite(t);
  assert.equal((await post(rotate, { refreshToken })).statusCode, 400);
  assert.equal((await post(rotate + '?token=secret', { refreshToken }, {})).statusCode, 400);
  assert.equal((await post(rotate, { refreshToken }, { origin: 'https://site.invalid' })).statusCode, 403);
  for (const payload of [{ refreshToken: 'bad' }, { refreshToken, token: opaque(8) }, {}]) {
    assert.equal((await post(rotate, payload, {})).statusCode, 400);
  }
  assert.deepEqual(calls, []);
  const initial = await post(renew);
  assert.equal(initial.headers['cache-control'], 'no-store');
  assert.deepEqual(initial.json(), { refreshToken });
  const success = await post(rotate, { refreshToken }, {});
  assert.equal(success.headers['cache-control'], 'no-store');
  assert.deepEqual(success.json(), grant);
  const replay = await post(rotate, { refreshToken }, {});
  assert.equal(replay.statusCode, 401);
  assert.deepEqual(replay.json(), { error: 'unauthorized' });
  const failure = await post(rotate, { refreshToken: opaque(8) }, {});
  assert.equal(failure.statusCode, 503);
  assert.deepEqual(failure.json(), { error: 'unavailable' });
});

test('pending relay upgrades fail and revocation, rotation and deletion close only affected sockets',
  { timeout: 10000 }, async t => {
    const { app, socket, post, del } = await suite(t);
    const base = await app.listen({ host: '127.0.0.1', port: 0 });
    await assert.rejects(once(socket(base, 2), 'open'), /response: 403/);
    assert.equal((await post('/v1/trust/approve', target)).statusCode, 204);
    const phoneWs = socket(base, 1);
    const macWs = socket(base, 2);
    const otherWs = socket(base, 3);
    await Promise.all([phoneWs, macWs, otherWs].map(ws => once(ws, 'open')));
    const macClosed = once(macWs, 'close');
    assert.equal((await del('/v1/trust/' + mac.deviceId)).statusCode, 204);
    assert.equal((await macClosed)[0], 1008);
    assert.equal(phoneWs.readyState, WebSocket.OPEN);
    const phoneClosed = once(phoneWs, 'close');
    assert.equal((await post(rotate, { refreshToken }, {})).statusCode, 200);
    assert.equal((await phoneClosed)[0], 1008);
    await assert.rejects(once(socket(base, 1), 'open'), /response: 401/);
    const replacement = socket(base, 6);
    await once(replacement, 'open');
    const closed = once(replacement, 'close');
    assert.equal((await del('/v1/me', bearer(6))).statusCode, 204);
    assert.equal((await closed)[0], 1008);
    assert.equal(otherWs.readyState, WebSocket.OPEN);
  });

test('screen time advertises only format support for the trusted key and wakes peers on change', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true };
  const { app, queued } = await suite(t, async () => [{ ...peer, appRules: false }]);
  const watcher = await queued(1, 'v1');
  const url = '/v1/trust';
  const header = 'x-denoti-screen-time';
  const roster = async (n: number, version = 'v1') => {
    const response = await app.inject({ url, headers: { ...bearer(n), ...(version && { [header]: version }) } });
    assert.equal(response.statusCode, 200);
    await setImmediate();
    return response.json().devices;
  };
  assert.equal((await app.inject({ url, headers: { [header]: 'v1' } })).statusCode, 401);
  assert.deepEqual(await roster(1), [{ ...peer, screenTime: false }]);
  assert.deepEqual(await roster(2), [{ ...peer, screenTime: true }]);
  assert.deepEqual(await roster(1, ''), [peer]);
  assert.deepEqual(await roster(1), [{ ...peer, screenTime: true }]);
  await roster(2);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1)]);
  assert.deepEqual(await roster(2, 'v2'), [peer]);
  assert.deepEqual(await roster(1), [{ ...peer, screenTime: false }]);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
  await roster(2);
  peer.publicKey = opaque(8);
  assert.deepEqual(await roster(1), [{ ...peer, screenTime: false }]);
  await roster(2);
  peer.trusted = false;
  assert.deepEqual(await roster(2), [{ ...peer, screenTime: false }]);
  peer.trusted = true;
  assert.deepEqual(await roster(1), [{ ...peer, screenTime: false }]);
  await roster(2);
  assert.deepEqual(await roster(2, ''), [peer]);
  assert.deepEqual(await roster(1), [{ ...peer, screenTime: false }]);
});

test('workout details require health support for the current trusted key and a compatible reader', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true };
  const { app } = await suite(t, async () => [{ ...peer, appRules: false }]);
  const health = { 'x-denoti-area-entries': 'v1', 'x-denoti-health-days': 'v1' };
  const sessions = { ...health, 'x-denoti-workout-sessions': 'v1' };
  const url = '/v1/trust';
  async function roster(n: number, headers: Record<string, string> = sessions) {
    const result = await app.inject({ url, headers: { ...bearer(n), ...headers } });
    assert.equal(result.statusCode, 200);
    return result.json().devices;
  }
  assert.equal((await app.inject({ url, headers: sessions })).statusCode, 401);
  const base = { ...peer, areaEntries: true, healthDays: true };
  assert.deepEqual(await roster(2, health), [base]);
  assert.deepEqual(await roster(1), [{ ...base, workoutSessions: false }]);
  assert.deepEqual(await roster(2), [{ ...base, workoutSessions: true }]);
  assert.deepEqual(await roster(1, health), [base]);
  assert.deepEqual(await roster(1), [{ ...base, workoutSessions: true }]);
  assert.deepEqual(await roster(2, { ...health, 'x-denoti-workout-sessions': 'v2' }), [base]);
  assert.deepEqual(await roster(1), [{ ...base, workoutSessions: false }]);
  assert.deepEqual(await roster(2, { 'x-denoti-workout-sessions': 'v1' }), [peer]);
  await roster(2);
  peer.publicKey = opaque(8);
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: false, healthDays: false, workoutSessions: false }]);
});

test('health discovery distinguishes an unknown format after restart from an explicit downgrade', async t => {
  const caller = { id: phone.deviceId, platform: 'ios', publicKey: opaque(7), trusted: true, appRules: false };
  const peer = { id: mac.deviceId, platform: 'macos', publicKey: target.publicKey, trusted: true, appRules: false };
  const open = () => suite(t, async () => [caller, peer]);
  const first = await open();
  const watcher = await first.queued(1, 'v1');
  let app = first.app;
  const url = '/v1/trust';
  const days = { 'x-denoti-area-entries': 'v1', 'x-denoti-health-days': 'v1' };
  const formats = { ...days, 'x-denoti-workout-sessions': 'v1' };
  const discovery = { ...formats, 'x-denoti-health-discovery': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = discovery) => {
    const res = await app.inject({ url, headers: { ...bearer(n), ...headers } });
    assert.equal(res.statusCode, 200);
    return res.json().devices[1];
  };
  assert.equal((await app.inject({ url, headers: discovery })).statusCode, 401);
  assert.equal((await roster(1)).healthSupportUntil, 0);
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  const day = 86_400_000;
  const earliest = (Math.floor(Date.now() / day) + 30) * day;
  await roster(2, formats);
  const supported = await roster(1);
  assert.equal(supported.healthDays, true);
  assert.equal(supported.workoutSessions, true);
  assert.ok(supported.healthSupportUntil >= earliest && supported.healthSupportUntil <= Date.now() + 30 * day);
  assert.equal(supported.healthSupportUntil % day, 0);
  assert.ok(!('healthSupportUntil' in await roster(1, formats)));
  assert.ok(!('healthSupportUntil' in await roster(1, { ...formats, 'x-denoti-health-discovery': 'v2' })));
  t.mock.timers.tick(day);
  await roster(2);
  assert.equal((await roster(1)).healthSupportUntil, supported.healthSupportUntil + day);
  await setImmediate();
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1)]);
  t.mock.timers.tick(30 * day + 1);
  assert.equal((await roster(1)).healthSupportUntil, 0);
  await roster(2);
  assert.ok((await roster(1)).healthSupportUntil > Date.now());
  await setImmediate();
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
  const restarted = await open();
  app = restarted.app;
  const subscriber = await restarted.queued(1, 'v1');
  assert.equal((await roster(1)).healthSupportUntil, 0);
  await roster(2, {});
  await roster(2, {});
  assert.ok(!('healthSupportUntil' in await roster(1)));
  await setImmediate();
  assert.deepEqual(rosterFrames(subscriber.frames), [hint(1)]);
  await roster(2, days);
  assert.equal((await roster(1)).workoutSessions, false);
  await roster(2, {});
  const old = await roster(1);
  assert.equal(old.healthDays, false);
  assert.ok(!('healthSupportUntil' in old));
  await roster(2);
  peer.publicKey = opaque(9);
  assert.equal((await roster(1)).healthSupportUntil, 0);
  peer.trusted = false;
  assert.ok(!('healthSupportUntil' in await roster(1)));
  peer.trusted = true;
  caller.trusted = false;
  assert.ok(!('healthSupportUntil' in await roster(1)));
});

test('health summaries require area entries, compatible headers and a trusted current key', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true };
  const { app, queued } = await suite(t, async () => [{ ...peer, appRules: false }]);
  const watcher = await queued(1, 'v1');
  const url = '/v1/trust';
  const area = { 'x-denoti-area-entries': 'v1' };
  const health = { 'x-denoti-health-days': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = { ...area, ...health }) => {
    const response = await app.inject({ url, headers: { ...bearer(n), ...headers } });
    assert.equal(response.statusCode, 200);
    await setImmediate();
    return response.json().devices;
  };
  assert.equal((await app.inject({ url, headers: { ...area, ...health } })).statusCode, 401);
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: false, healthDays: false }]);
  assert.deepEqual(await roster(2, area), [{ ...peer, areaEntries: true }]);
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: true, healthDays: false }]);
  assert.deepEqual(await roster(2), [{ ...peer, areaEntries: true, healthDays: true }]);
  await roster(2);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
  assert.deepEqual(await roster(1, area), [{ ...peer, areaEntries: true }]);
  assert.deepEqual(await roster(1, health), [peer]);
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: true, healthDays: true }]);
  await roster(2, { ...area, 'x-denoti-health-days': 'v2' });
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: true, healthDays: false }]);
  await roster(2);
  peer.publicKey = opaque(8);
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: false, healthDays: false }]);
  await roster(2);
  peer.trusted = false;
  assert.deepEqual(await roster(2), [{ ...peer, areaEntries: false, healthDays: false }]);
  peer.trusted = true;
  assert.deepEqual(await roster(1), [{ ...peer, areaEntries: false, healthDays: false }]);
});

test('statistics layout requires base preferences, peer support and an explicit header', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true };
  const { app } = await suite(t, async () => [{ ...peer, appRules: false }]);
  const base = { 'x-denoti-preferences': 'v1' };
  const stats = { 'x-denoti-stats-preferences': 'v1' };
  const roster = async (n: number, headers: Record<string, string> = { ...base, ...stats }) => {
    const response = await app.inject({ url: '/v1/trust', headers: { ...bearer(n), ...headers } });
    assert.equal(response.statusCode, 200);
    return response.json().devices;
  };
  assert.deepEqual(await roster(1), [{ ...peer, preferences: false, statsPreferences: false }]);
  assert.deepEqual(await roster(2), [{ ...peer, preferences: true, statsPreferences: true }]);
  assert.deepEqual(await roster(1, base), [{ ...peer, preferences: true }]);
  assert.deepEqual(await roster(1, stats), [peer]);
  assert.deepEqual(await roster(1), [{ ...peer, preferences: true, statsPreferences: true }]);
  await roster(2, { ...base, 'x-denoti-stats-preferences': 'v2' });
  assert.deepEqual(await roster(1), [{ ...peer, preferences: true, statsPreferences: false }]);
  peer.trusted = false;
  assert.deepEqual(await roster(1), [{ ...peer, preferences: false, statsPreferences: false }]);
});

test('statistics support wakes a v2 peer once per change without resetting holiday preferences', async t => {
  const peer = { id: mac.deviceId, platform: 'macos' as const, publicKey: target.publicKey, trusted: true };
  const { app, queued } = await suite(t, async () => [{ ...peer, appRules: false }]);
  const watcher = await queued(1, 'v1');
  const base = { 'x-denoti-preferences': 'v1', 'x-denoti-holiday-preferences': 'v1' };
  const withStats = { ...base, 'x-denoti-stats-preferences': 'v1' };
  const advertise = async (headers: Record<string, string>) => {
    const response = await app.inject({ url: '/v1/trust', headers: { ...bearer(2), ...headers } });
    assert.equal(response.statusCode, 200);
    await setImmediate();
    return response.json().devices[0];
  };
  const old = { ...peer, preferences: true, holidayPreferences: true };
  assert.deepEqual(await advertise(base), old);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1)]);
  assert.deepEqual(await advertise(withStats), { ...old, statsPreferences: true });
  await advertise(withStats);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2)]);
  assert.deepEqual(await advertise(base), old);
  await advertise(base);
  assert.deepEqual(rosterFrames(watcher.frames), [hint(1), hint(2), hint(3)]);
});
