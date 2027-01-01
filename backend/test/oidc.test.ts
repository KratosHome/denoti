import assert from 'node:assert/strict';
import { createHash, generateKeyPairSync } from 'node:crypto';
import { test, type TestContext } from 'node:test';
import { jwtVerify, SignJWT, type JWTPayload } from 'jose';
import { configureProviders } from '../src/oidc.js';

const google = 'https://accounts.google.com';
const apple = 'https://appleid.apple.com';
const microsoft = 'https://login.microsoftonline.com';
const consumers = '9188040d-6c67-4c5b-b112-36a304b66dad';
const issuer = microsoft + '/' + consumers + '/v2.0';
const origin = 'https://sync.example.org';
const credentials = { state: 'test-state', nonce: 'test-nonce', verifier: 'v'.repeat(43) };
const request = { ...credentials, code: 'test-code' };
const signer = generateKeyPairSync('rsa', { modulusLength: 2048 });
const appleSecret = generateKeyPairSync('ec', { namedCurve: 'P-256' });
const env = {
  DENOTI_PUBLIC_ORIGIN: origin,
  APPLE_CLIENT_ID: 'apple-web', APPLE_TEAM_ID: 'A123456789', APPLE_KEY_ID: 'B123456789',
  APPLE_PRIVATE_KEY: appleSecret.privateKey.export({ type: 'pkcs8', format: 'pem' }).toString().replaceAll('\n', '\\n'),
  GOOGLE_CLIENT_ID: 'google-web', GOOGLE_CLIENT_SECRET: 'g-secret', GOOGLE_ANDROID_CLIENT_ID: 'google-android',
  MICROSOFT_CLIENT_ID: 'microsoft-web', MICROSOFT_CLIENT_SECRET: 'm-secret',
};

function signed(claims: JWTPayload = {}, key = signer.privateKey) {
  const now = Math.floor(Date.now() / 1000);
  return new SignJWT({
    sub: 'subject', iss: google, aud: env.GOOGLE_CLIENT_ID, iat: now, exp: now + 120,
    nonce: credentials.nonce, email: 'never-used@example.org', ...claims,
  }).setProtectedHeader({ alg: 'RS256', kid: 'key' }).sign(key);
}

function mockIssuer(t: TestContext) {
  const fixture = {
    idToken: '', keyIssuer: undefined as string | undefined,
    status: 200, requests: [] as { url: string; body: URLSearchParams; redirect?: string }[],
  };
  t.mock.method(globalThis, 'fetch', async (url: string, options: RequestInit) => {
    fixture.requests.push({
      url: String(url), body: new URLSearchParams(String(options.body ?? '')), redirect: options.redirect,
    });
    if (options.method === 'GET') {
      const key = signer.publicKey.export({ format: 'jwk' });
      return Response.json({ keys: [{ ...key, kid: 'key', alg: 'RS256', use: 'sig', issuer: fixture.keyIssuer }] });
    }
    return Response.json({ id_token: fixture.idToken }, { status: fixture.status });
  });
  return fixture;
}

test('provider configuration fails closed and never contacts an IdP at startup', t => {
  const mock = mockIssuer(t);
  assert.deepEqual(configureProviders({}), {});
  for (const invalid of [
    { DENOTI_PUBLIC_ORIGIN: 'http://example.org' },
    { DENOTI_PUBLIC_ORIGIN: 'https://x:password@example.org' },
    { DENOTI_PUBLIC_ORIGIN: 'https://example.org/path' },
    { GOOGLE_CLIENT_SECRET: '' }, { APPLE_PRIVATE_KEY: 'invalid' },
    { MICROSOFT_TENANT: 'common' }, { MICROSOFT_TENANT: 'attacker.invalid/redirect' },
  ]) assert.throws(() => configureProviders({ ...env, ...invalid }));
  configureProviders(env);
  const webOnly = configureProviders({ ...env, GOOGLE_ANDROID_CLIENT_ID: '' });
  assert.ok(webOnly.google);
  assert.equal(webOnly.google.android, undefined);
  assert.equal(mock.requests.length, 0);
});

test('native Apple configuration validates signing credentials without enabling browser login', t => {
  const mock = mockIssuer(t);
  const native = {
    APPLE_NATIVE_CLIENT_ID: 'app.denoti.journal',
    APPLE_TEAM_ID: env.APPLE_TEAM_ID, APPLE_KEY_ID: env.APPLE_KEY_ID,
    APPLE_PRIVATE_KEY: env.APPLE_PRIVATE_KEY,
  };
  assert.deepEqual(configureProviders(native), {});
  assert.deepEqual(configureProviders({ ...native, APPLE_CLIENT_ID: '' }), {});
  for (const invalid of [
    { APPLE_NATIVE_CLIENT_ID: '' }, { APPLE_NATIVE_CLIENT_ID: ' ' },
    { APPLE_NATIVE_CLIENT_ID: 'app.denoti.journal.RunnerTests' },
    { APPLE_CLIENT_ID: native.APPLE_NATIVE_CLIENT_ID },
    { APPLE_TEAM_ID: '' }, { APPLE_KEY_ID: '' }, { APPLE_PRIVATE_KEY: '' },
    { APPLE_PRIVATE_KEY: 'invalid' },
  ]) assert.throws(() => configureProviders({ ...native, ...invalid }));

  const both = configureProviders({ ...env, ...native });
  const url = new URL(both.apple!.authorization(credentials));
  assert.equal(url.searchParams.get('client_id'), env.APPLE_CLIENT_ID);
  assert.equal(mock.requests.length, 0);
});

test('authorization URLs pin clients, state, nonce, redirect, response mode and S256', () => {
  const clients = configureProviders(env);
  for (const provider of ['google', 'apple', 'microsoft'] as const) {
    const url = new URL(clients[provider]!.authorization(credentials));
    const fields = url.searchParams;
    assert.equal(fields.get('redirect_uri'), origin + '/v1/auth/callback/' + provider);
    assert.equal(fields.get('state'), credentials.state);
    assert.equal(fields.get('nonce'), credentials.nonce);
    assert.equal(fields.get('response_type'), 'code');
    assert.equal(fields.has('client_secret'), false);
    assert.equal(fields.has('code_verifier'), false);
    if (provider === 'apple') {
      assert.equal(url.origin + url.pathname, apple + '/auth/authorize');
      assert.equal(fields.get('response_mode'), 'form_post');
      assert.equal(fields.has('code_challenge'), false);
      assert.equal(fields.has('scope'), false);
    } else {
      assert.equal(url.origin + url.pathname, provider === 'google'
        ? google + '/o/oauth2/v2/auth' : microsoft + '/consumers/oauth2/v2.0/authorize');
      assert.equal(fields.get('scope'), 'openid');
      assert.equal(fields.get('prompt'), 'select_account');
      assert.equal(fields.get('code_challenge_method'), 'S256');
      assert.equal(fields.get('code_challenge'), createHash('sha256').update(credentials.verifier).digest('base64url'));
    }
  }
});

test('Google code exchange and Android Credential Manager return the same issuer and subject', async t => {
  const mock = mockIssuer(t);
  const client = configureProviders(env).google!;
  mock.idToken = await signed({ azp: env.GOOGLE_CLIENT_ID });
  const expected = { provider: 'google', issuer: google, subject: 'subject' };
  assert.deepEqual(await client.exchange(request), expected);
  assert.equal(client.android!.clientId, env.GOOGLE_CLIENT_ID);
  assert.deepEqual(await client.android!.verify(await signed({
    iss: 'accounts.google.com', azp: env.GOOGLE_ANDROID_CLIENT_ID,
  }), request.nonce), expected);
  const [exchange, keys] = mock.requests;
  assert.equal(exchange!.url, 'https://oauth2.googleapis.com/token');
  assert.equal(exchange!.body.get('client_secret'), env.GOOGLE_CLIENT_SECRET);
  assert.equal(exchange!.body.get('code_verifier'), request.verifier);
  assert.equal(exchange!.body.get('redirect_uri'), origin + '/v1/auth/callback/google');
  assert.equal(exchange!.redirect, 'error');
  assert.equal(keys!.url, 'https://www.googleapis.com/oauth2/v3/certs');
  assert.equal(mock.requests.length, 2);
  mock.idToken = await signed({ azp: env.GOOGLE_ANDROID_CLIENT_ID });
  await assert.rejects(client.exchange(request));
  mock.status = 400;
  await assert.rejects(client.exchange(request));
});

test('rejects bad signatures, claims, stale tokens and unexpected presenters', async t => {
  mockIssuer(t);
  const android = configureProviders(env).google!.android!;
  const now = Math.floor(Date.now() / 1000);
  const other = generateKeyPairSync('rsa', { modulusLength: 2048 });
  await assert.rejects(android.verify(await signed({}, other.privateKey), request.nonce));
  for (const claims of [
    { sub: '' }, { sub: 'x'.repeat(256) }, { sub: undefined }, { iss: 'https://untrusted.invalid' },
    { aud: 'other' }, { aud: ['other', env.GOOGLE_CLIENT_ID] }, { azp: 'wrong' },
    { nonce: undefined }, { nonce: 'another' }, { exp: undefined }, { exp: now - 60 },
    { iat: undefined }, { iat: now + 1000 }, { iat: now - 3600 },
  ]) await assert.rejects(android.verify(await signed(claims), request.nonce));
});

test('Apple signs a short-lived ES256 client secret and validates the RS256 identity token', async t => {
  const mock = mockIssuer(t);
  const client = configureProviders(env).apple!;
  mock.idToken = await signed({ iss: apple, aud: env.APPLE_CLIENT_ID });
  assert.deepEqual(await client.exchange(request), { provider: 'apple', issuer: apple, subject: 'subject' });
  const [exchange, keys] = mock.requests;
  assert.equal(exchange!.url, apple + '/auth/token');
  assert.equal(keys!.url, apple + '/auth/keys');
  assert.equal(exchange!.body.has('code_verifier'), false);
  const verified = await jwtVerify(exchange!.body.get('client_secret')!, appleSecret.publicKey, {
    algorithms: ['ES256'], issuer: env.APPLE_TEAM_ID, subject: env.APPLE_CLIENT_ID, audience: apple,
  });
  assert.equal(verified.protectedHeader.kid, env.APPLE_KEY_ID);
  assert.ok(verified.payload.exp! - verified.payload.iat! <= 300);
  mock.idToken = await signed({ iss: apple, aud: env.APPLE_CLIENT_ID, nonce: undefined });
  await assert.rejects(client.exchange(request));
});

test('Microsoft consumers and organization tokens must match the configured tenant and key issuer', async t => {
  const mock = mockIssuer(t);
  const client = configureProviders(env).microsoft!;
  const claims = { aud: env.MICROSOFT_CLIENT_ID, iss: issuer, tid: consumers };
  mock.idToken = await signed(claims);
  mock.keyIssuer = issuer;
  assert.deepEqual(await client.exchange(request), { provider: 'microsoft', issuer, subject: 'subject' });
  const [exchange, keys] = mock.requests;
  assert.equal(exchange!.url, microsoft + '/consumers/oauth2/v2.0/token');
  assert.equal(keys!.url, microsoft + '/consumers/discovery/v2.0/keys');
  assert.equal(exchange!.body.get('code_verifier'), request.verifier);
  const tenant = 'dddddddd-2222-4444-aaaa-000000000001';
  mock.idToken = await signed({ ...claims, tid: tenant });
  await assert.rejects(client.exchange(request));
  const tenantIssuer = microsoft + '/' + tenant + '/v2.0';
  mock.idToken = await signed({ ...claims, tid: tenant, iss: tenantIssuer });
  await assert.rejects(client.exchange(request));
  const org = { ...env, MICROSOFT_TENANT: tenant };
  await assert.rejects(configureProviders(org).microsoft!.exchange(request));
  mock.keyIssuer = microsoft + '/{tenantid}/v2.0';
  const user = await configureProviders(org).microsoft!.exchange(request);
  assert.equal(user.issuer, tenantIssuer);
});
