import assert from 'node:assert/strict';
import { createHash, randomUUID } from 'node:crypto';
import { test, type TestContext } from 'node:test';
import { noTrust } from './trust_fixture.js';
import { buildApp } from '../src/app.js';
import type { Identity, LoginProvider, Provider } from '../src/oidc.js';
import type { TrustStore, Platform, Principal } from '../src/store.js';

const opaque = (byte: number) => Buffer.alloc(32, byte).toString('base64url');
const verifier = opaque(1);
const challenge = createHash('sha256').update(verifier).digest('base64url');
const phone = { profileId: randomUUID(), sessionId: randomUUID(), deviceId: randomUUID() };
const desktop = { ...phone, sessionId: randomUUID(), deviceId: randomUUID() };
const grant = { ...phone, token: opaque(2), expiresAt: '2026-12-20T12:00:00.000Z' };
const bearer = { authorization: 'Bearer ' + grant.token };
const other = { authorization: 'Bearer ' + opaque(3) };
const browser = { 'sec-fetch-site': 'cross-site' };
const start = { provider: 'google', platform: 'ios', challenge };
const identity = (provider: Provider) => ({
  provider, issuer: 'https://' + provider + '.invalid', subject: 'private-user-id',
});

function providerFor(provider: Provider): LoginProvider {
  const proofs = new Map<string, string>();
  return {
    authorization({ state, nonce, verifier }) {
      proofs.set(nonce, verifier);
      return identity(provider).issuer + '/authorize?state=' + state;
    },
    async exchange({ code, nonce, verifier }) {
      if (code !== 'provider-code' || proofs.get(nonce) !== verifier) throw new Error('private-error');
      return identity(provider);
    },
  };
}

async function setup(t: TestContext, {
  enabled = true, conflict = false, android = true, trustLoopbackProxy = false,
} = {}) {
  const signIns: [Identity, Platform][] = [];
  const links: [Principal, Identity][] = [];
  const store: TrustStore = {
    ...noTrust,
    async authenticate(token) {
      return token === grant.token ? phone : token === opaque(3) ? desktop : null;
    },
    async signIn(person, platform) { signIns.push([person, platform]); return grant; },
    async link(principal, person) { links.push([principal, person]); return !conflict; },
    async active() { return true; },
    async devices() { return []; },
    async providers() { return []; },
    async revoke() {},
  };
  const google = providerFor('google');
  if (android) google.android = {
    clientId: 'android-client',
    async verify(idToken, nonce) {
      if (idToken !== 'id.' + nonce) throw new Error('private-error');
      return identity('google');
    },
  };
  const app = await buildApp(store, enabled ? {
    google, apple: providerFor('apple'), microsoft: providerFor('microsoft'),
  } : {}, { trustLoopbackProxy });
  t.after(() => app.close());

  const post = (action: string, payload: object, headers: Record<string, string> = {}) =>
    app.inject({ method: 'POST', url: '/v1/auth/' + action, payload, headers });

  async function begin(provider: Provider, headers = {}) {
    const response = await post('start', { ...start, provider }, headers);
    assert.equal(response.statusCode, 200);
    const { flowId, url } = response.json<{ flowId: string; url: string }>();
    const state = new URL(url).searchParams.get('state');
    assert.ok(state && state !== flowId);
    return { flowId, state };
  }

  const callback = (provider: Provider, state: string, code = 'provider-code') =>
    app.inject({ url: '/v1/auth/callback/' + provider, query: { state, code, scope: 'openid' },
      headers: browser });

  async function proof(headers = {}) {
    const { state, flowId } = await begin('google', headers);
    return { flowId, verifier, code: handoff(await callback('google', state)) };
  }
  return { app, post, begin, callback, proof, signIns, links };
}

function handoff(response: { statusCode: number; body: string }) {
  assert.equal(response.statusCode, 200);
  const code = /<strong>([A-F0-9]{12})<\/strong>/.exec(response.body)?.[1];
  assert.ok(code);
  return code;
}

test('with no providers the server stays healthy and login is unavailable', async t => {
  const { app, post } = await setup(t, { enabled: false });
  assert.deepEqual((await app.inject('/v1/auth/providers')).json(), { providers: [] });
  assert.equal((await post('start', start)).statusCode, 503);
  assert.equal((await app.inject('/healthz')).statusCode, 200);
});

test('a web-only Google configuration is hidden on Android and cannot issue a challenge', async t => {
  const { app, post } = await setup(t, { android: false });
  const url = '/v1/auth/providers';
  const response = await app.inject({ url, headers: { 'x-denoti-platform': 'android' } });
  assert.deepEqual(response.json(), { providers: ['apple', 'microsoft'] });
  assert.deepEqual((await app.inject(url)).json(), { providers: ['apple', 'google', 'microsoft'] });
  assert.equal((await post('start', { ...start, platform: 'android' })).statusCode, 503);
});

test('native login routes reject browser headers, URL parameters and unexpected user data', async t => {
  const { app, post } = await setup(t);
  assert.deepEqual((await app.inject('/v1/auth/providers')).json(), {
    providers: ['apple', 'google', 'microsoft'],
  });
  for (const headers of [browser, { origin: 'https://site.invalid' }]) {
    assert.equal((await app.inject({ url: '/v1/auth/providers', headers })).statusCode, 403);
    for (const action of ['start', 'finish', 'link']) {
      const response = await post(action, start, headers);
      assert.equal(response.statusCode, 403);
      assert.equal(response.headers['access-control-allow-origin'], undefined);
    }
  }
  assert.equal((await post('start?token=x', start)).statusCode, 400);
  for (const fields of [{ email: 'private' }, { platform: 'web' }, { provider: 'unknown' }, { challenge: 'x' }]) {
    assert.equal((await post('start', { ...start, ...fields })).statusCode, 400);
  }
  for (const authorization of ['Basic x', 'Bearer ' + opaque(4)]) {
    assert.equal((await post('start', start, { authorization })).statusCode, 401);
  }
});

for (const provider of ['google', 'microsoft'] as const) {
  test(provider + ' callback binds state and returns only a one-time code, never a session', async t => {
    const { begin, callback, post, signIns } = await setup(t);
    const { flowId, state } = await begin(provider);
    assert.equal((await callback(provider, opaque(5))).statusCode, 400);
    assert.equal((await callback(provider === 'google' ? 'microsoft' : 'google', state)).statusCode, 400);
    const page = await callback(provider, state);
    assert.equal(page.headers['cache-control'], 'no-store');
    assert.equal(page.headers['referrer-policy'], 'no-referrer');
    assert.match(String(page.headers['content-type']), /^text\/html/);
    assert.match(String(page.headers['content-security-policy']), /default-src 'none'/);
    for (const secret of [grant.token, state, flowId, 'private-user-id', 'provider-code']) {
      assert.ok(!page.body.includes(secret));
    }
    assert.equal((await callback(provider, state)).statusCode, 400);
    assert.equal(signIns.length, 0);
    const payload = { verifier, flowId, code: handoff(page) };
    const results = await Promise.all([post('finish', payload), post('finish', payload)]);
    assert.deepEqual(results.map(r => r.statusCode).sort(), [200, 400]);
    assert.deepEqual(results.find(r => r.statusCode === 200)?.json(), grant);
    assert.deepEqual(signIns, [[identity(provider), 'ios']]);
  });
}

test('Apple form_post rejects duplicate fields and foreign origins', async t => {
  const { app, begin, callback, post, signIns } = await setup(t);
  const { flowId, state } = await begin('apple');
  const form = (payload: string, origin = 'https://appleid.apple.com') =>
    app.inject({ method: 'POST', url: '/v1/auth/callback/apple', payload,
      headers: { ...browser, origin, 'content-type': 'application/x-www-form-urlencoded' } });
  const fields = new URLSearchParams({ state, code: 'provider-code', user: 'private' }).toString();
  assert.equal((await callback('apple', state)).statusCode, 400);
  assert.equal((await form(fields, 'https://site.invalid')).statusCode, 400);
  assert.equal((await form(fields + '&state=' + state)).statusCode, 400);
  assert.equal((await form(fields + '&code=duplicate')).statusCode, 400);
  const code = handoff(await form(fields));
  assert.equal(signIns.length, 0);
  assert.deepEqual((await post('finish', { flowId, verifier, code })).json(), grant);
  assert.deepEqual(signIns, [[identity('apple'), 'ios']]);
});

test('Google on Android verifies the credential against the issued nonce exactly once', async t => {
  const { post, signIns } = await setup(t);
  const begin = async () => (await post('start', { ...start, platform: 'android' }))
    .json<{ flowId: string; clientId: string; nonce: string }>();
  const first = await begin();
  const second = await begin();
  assert.deepEqual(Object.keys(first).sort(), ['clientId', 'flowId', 'nonce']);
  assert.equal(first.clientId, 'android-client');
  assert.notEqual(first.nonce, second.nonce);
  const payload = { verifier, flowId: first.flowId, idToken: 'id.' + first.nonce };
  const wrong = await post('finish', { ...payload, flowId: second.flowId });
  assert.deepEqual(wrong.json(), { error: 'invalid_login' });
  assert.equal(signIns.length, 0);
  assert.deepEqual((await post('finish', payload)).json(), grant);
  assert.equal((await post('finish', payload)).statusCode, 400);
  assert.deepEqual(signIns, [[identity('google'), 'android']]);
});

test('failed provider exchange, invalid code or wrong verifier consume the flow', async t => {
  const { begin, proof, callback, post, signIns } = await setup(t);
  const { state } = await begin('google');
  const failure = await callback('google', state, 'bad-code');
  assert.equal(failure.statusCode, 400);
  assert.doesNotMatch(failure.body, /private-error|bad-code/);
  assert.equal((await callback('google', state)).statusCode, 400);
  const wrongCode = await proof();
  const code = (wrongCode.code[0] === 'A' ? 'B' : 'A') + wrongCode.code.slice(1);
  assert.equal((await post('finish', { ...wrongCode, code })).statusCode, 400);
  assert.equal((await post('finish', wrongCode)).statusCode, 400);
  for (const invalid of [{ verifier: opaque(7) }, { code: 'INVALID_CODE' }]) {
    const valid = await proof();
    assert.equal((await post('finish', { ...valid, ...invalid })).statusCode, 400);
    assert.equal((await post('finish', valid)).statusCode, 400);
  }
  assert.equal(signIns.length, 0);
});

test('linking cannot switch sessions or silently turn into a new login', async t => {
  const { proof, post, links, signIns } = await setup(t);
  for (const headers of [{}, other, { authorization: 'Bearer ' + opaque(8) }]) {
    assert.equal((await post('finish', await proof(bearer), headers)).statusCode, 401);
  }
  assert.equal((await post('finish', await proof(), bearer)).statusCode, 401);
  assert.equal(signIns.length, 0);
  assert.equal(links.length, 0);
});

for (const conflict of [false, true]) {
  test('only explicit same-session confirmation attempts a link with conflict=' + conflict, async t => {
    const { proof, post, links, signIns } = await setup(t, { conflict });
    const response = await post('finish', await proof(bearer), bearer);
    const payload = response.json<{ confirmation: string }>();
    assert.deepEqual(Object.keys(payload), ['confirmation']);
    assert.match(payload.confirmation, /^[A-Za-z0-9_-]{43}$/);
    assert.equal((await post('link', payload)).statusCode, 401);
    assert.equal((await post('link', payload, other)).statusCode, 400);
    assert.equal((await post('link', { confirmation: opaque(9) }, bearer)).statusCode, 400);
    assert.equal(links.length, 0);
    const result = await post('link', payload, bearer);
    assert.equal(result.statusCode, conflict ? 409 : 204);
    if (conflict) assert.deepEqual(result.json(), { error: 'conflict' });
    else assert.equal(result.body, '');
    assert.equal((await post('link', payload, bearer)).statusCode, 400);
    assert.deepEqual(links, [[phone, identity('google')]]);
    assert.equal(signIns.length, 0);
  });
}

test('expiry applies to provider flows, browser codes and linking confirmations', async t => {
  const { begin, callback, post, proof, links, signIns } = await setup(t);
  let now = Date.now();
  t.mock.method(Date, 'now', () => now);
  const { state } = await begin('google');
  now += 300_000;
  assert.equal((await callback('google', state)).statusCode, 400);
  const login = await proof();
  const link = await post('finish', await proof(bearer), bearer);
  assert.equal(link.statusCode, 200);
  now += 120_000;
  assert.equal((await post('finish', login)).statusCode, 400);
  assert.equal((await post('link', link.json(), bearer)).statusCode, 400);
  assert.equal(signIns.length, 0);
  assert.equal(links.length, 0);
});

test('the login rate limit is per client and does not affect health checks', async t => {
  const { app } = await setup(t);
  const url = '/v1/auth/providers';
  for (let i = 0; i < 60; i++) assert.equal((await app.inject(url)).statusCode, 200);
  const limited = await app.inject({ url, headers: { 'x-forwarded-for': '192.0.2.5' } });
  assert.equal(limited.statusCode, 429);
  assert.deepEqual(limited.json(), { error: 'rate_limited' });
  assert.equal((await app.inject({ url, remoteAddress: '192.0.2.5' })).statusCode, 200);
  assert.equal((await app.inject('/healthz')).statusCode, 200);
});

test('only an explicitly trusted local proxy separates rate limits by the nearest hop', async t => {
  const { app } = await setup(t, { trustLoopbackProxy: true });
  const get = (ip: string) => app.inject({ url: '/v1/auth/providers', remoteAddress: '127.0.0.1',
    headers: { 'x-forwarded-for': ip } });
  for (let i = 0; i < 60; i++) assert.equal((await get('192.0.2.1')).statusCode, 200);
  assert.equal((await get('192.0.2.9, 192.0.2.1')).statusCode, 429);
  assert.equal((await get('192.0.2.2')).statusCode, 200);
});
