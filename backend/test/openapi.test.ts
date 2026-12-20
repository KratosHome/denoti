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

test('OpenAPI limits the surface to status, account metadata and the authenticated relay', () => {
  assert.equal(api.openapi, '3.1.0');
  assert.deepEqual(api.security, [{ session: [] }]);
  assert.deepEqual(Object.keys(api.paths ?? {}).sort(), [
    '/healthz', '/v1/devices', '/v1/me', '/v1/session', '/v1/sync',
  ]);
  assert.deepEqual(api.paths?.['/healthz']?.get?.security, []);
  assert.ok(api.paths?.['/v1/sync']?.get?.responses?.['101']);
  assert.ok(api.paths?.['/v1/session']?.delete?.responses?.['204']);
  for (const [path, methods] of Object.entries(api.paths ?? {})) {
    if (path === '/healthz') continue;
    const operation = methods?.get ?? methods?.delete;
    assert.ok(operation);
    assert.equal(operation.security, undefined);
    assert.equal(operation.requestBody, undefined);
    assert.ok(operation.responses?.['401']);
    assert.ok(operation.responses?.['403']);
  }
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
