import assert from 'node:assert/strict';
import { test } from 'node:test';
import SwaggerParser from '@apidevtools/swagger-parser';
import { Ajv2020, type SchemaObject } from 'ajv/dist/2020.js';

const api = await SwaggerParser.validate('openapi.yaml', { resolve: { external: false } });
if (!('openapi' in api) || !api.components?.schemas) throw new Error('Missing Denoti API schemas');
const schemas = api.components.schemas;
const ajv = new Ajv2020();
function schema(name: string) {
  const definition = schemas[name] as SchemaObject | undefined;
  assert.ok(definition, name);
  return ajv.compile(definition);
}

test('OpenAPI limits the surface to status, login, account metadata and the authenticated relay', () => {
  assert.equal(api.openapi, '3.1.0');
  assert.deepEqual(api.security, [{ session: [] }]);
  assert.deepEqual(Object.keys(api.paths ?? {}).sort(), [
    '/healthz', '/v1/auth/callback/{provider}', '/v1/auth/finish', '/v1/auth/link',
    '/v1/auth/providers', '/v1/auth/start', '/v1/devices', '/v1/me', '/v1/session', '/v1/sync',
  ]);
  assert.deepEqual(api.paths?.['/healthz']?.get?.security, []);
  assert.ok(api.paths?.['/v1/sync']?.get?.responses?.['101']);
  assert.ok(api.paths?.['/v1/session']?.delete?.responses?.['204']);
  for (const [path, methods] of Object.entries(api.paths ?? {})) {
    if (path === '/healthz' || path.startsWith('/v1/auth/')) continue;
    const operation = methods?.get ?? methods?.delete;
    assert.ok(operation);
    assert.equal(operation.security, undefined);
    assert.equal(operation.requestBody, undefined);
    assert.ok(operation.responses?.['401']);
    assert.ok(operation.responses?.['403']);
  }
});

test('auth distinguishes anonymous login, proof of a second identity and explicit linking', () => {
  const paths = api.paths!;
  assert.deepEqual(paths['/v1/auth/providers']?.get?.security, []);
  for (const action of ['start', 'finish', 'link']) {
    const op = paths['/v1/auth/' + action]?.post;
    assert.ok(op);
    if (action === 'link') {
      assert.equal(op.security, undefined); // Inherit mandatory bearer.
      assert.ok(op.responses?.['204']);
      assert.ok(op.responses?.['409']);
    } else {
      assert.deepEqual(op.security, [{}, { session: [] }]);
    }
    assert.ok(op.requestBody && 'content' in op.requestBody);
    assert.ok(op.requestBody.required);
    assert.deepEqual(Object.keys(op.requestBody.content), ['application/json']);
    for (const status of ['400', '401', '403', '413', '415', '429', '503']) assert.ok(op.responses?.[status]);
  }
  const callback = paths['/v1/auth/callback/{provider}'];
  for (const op of [callback?.get, callback?.post]) {
    assert.ok(op);
    assert.deepEqual(op.security, []);
    for (const status of ['200', '400']) {
      const response = op.responses?.[status];
      assert.ok(response && 'content' in response && response.content?.['text/html']);
    }
  }
  const apple = callback?.post?.requestBody;
  assert.ok(apple && 'content' in apple && apple.required);
  assert.deepEqual(Object.keys(apple.content), ['application/x-www-form-urlencoded']);
  const form = ajv.compile(apple.content['application/x-www-form-urlencoded']!.schema as SchemaObject);
  const valid = { state: 'x'.repeat(43), code: 'x'.repeat(4096) };
  assert.ok(form({ ...valid, user: '{}' }));
  assert.ok(!form({ ...valid, state: 'short' }));
  assert.ok(!form({ ...valid, code: valid.code + 'x' }));
  assert.ok(!form({ ...valid, error: 'access_denied' }));
  assert.equal(callback?.get?.requestBody, undefined);
  assert.deepEqual(callback?.get?.parameters?.map(p => 'name' in p ? p.name : null),
    ['provider', 'state', 'code']);
});

test('only the documented sign-in proofs, session grants and confirmations validate', () => {
  const proof = Buffer.alloc(32, 2).toString('base64url');
  const start = schema('AuthStart');
  const begin = { provider: 'google', platform: 'android', challenge: proof };
  assert.ok(start(begin));
  assert.ok(!start({ ...begin, provider: 'email' }));
  assert.ok(!start({ ...begin, platform: 'web' }));
  assert.ok(!start({ ...begin, challenge: proof + '=' }));
  assert.ok(!start({ ...begin, email: 'someone@example.com' }));
  const flow = schema('AuthFlow');
  const android = { flowId: proof, nonce: proof, clientId: 'test-client' };
  const browser = { flowId: proof, url: 'https://accounts.google.com/o/oauth2/v2/auth' };
  assert.ok(flow(android));
  assert.ok(flow(browser));
  assert.ok(!flow({ ...android, ...browser }));
  assert.ok(!flow({ ...browser, url: 'http://accounts.google.com' }));
  const finish = schema('AuthFinish');
  const common = { flowId: proof, verifier: proof };
  const code = 'ABCDEF123456';
  const idToken = 'synthetic.google.jwt';
  assert.ok(finish({ ...common, code }));
  assert.ok(finish({ ...common, idToken }));
  for (const fields of [{}, { code, idToken }, { code: 'abcdef123456' }, { code: '123' },
    { code, verifier: 'short' }, { idToken: '' }, { idToken: 'x'.repeat(12289) }, { code, token: proof }]) {
    assert.ok(!finish({ ...common, ...fields }));
  }
  const result = schema('AuthResult');
  const confirmation = { confirmation: proof };
  const id = '11111111-1111-4111-8111-111111111111';
  const grant = { token: proof, sessionId: id, profileId: id, deviceId: id,
    expiresAt: '2026-12-20T12:00:00.000Z' };
  assert.ok(result(grant));
  assert.ok(result(confirmation));
  assert.ok(!result({ ...grant, ...confirmation }));
  assert.ok(!result({ ...grant, expiresAt: 'never' }));
  assert.ok(!result({ ...grant, token: 'short' }));
  assert.ok(!schema('LinkConfirmation')({ ...confirmation, profileId: id }));
});

test('all documented schema examples conform to their schemas', () => {
  for (const [name, definition] of Object.entries(schemas)) {
    const check = schema(name);
    for (const example of (definition as SchemaObject).examples ?? []) {
      assert.ok(check(example), name + ' ' + ajv.errorsText(check.errors));
    }
  }
});

test('relay enforces direction, AEAD frame lengths and a closed field set', () => {
  const client = schema('ClientFrame');
  const server = schema('ServerFrame');
  const to = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const operationId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  const encoded = (size: number) => Buffer.alloc(size).toString('base64');
  for (const n of [28, 29, 30, 31, 65564]) {
    const fields = { type: n === 28 ? 'ack' : 'change', operationId, ciphertext: encoded(n) };
    assert.ok(client({ ...fields, to }));
    assert.ok(server({ ...fields, from: to }));
    assert.ok(!client({ ...fields, from: to }));
    assert.ok(!server({ ...fields, to }));
    assert.ok(!client({ ...fields, to, from: to }));
    assert.ok(!client({ ...fields, to, note: 'not allowed' }));
    assert.ok(!client({ ...fields, to: to.toUpperCase() }));
  }
  const packet = { type: 'change', operationId, to };
  for (const ciphertext of ['', encoded(28), encoded(65565), encoded(29).slice(0, -1), ' '.repeat(40)]) {
    assert.ok(!client({ ...packet, ciphertext }));
  }
  assert.ok(!client({ ...packet, type: 'ack', ciphertext: encoded(29) }));
  assert.ok(!client({ type: 'ack', to, operationId }));
  assert.ok(!server({ type: 'ready', deviceId: to, onlineDeviceIds: [to, to] }));
  assert.ok(!server({ type: 'unavailable', deviceId: to }));
  assert.ok(!server({ type: 'presence', deviceId: to, online: true, token: 'private' }));
});
