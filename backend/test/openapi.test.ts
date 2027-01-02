import assert from 'node:assert/strict';
import { test } from 'node:test';
import SwaggerParser from '@apidevtools/swagger-parser';
import { Ajv2020, type SchemaObject, type ValidateFunction } from 'ajv/dist/2020.js';
import { jpeg } from './support_screenshot_fixture.js';

const api = await SwaggerParser.validate('openapi.yaml', { resolve: { external: false } });
if (!('openapi' in api) || !api.components?.schemas) throw new Error('Missing Denoti API schemas');
const schemas = api.components.schemas;
const ajv = new Ajv2020();
function schema(name: string) {
  const definition = schemas[name] as SchemaObject | undefined;
  assert.ok(definition, name);
  return ajv.compile(definition);
}

test('OpenAPI limits the surface to status, login, device trust, account metadata, relay, support and sync counts', () => {
  assert.equal(api.openapi, '3.1.0');
  assert.equal(api.info.version, '1.26.0');
  assert.deepEqual(api.security, [{ session: [] }]);
  assert.deepEqual(Object.keys(api.paths ?? {}).sort(), [
    '/healthz', '/v1/analytics/sync', '/v1/auth/callback/{provider}', '/v1/auth/finish', '/v1/auth/link',
    '/v1/auth/providers', '/v1/auth/start', '/v1/devices', '/v1/me', '/v1/session',
    '/v1/session/refresh-token', '/v1/session/rotate', '/v1/support/messages',
    '/v1/support/messages/screenshot', '/v1/support/messages/status',
    '/v1/sync', '/v1/trust',
    '/v1/trust/account', '/v1/trust/approve', '/v1/trust/{deviceId}', '/v2/sync',
  ]);
  assert.deepEqual(api.paths?.['/healthz']?.get?.security, []);
  for (const path of ['/v1/sync', '/v2/sync']) {
    assert.deepEqual(Object.keys(api.paths?.[path] ?? {}), ['get']);
    assert.ok(api.paths?.[path]?.get?.responses?.['101']);
    assert.ok(api.paths?.[path]?.get?.responses?.['426']);
  }
  assert.ok(api.paths?.['/v1/session']?.delete?.responses?.['204']);
  for (const [path, methods] of Object.entries(api.paths ?? {})) {
    if (path === '/healthz' || path.startsWith('/v1/auth/')) continue;
    assert.ok(methods);
    for (const method of ['get', 'post', 'delete'] as const) {
      const operation = methods[method];
      if (!operation) continue;
      const anonymous = path.startsWith('/v1/support/') || path === '/v1/analytics/sync';
      if (path === '/v1/session/rotate' || anonymous) assert.deepEqual(operation.security, []);
      else assert.equal(operation.security, undefined);
      if (method !== 'post' || path === '/v1/session/refresh-token') {
        assert.equal(operation.requestBody, undefined);
      } else {
        const body = operation.requestBody;
        assert.ok(body && 'content' in body && body.required);
        assert.deepEqual(Object.keys(body.content), ['application/json']);
        for (const status of ['400', '413', '415']) assert.ok(operation.responses?.[status]);
      }
      if (!anonymous) assert.ok(operation.responses?.['401']);
      assert.ok(operation.responses?.['403']);
      assert.ok(operation.responses?.['429']);
    }
  }
  for (const path of ['/v1/devices', '/v1/sync', '/v2/sync']) {
    assert.match(api.paths?.[path]?.get?.description ?? '', /довіреного пристрою/);
  }
});

function contract(path: string) {
  const operation = api.paths?.[path]?.get;
  assert.ok(operation && 'x-websocket' in operation);
  return operation['x-websocket'] as Record<string, unknown>;
}

test('the v2 queue bounds retention, processing and profile storage', () => {
  const v1 = contract('/v1/sync');
  const v2 = contract('/v2/sync');
  assert.equal(v1.retentionDays, undefined);
  assert.equal(v2.retentionDays, 30);
  assert.equal(v2.maxMessageBytes, 98304);
  assert.equal(v2.maxInitiatingFramesPerSecond, 100);
  assert.equal(v2.maxPendingInboundFrames, 8);
  assert.equal(v2.ackTimeoutSeconds, 30);
  assert.equal(v2.maxProfileOperations, 16384);
  assert.equal(v2.maxProfileCiphertextBytes, 64 * 1024 * 1024);
});

test('only the v2 client may settle, supersede or defer without sending ciphertext', () => {
  const v1 = contract('/v1/sync');
  const v2 = contract('/v2/sync');
  const client = ajv.compile(v2.clientToServer as SchemaObject);
  const to = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const operationId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  for (const type of ['settled', 'supersede', 'defer']) {
    const frame = { type, to, operationId };
    assert.ok(client(frame));
    for (const definition of [v1.clientToServer, v1.serverToClient, v2.serverToClient]) {
      assert.equal(ajv.compile(definition as SchemaObject)(frame), false);
    }
    for (const patch of [{ to: 'invalid' }, { operationId: undefined }, { to: undefined },
      { operationId: 'invalid' }, { ciphertext: Buffer.alloc(28).toString('base64') },
      { from: to }, { type: 'ack' }, { type: 'change' }]) {
      assert.ok(!client({ ...frame, ...patch }));
    }
  }
  assert.ok(client({ type: 'change', to, operationId, ciphertext: Buffer.alloc(29).toString('base64') }));
  assert.ok(client({ type: 'ack', to, operationId, ciphertext: Buffer.alloc(28).toString('base64') }));
});

test('roster hints are opt-in, server-only and confined to v2', () => {
  const v1 = contract('/v1/sync');
  const v2 = contract('/v2/sync');
  const server = ajv.compile(v2.serverToClient as SchemaObject);
  const deviceId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const ready = { type: 'ready', deviceId, onlineDeviceIds: [], rosterRevision: 0 };
  const event = { type: 'roster', revision: 1 };
  const header = api.paths?.['/v2/sync']?.get?.parameters?.find(p => 'name' in p && p.name === 'X-Denoti-Roster-Events');
  assert.ok(header && 'in' in header && header.in === 'header' && !header.required);
  assert.deepEqual(header.schema, { type: 'string', const: 'v1' });
  assert.ok(server(ready) && server(event));
  for (const definition of [v1.clientToServer, v1.serverToClient, v2.clientToServer]) {
    const validate = ajv.compile(definition as SchemaObject);
    assert.ok(!validate(ready) && !validate(event));
  }
  assert.ok(!server({ ...ready, rosterRevision: 1 }));
  assert.ok(!server({ ...event, deviceId }));
  for (const revision of [0, -1, 1.5, 2 ** 53, '1', null]) assert.ok(!server({ ...event, revision }));
});

test('v2 replacement confirmation identifies one destination and operation', () => {
  const v1 = contract('/v1/sync');
  const v2 = contract('/v2/sync');
  const client = ajv.compile(v2.clientToServer as SchemaObject);
  const server = ajv.compile(v2.serverToClient as SchemaObject);
  const deviceId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const operationId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  const reply = { type: 'superseded', deviceId, operationId };
  assert.ok(server(reply));
  assert.equal(client(reply), false);
  assert.ok(!client({ type: 'supersede', to: deviceId, operationId, confirm: true }));
  for (const direction of [v1.clientToServer, v1.serverToClient]) {
    assert.equal(ajv.compile(direction as SchemaObject)(reply), false);
  }
  for (const patch of [{ operationId: undefined }, { deviceId: 'invalid' }, { to: deviceId },
    { ciphertext: '' }, { confirm: true }]) assert.ok(!server({ ...reply, ...patch }));
});

test('v2 supports optional settlement confirmation and a server-only cleared reply', () => {
  const v1 = contract('/v1/sync');
  const v2 = contract('/v2/sync');
  const client = ajv.compile(v2.clientToServer as SchemaObject);
  const server = ajv.compile(v2.serverToClient as SchemaObject);
  const to = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const operationId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  const settled = { type: 'settled', to, operationId, confirm: true };
  const cleared = { type: 'cleared', deviceId: to, operationId };
  assert.ok(client({ type: 'settled', to, operationId }));
  assert.ok(client(settled));
  assert.ok(server(cleared));
  assert.ok(server({ ...cleared, type: 'unavailable' }));
  assert.equal(server(settled), false);
  assert.equal(client(cleared), false);
  for (const schema of [v1.clientToServer, v1.serverToClient]) {
    const legacy = ajv.compile(schema as SchemaObject);
    assert.equal(legacy(settled), false);
    assert.equal(legacy(cleared), false);
  }
  for (const confirm of [false, 'true', 1, null]) assert.ok(!client({ ...settled, confirm }));
  assert.ok(!client({ ...settled, type: 'defer' }));
  assert.ok(!client({ ...settled, ciphertext: '' }));
  for (const patch of [{ deviceId: undefined }, { operationId: undefined }, { operationId: 'invalid' },
    { deviceId: 'invalid' }, { to }, { confirm: true }, { ciphertext: '' }]) {
    assert.ok(!server({ ...cleared, ...patch }));
  }
});

test('only the v2 server can report durable enqueue, independently of the recipient ACK', () => {
  const v1 = contract('/v1/sync');
  const v2 = contract('/v2/sync');
  const client = ajv.compile(v2.clientToServer as SchemaObject);
  const live = ajv.compile(v1.serverToClient as SchemaObject);
  const queued = ajv.compile(v2.serverToClient as SchemaObject);
  const deviceId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const operationId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  const result = { type: 'queued', deviceId, operationId, expiresAt: '2027-01-19T12:00:00.000Z' };
  assert.ok(queued(result));
  assert.equal(live(result), false);
  assert.equal(client(result), false);
  for (const patch of [{ deviceId: 'invalid' }, { operationId: 'invalid' }, { expiresAt: undefined },
    { expiresAt: '2027-01-19' }, { ciphertext: 'unexpected' }, { type: 'ack' }]) {
    assert.ok(!queued({ ...result, ...patch }));
  }
  for (const frame of [
    { type: 'ready', deviceId, onlineDeviceIds: [] },
    { type: 'presence', deviceId, online: true },
    { type: 'unavailable', deviceId, operationId },
    { type: 'change', from: deviceId, operationId, ciphertext: Buffer.alloc(29).toString('base64') },
    { type: 'ack', from: deviceId, operationId, ciphertext: Buffer.alloc(28).toString('base64') },
  ]) {
    assert.ok(live(frame));
    assert.ok(queued(frame));
  }
});

test('public support accepts only the composed text, selected topic and optional details', () => {
  const route = api.paths?.['/v1/support/messages'];
  assert.deepEqual(Object.keys(route ?? {}), ['post']);
  const body = route?.post?.requestBody;
  assert.ok(body && 'content' in body);
  const validate = ajv.compile(body.content['application/json']?.schema as SchemaObject);
  const sample = { id: 'abbcedef-4567-4a89-96ae-0123456789ab', topic: 'question', message: 'Як справи? 🗓️' };
  const device = { platform: 'ios', version: '0.1.0+116' };
  assert.ok(validate(sample));
  const statusRoute = api.paths?.['/v1/support/messages/status'];
  assert.deepEqual(Object.keys(statusRoute ?? {}), ['post']);
  const checkBody = statusRoute?.post?.requestBody;
  assert.ok(checkBody && 'content' in checkBody);
  const checkId = ajv.compile(checkBody.content['application/json']?.schema as SchemaObject);
  assert.ok(checkId({ id: sample.id }));
  assert.equal(checkId(sample), false);
  assert.ok(!checkId({ id: 'invalid' }));
  const photoRoute = api.paths?.['/v1/support/messages/screenshot'];
  assert.deepEqual(Object.keys(photoRoute ?? {}), ['post']);
  const photoBody = photoRoute?.post?.requestBody;
  assert.ok(photoBody && 'content' in photoBody);
  const validatePhoto = ajv.compile(photoBody.content['application/json']?.schema as SchemaObject);
  const photo = { ...sample, device, contact: '@example', screenshot: jpeg.toString('base64') };
  assert.ok(validatePhoto(photo));
  assert.equal(validate(photo), false);
  assert.equal(validatePhoto(sample), false);
  for (const patch of [{ screenshot: 'https://example.org' }, { screenshot: [photo.screenshot] },
    { message: 'x'.repeat(701) }, { filename: 'private' }, { contact: 'bad' }, { device: { ...device, id: 1 } }]) {
    assert.ok(!validatePhoto({ ...photo, ...patch }));
  }
  assert.ok(validate({ ...sample, topic: 'bug', contact: '@example', device }));
  assert.ok(validate({ ...sample, topic: 'idea', contact: 'test@example.org' }));
  for (const patch of [{ id: 'test' }, { topic: 'x' }, { message: '  ' }, { message: 'x'.repeat(2001) },
    { contact: '@bad' }, { device: { ...device, log: 'text' } }, { chat_id: '1' }, { attachment: 'photo' }]) {
    assert.ok(!validate({ ...sample, ...patch }));
  }
});

test('support endpoints share response schemas and only 429 accepts daily_limit', () => {
  const responses = api.paths?.['/v1/support/messages']?.post?.responses;
  assert.ok(responses);
  assert.deepEqual(api.paths?.['/v1/support/messages/status']?.post?.responses, responses);
  assert.deepEqual(api.paths?.['/v1/support/messages/screenshot']?.post?.responses, responses);
  const statuses = {
    200: 'sent', 202: 'unknown', 400: 'invalid', 413: 'invalid', 415: 'invalid', 429: 'limited', 503: 'unavailable',
  };
  for (const [code, status] of Object.entries(statuses)) {
    const response: (typeof responses)[string] | undefined = responses[code];
    assert.ok(response && 'content' in response);
    const check: ValidateFunction = ajv.compile(response.content?.['application/json']?.schema as SchemaObject);
    assert.ok(check({ status }));
    assert.equal(check({ status: 'daily_limit' }), code === '429');
    assert.ok(!check({ status: 'fake' }));
    assert.ok(!check({ status, text: 'private' }));
  }
});

test('sync analytics has a write-only anonymous contract with three closed fields', () => {
  const route = api.paths?.['/v1/analytics/sync'];
  assert.deepEqual(Object.keys(route ?? {}), ['post']);
  const request = route?.post?.requestBody;
  assert.ok(request && 'content' in request);
  const validate = ajv.compile(request.content['application/json']?.schema as SchemaObject);
  const sample = { platform: 'windows', version: '0.1.0+40', result: 'success' };
  assert.ok(route?.post?.responses?.['204']);
  assert.ok(route?.post?.responses?.['429']);
  for (const result of ['success', 'unauthorized', 'unavailable']) assert.ok(validate({ ...sample, result }));
  for (const patch of [{ deviceId: 'private' }, { platform: 'web' }, { result: 'trace' },
    { version: '00.1.0+40' }, { version: '0.1.0' }, { version: '0.1.0+12345678901' }]) {
    assert.ok(!validate({ ...sample, ...patch }));
  }
  assert.ok(!validate({ platform: 'ios', result: 'success' }));
});

test('trusted device endpoints expose only public keys, never local secrets or comparison codes', () => {
  const paths = api.paths!;
  for (const operation of [paths['/v1/trust']?.post, paths['/v1/trust/account']?.post, paths['/v1/trust/approve']?.post,
    paths['/v1/trust/{deviceId}']?.delete, paths['/v1/me']?.delete]) {
    assert.ok(operation);
    assert.ok(operation.responses?.['204']);
    assert.ok(operation.responses?.['429']);
    assert.ok(operation.responses?.['503']);
  }
  const param = paths['/v1/trust/{deviceId}']?.delete?.parameters?.[0];
  assert.ok(param && 'name' in param && param.name === 'deviceId' && param.required && param.in === 'path');
  const publicKey = Buffer.alloc(32, 7).toString('base64url');
  const deviceId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  const entry = { id: deviceId, platform: 'ios', publicKey, trusted: false };
  const parameters = paths['/v1/trust']?.get?.parameters;
  function optionalHeader(name: string, example = 'v1') {
    const param = parameters?.find(value => 'name' in value && value.name === name);
    assert.ok(param && 'name' in param && param.in === 'header' && !param.required && param.example === example, name);
    return param;
  }
  optionalHeader('X-Denoti-Sync-Features', 'app-rules-v1');
  for (const name of [
    'X-Denoti-Account-Sync', 'X-Denoti-Area-Entries', 'X-Denoti-Goals', 'X-Denoti-Reminders',
    'X-Denoti-Alarms', 'X-Denoti-Counter', 'X-Denoti-Relationships', 'X-Denoti-Attachments',
    'X-Denoti-Preferences', 'X-Denoti-Stats-Preferences', 'X-Denoti-Holiday-Preferences', 'X-Denoti-Note-Folders',
    'X-Denoti-Note-Sort', 'X-Denoti-Note-Folder-Colors', 'X-Denoti-Screen-Time',
    'X-Denoti-Health-Days', 'X-Denoti-Workout-Sessions', 'X-Denoti-Health-Discovery',
  ]) optionalHeader(name);
  const category = ajv.compile(optionalHeader('X-Denoti-Categories').schema as SchemaObject);
  const response = paths['/v1/trust']?.get?.responses?.['200'];
  assert.ok(response && 'content' in response);
  const devices = ajv.compile(response.content?.['application/json']?.schema as SchemaObject);
  assert.ok(devices({ devices: [entry] }));
  assert.ok(devices({ devices: [{ ...entry, screenTime: false }, { ...entry, trusted: true, screenTime: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, screenTime: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, screenTime: 1 }] }));
  const health = { ...entry, trusted: true, areaEntries: true, healthDays: true };
  assert.ok(devices({ devices: [health] }));
  const unknown = { ...health, areaEntries: false, healthDays: false, healthSupportUntil: 0 };
  assert.ok(devices({ devices: [unknown, { ...health, healthSupportUntil: Date.UTC(2027, 0, 31) }] }));
  assert.ok(!devices({ devices: [{ ...unknown, trusted: false }] }));
  assert.ok(!devices({ devices: [{ ...unknown, areaEntries: true }] }));
  assert.ok(!devices({ devices: [{ ...unknown, healthSupportUntil: Date.UTC(2027, 0, 31) }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, healthSupportUntil: 0 }] }));
  for (const invalid of [0, -1, 1, 'true', null]) {
    assert.ok(!devices({ devices: [{ ...health, healthSupportUntil: invalid }] }));
  }
  assert.ok(devices({ devices: [{ ...health, workoutSessions: true }] }));
  assert.ok(!devices({ devices: [{ ...health, workoutSessions: 1 }] }));
  assert.ok(!devices({ devices: [{ ...health, healthDays: false, workoutSessions: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, workoutSessions: false }] }));
  assert.ok(devices({ devices: [{ ...entry, areaEntries: false, healthDays: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, areaEntries: true, healthDays: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, healthDays: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, areaEntries: false, healthDays: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, areaEntries: true, healthDays: 'true' }] }));
  assert.ok(devices({ devices: [{ ...entry, appRules: true }] }));
  assert.ok(devices({ devices: [{ ...entry, trusted: true, appRules: false, accountSync: true }] }));
  assert.ok(devices({ devices: [{ ...entry, trusted: true, appRules: false, accountSync: true, areaEntries: true }] }));
  assert.ok(devices({ devices: [{ ...entry, trusted: true, areaEntries: true, goals: true }] }));
  assert.ok(devices({ devices: [{ ...entry, areaEntries: false, goals: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, areaEntries: true, goals: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, goals: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, areaEntries: false, goals: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, areaEntries: true, goals: 1 }] }));
  const compatible = { ...entry, trusted: true, areaEntries: true, goals: true, reminders: true };
  assert.ok(devices({ devices: [compatible] }));
  assert.ok(devices({ devices: [{ ...entry, areaEntries: false, goals: false, reminders: false }] }));
  assert.ok(!devices({ devices: [{ ...compatible, trusted: false }] }));
  assert.ok(!devices({ devices: [{ ...compatible, areaEntries: false }] }));
  assert.ok(!devices({ devices: [{ ...compatible, goals: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, areaEntries: true, reminders: true }] }));
  assert.ok(!devices({ devices: [{ ...compatible, reminders: 'true' }] }));
  assert.ok(devices({ devices: [{ ...compatible, alarms: true, counter: true }] }));
  for (const feature of ['alarms', 'counter']) {
    const enabled = { ...compatible, [feature]: true };
    assert.ok(devices({ devices: [enabled, { ...compatible, [feature]: false }] }));
    for (const dependency of ['trusted', 'areaEntries', 'goals', 'reminders']) {
      assert.ok(!devices({ devices: [{ ...enabled, [dependency]: false }] }));
    }
    assert.ok(!devices({ devices: [{ ...entry, trusted: true, areaEntries: true, goals: true, [feature]: true }] }));
    assert.ok(!devices({ devices: [{ ...compatible, [feature]: 'true' }] }));
  }
  assert.ok(!devices({ devices: [{ ...compatible, counter: 1 }] }));
  assert.ok(!devices({ devices: [{ ...compatible, counter: true, emoji: '⭐' }] }));
  const relationships = { ...compatible, counter: true, relationships: true };
  assert.ok(devices({ devices: [relationships, { ...relationships, relationships: false }] }));
  for (const dependency of ['trusted', 'areaEntries', 'goals', 'reminders', 'counter']) {
    assert.ok(!devices({ devices: [{ ...relationships, [dependency]: false }] }));
  }
  assert.ok(!devices({ devices: [{ ...compatible, relationships: true }] }));
  assert.ok(!devices({ devices: [{ ...relationships, relationships: 'true' }] }));
  assert.ok(!devices({ devices: [{ ...relationships, count: 3 }] }));
  assert.ok(devices({ devices: [{ ...entry, trusted: true, attachments: true }, { ...entry, attachments: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, attachments: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, attachments: 'true' }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, attachments: true, filename: 'voice.m4a' }] }));
  assert.ok(devices({ devices: [{ ...entry, trusted: true, noteFolders: true }, { ...entry, noteFolders: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, noteFolders: true }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, noteFolders: 'private' }] }));
  const sorting = { ...entry, trusted: true, noteFolders: true, noteSort: true };
  assert.ok(devices({ devices: [sorting, { ...entry, noteFolders: false, noteSort: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, noteSort: true }] }));
  assert.ok(!devices({ devices: [{ ...sorting, noteFolders: false }] }));
  assert.ok(!devices({ devices: [{ ...sorting, trusted: false }] }));
  assert.ok(!devices({ devices: [{ ...sorting, noteSort: 'manual' }] }));
  const colors = { ...entry, trusted: true, noteFolders: true, noteFolderColors: true };
  assert.ok(devices({ devices: [colors, { ...sorting, noteFolderColors: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, noteFolderColors: true }] }));
  assert.ok(!devices({ devices: [{ ...colors, noteFolders: false }] }));
  assert.ok(!devices({ devices: [{ ...colors, trusted: false }] }));
  assert.ok(!devices({ devices: [{ ...colors, noteFolderColors: 2 }] }));
  assert.ok(!devices({ devices: [{ ...colors, color: 2 }] }));
  const preferences = { ...entry, trusted: true, preferences: true };
  assert.ok(devices({ devices: [preferences, { ...entry, preferences: false }] }));
  assert.ok(!devices({ devices: [{ ...entry, preferences: true }] }));
  for (const invalid of [null, 'true', 1, { theme: 'dark', language: 'uk' }]) {
    assert.ok(!devices({ devices: [{ ...preferences, preferences: invalid }] }));
  }
  const stats = { ...preferences, statsPreferences: true };
  assert.ok(devices({ devices: [stats, { ...stats, holidayPreferences: true },
    { ...entry, preferences: false, statsPreferences: false }] }));
  assert.ok(!devices({ devices: [{ ...stats, trusted: false }] }));
  for (const value of [true, false]) {
    assert.ok(!devices({ devices: [{ ...entry, trusted: true, statsPreferences: value }] }));
  }
  for (const invalid of [null, 'true', 1, { metrics: ['timer', 'goals'] }]) {
    assert.ok(!devices({ devices: [{ ...preferences, statsPreferences: invalid }] }));
  }
  assert.ok(!devices({ devices: [{ ...preferences, preferences: false, statsPreferences: true }] }));
  const holidays = { ...preferences, holidayPreferences: true };
  assert.ok(devices({ devices: [holidays, { ...preferences, holidayPreferences: false },
    { ...entry, preferences: false, holidayPreferences: false }] }));
  assert.ok(!devices({ devices: [{ ...holidays, trusted: false }] }));
  assert.ok(!devices({ devices: [{ ...holidays, preferences: false }] }));
  for (const value of [true, false]) {
    assert.ok(!devices({ devices: [{ ...entry, trusted: true, holidayPreferences: value }] }));
  }
  for (const invalid of [null, 'true', 1, { enabled: true, region: 'PL' }]) {
    assert.ok(!devices({ devices: [{ ...preferences, holidayPreferences: invalid }] }));
  }
  for (const field of ['theme', 'language', 'holidayThemesEnabled', 'holidayCalendarRegion', 'metrics']) {
    assert.ok(!devices({ devices: [{ ...preferences, [field]: 'private' }] }));
  }
  for (const categories of ['v1', 'v1.0123456789abcdef0123456789abcdef']) {
    assert.ok(category(categories));
    assert.ok(devices({ devices: [{ ...entry, trusted: true, categories }] }));
    assert.ok(!devices({ devices: [{ ...entry, categories }] }));
  }
  for (const categories of [true, false, null, 1, 'v2', 'v1.', 'v1.' + 'f'.repeat(31),
    'v1.' + 'a'.repeat(33), 'v1.' + 'A'.repeat(32), 'v1x' + 'a'.repeat(32), { notes: true }, ['notes']]) {
    assert.ok(!category(categories));
    assert.ok(!devices({ devices: [{ ...entry, trusted: true, categories }] }));
  }
  assert.ok(!devices({ devices: [{ ...entry, trusted: true, categories: 'v1', selected: ['notes'] }] }));
  assert.ok(!devices({ devices: [{ ...entry, areaEntries: 'true' }] }));
  assert.ok(!devices({ devices: [{ ...entry, accountSync: 1 }] }));
  assert.ok(!devices({ devices: [{ ...entry, appRules: 1 }] }));
  assert.ok(!devices({ devices: [{ ...entry, privateKey: publicKey }] }));
  assert.ok(!devices({ devices: [{ ...entry, trusted: 1 }] }));
  assert.ok(!schema('Devices')({ devices: [entry] }));
  for (const [path, fields] of [['/v1/trust', { publicKey }], ['/v1/trust/account', { publicKey }],
    ['/v1/trust/approve', { deviceId, publicKey }]] as const) {
    const operation = paths[path]?.post;
    assert.ok(operation?.responses?.['409']);
    const body = operation.requestBody;
    assert.ok(body && 'content' in body);
    const validate = ajv.compile(body.content['application/json']?.schema as SchemaObject);
    assert.ok(validate(fields));
    assert.ok(!validate({ ...fields, code: '123456789012' }));
    assert.ok(!validate({ ...fields, deviceId: 'x' }));
    for (const key of ['A'.repeat(43), 'B'.repeat(43), publicKey + '=', publicKey.slice(1), null]) {
      assert.ok(!validate({ ...fields, publicKey: key }));
    }
  }
  assert.ok(!schema('TrustApproval')({ publicKey }));
  assert.ok(!schema('TrustEnrollment')({ publicKey, deviceId }));
});

test('rotation uses one refresh token in JSON and returns an entirely new grant', () => {
  const paths = api.paths!;
  const issue = paths['/v1/session/refresh-token']?.post;
  assert.ok(issue?.responses?.['409']);
  const first = issue.responses['200'];
  assert.ok(first && 'content' in first);
  const validateFirst = ajv.compile(first.content?.['application/json']?.schema as SchemaObject);
  const rotation = paths['/v1/session/rotate']?.post;
  const request = rotation?.requestBody;
  const response = rotation?.responses?.['200'];
  assert.ok(request && 'content' in request);
  assert.ok(response && 'content' in response);
  const validateRequest = ajv.compile(request.content['application/json']?.schema as SchemaObject);
  const validateGrant = ajv.compile(response.content?.['application/json']?.schema as SchemaObject);
  const refreshToken = Buffer.alloc(32, 3).toString('base64url');
  const id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const grant = { token: Buffer.alloc(32, 8).toString('base64url'), sessionId: id, deviceId: id,
    profileId: id, expiresAt: '2026-12-20T12:00:00.000Z' };
  for (const validate of [validateFirst, validateRequest]) {
    assert.ok(validate({ refreshToken }));
    assert.ok(!validate({ refreshToken, ...grant }));
    assert.ok(!validate({ refreshToken: 'B'.repeat(43) }));
    assert.ok(!validate({ token: refreshToken }));
  }
  assert.ok(validateGrant({ ...grant, refreshToken }));
  assert.ok(!validateGrant({ ...grant }));
  assert.ok(!validateGrant({ ...grant, refreshToken, privateKey: 'never' }));
  assert.ok(!schema('AuthResult')({ ...grant, refreshToken }));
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
    ['provider', 'state', 'code', 'error']);
  const mode = paths['/v1/auth/start']?.post?.parameters?.[0];
  assert.ok(mode && 'name' in mode && mode.name === 'X-Denoti-Return' && mode.in === 'header');
  const redirect = callback?.get?.responses?.['303'];
  assert.ok(redirect && 'headers' in redirect && redirect.headers?.Location);
  const location = redirect.headers.Location;
  assert.ok('schema' in location && location.schema);
  const validLocation = ajv.compile(location.schema as SchemaObject);
  const prefix = 'app.denoti.journal:/auth/callback?state=' + valid.state + '&';
  assert.ok(validLocation(prefix + 'code=' + valid.state));
  assert.ok(validLocation(prefix + 'error=access_denied'));
  assert.ok(!validLocation(prefix + 'code=ABCDEF123456'));
  assert.ok(!validLocation('https://example.org/' + prefix + 'code=' + valid.state));
  assert.equal(callback?.post?.responses?.['303'], undefined);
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
  assert.ok(flow({ ...browser, returnMode: 'app' }));
  assert.ok(!flow({ ...browser, returnMode: 'unknown' }));
  assert.ok(!flow({ ...android, returnMode: 'app' }));
  assert.ok(!flow({ ...android, ...browser }));
  assert.ok(!flow({ ...browser, url: 'http://accounts.google.com' }));
  const finish = schema('AuthFinish');
  const common = { flowId: proof, verifier: proof };
  const code = 'ABCDEF123456';
  const idToken = 'synthetic.google.jwt';
  assert.ok(finish({ ...common, code }));
  assert.ok(finish({ ...common, code: proof }));
  assert.ok(!finish({ ...common, code: proof + '=' }));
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
