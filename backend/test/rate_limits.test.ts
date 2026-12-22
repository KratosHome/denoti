import assert from 'node:assert/strict';
import type { Socket } from 'node:net';
import { test, type TestContext } from 'node:test';
import { buildApp } from '../src/app.js';
import { noTrust } from './trust_fixture.js';

async function setup(t: TestContext) {
  const authenticate = t.mock.fn(async () => ({ profileId: 'test', deviceId: 'phone', sessionId: 'local' }));
  const app = await buildApp({
    ...noTrust,
    authenticate,
    async active() { return true; },
    async providers() { return []; },
    async devices() { return []; },
    async signIn() { throw new Error('Unexpected sign-in'); },
    async link() { return false; },
    async revoke() {},
  }, {}, { trustLoopbackProxy: true });
  t.after(() => app.close());
  return { app, authenticate };
}

test('protected routes and WebSocket upgrades share one IP limit before session lookup', async t => {
  const { app, authenticate } = await setup(t);
  const socket = { remoteAddress: '127.0.0.1' } as Socket;
  const headers = { authorization: 'Bearer ' + 'A'.repeat(43), 'x-forwarded-for': '192.0.2.1' };
  const request = (url: string, method: 'GET' | 'DELETE' = 'GET') =>
    app.inject({ method, url, remoteAddress: socket.remoteAddress, headers });
  for (let i = 0; i < 120; i++) assert.equal((await request('/v1/me')).statusCode, 200);
  assert.equal(authenticate.mock.callCount(), 120);
  for (const url of ['/v1/me', '/v1/devices', '/v1/trust', '/v1/session']) {
    const limited = await request(url, url === '/v1/session' ? 'DELETE' : 'GET');
    assert.equal(limited.statusCode, 429);
    assert.equal(limited.headers['cache-control'], 'no-store');
    assert.deepEqual(limited.json(), { error: 'rate_limited' });
  }
  for (const url of ['/v1/sync', '/v2/sync']) {
    await assert.rejects(app.injectWS(url, { socket, headers }), /Unexpected server response: 429/);
  }
  assert.equal(authenticate.mock.callCount(), 120);
  assert.equal((await request('/healthz')).statusCode, 200);
  assert.equal((await request('/v1/auth/providers')).statusCode, 200);
  const other = await app.inject({ url: '/v1/me', remoteAddress: socket.remoteAddress,
    headers: { ...headers, 'x-forwarded-for': '192.0.2.2' } });
  assert.equal(other.statusCode, 200);
  assert.equal(authenticate.mock.callCount(), 121);
});

test('session rotation limits malformed requests to 30 per minute per proxied client', async t => {
  const { app } = await setup(t);
  t.mock.timers.enable({ apis: ['Date'], now: Date.parse('2026-12-22T12:00:00Z') });
  const rotate = (client: string) => app.inject({
    method: 'POST', url: '/v1/session/rotate', payload: {},
    remoteAddress: '127.0.0.1', headers: { 'x-forwarded-for': client },
  });
  const client = '2001:db8::1';
  for (let i = 0; i < 30; i++) assert.equal((await rotate(client)).statusCode, 400);
  const limited = await rotate(client);
  assert.equal(limited.statusCode, 429);
  assert.equal(limited.headers['cache-control'], 'no-store');
  assert.deepEqual(limited.json(), { error: 'rate_limited' });
  assert.equal((await rotate('2001:db8::2')).statusCode, 400);
  t.mock.timers.tick(60_001);
  assert.equal((await rotate(client)).statusCode, 400);
});

test('trust operations apply the 60-request budget to the direct peer outside loopback', async t => {
  const { app } = await setup(t);
  const trust = (peer: string, forwarded: string) => app.inject({
    url: '/v1/trust', remoteAddress: peer,
    headers: { authorization: 'Bearer ' + 'A'.repeat(43), 'x-forwarded-for': forwarded },
  });
  for (let i = 0; i < 60; i++) {
    assert.equal((await trust('192.0.2.1', '192.0.2.2')).statusCode, 200);
  }
  const limited = await trust('192.0.2.1', '192.0.2.3');
  assert.equal(limited.statusCode, 429);
  assert.equal(limited.headers['cache-control'], 'no-store');
  assert.deepEqual(limited.json(), { error: 'rate_limited' });
  assert.equal((await trust('192.0.2.4', '192.0.2.2')).statusCode, 200);
});
