import assert from 'node:assert/strict';
import { test, type TestContext } from 'node:test';
import { buildApp } from '../src/app.js';
import { noTrust } from './trust_fixture.js';

const url = '/v1/analytics/sync';
const sample = { version: '0.1.0+40', platform: 'ios', result: 'success' };
const privateText = 'SYNTHETIC-PRIVATE-DIARY-CONTENT';
const token = 'K'.repeat(43);

async function setup(t: TestContext) {
  let databaseCalls = 0;
  async function fail(): Promise<never> {
    databaseCalls++;
    throw new Error(privateText);
  }
  const app = await buildApp({
    ...noTrust, authenticate: fail, signIn: fail, link: fail, devices: fail,
    providers: fail, revoke: fail, active: fail,
  });
  t.after(() => app.close());
  const post = (payload: object | string, headers: Record<string, string> = {}, query = '') =>
    app.inject({ method: 'POST', url: url + query, headers: { 'content-type': 'application/json', ...headers }, payload });
  return { app, post, databaseCalls: () => databaseCalls };
}

test('only process-local aggregate totals survive the request and the API cannot read them', async t => {
  const { app, post, databaseCalls } = await setup(t);
  assert.deepEqual(app.syncTotals(), {});
  for (const report of [sample, sample, { ...sample, platform: 'macos' },
    { ...sample, result: 'unavailable' }, { ...sample, result: 'unauthorized', version: '1.0.0+41' }]) {
    const r = await post(report);
    assert.equal(r.statusCode, 204);
    assert.equal(r.body, '');
    assert.equal(r.headers['cache-control'], 'no-store');
    for (const key of ['set-cookie', 'location', 'x-ratelimit-remaining', 'access-control-allow-origin']) {
      assert.equal(r.headers[key], undefined);
    }
  }
  const totals = app.syncTotals();
  assert.deepEqual(totals, {
    '0.1.0+40/ios/success': 2,
    '0.1.0+40/macos/success': 1,
    '0.1.0+40/ios/unavailable': 1,
    '1.0.0+41/ios/unauthorized': 1,
  });
  totals['0.1.0+40/ios/success'] = 0;
  assert.equal(app.syncTotals()['0.1.0+40/ios/success'], 2);
  assert.equal((await app.inject(url)).statusCode, 404);
  assert.deepEqual((await app.inject('/healthz')).json(), { status: 'ok' });
  assert.equal(databaseCalls(), 0);
  await app.close();
  assert.deepEqual(app.syncTotals(), {});
});

test('extra fields, oversized bodies, browser requests, credentials and error details stay out of totals and logs', async t => {
  const { app, post, databaseCalls } = await setup(t);
  const stdout = t.mock.method(process.stdout, 'write');
  const stderr = t.mock.method(process.stderr, 'write');
  for (const patch of [{ email: privateText }, { log: privateText }, { timestamp: 1 }, { deviceId: token },
    { platform: 'web' }, { platform: ['ios'] }, { version: '0.1.0+040' }, { version: '0001.1.0+4' },
    { version: '10000.0.0+4' }, { version: '0.1.0+1 ' }, { version: '0.1.0' }, { version: privateText },
    { result: privateText }, { result: 1 }, { result: null }]) {
    const r = await post({ ...sample, ...patch });
    assert.equal(r.statusCode, 400);
    assert.deepEqual(r.json(), { error: 'bad_request' });
  }
  for (const body of [{}, [], 'null', { platform: 'ios', result: 'success' }, '{"version":"' + privateText]) {
    const r = await post(body);
    assert.equal(r.statusCode, 400);
    assert.deepEqual(r.json(), { error: 'bad_request' });
  }
  for (const [key, value, status] of [
    ['authorization', 'Bearer ' + token, 400], ['cookie', 'secret=' + privateText, 400],
    ['origin', 'https://example.invalid', 403], ['sec-fetch-site', 'same-origin', 403],
    ['content-type', 'text/plain', 415],
  ] as const) {
    const r = await post(JSON.stringify(sample), { [key]: value });
    assert.equal(r.statusCode, status);
    assert.deepEqual(r.json(), { error: status === 403 ? 'forbidden' : 'bad_request' });
  }
  assert.equal((await post(sample, {}, '?note=' + privateText)).statusCode, 400);
  assert.equal((await post(privateText.repeat(10))).statusCode, 413);
  assert.deepEqual(app.syncTotals(), {});
  assert.equal(databaseCalls(), 0);
  const error = await app.inject({ url: '/v1/me', headers: { authorization: 'Bearer ' + token } });
  assert.equal(databaseCalls(), 1);
  assert.equal(error.statusCode, 503);
  assert.deepEqual(error.json(), { error: 'unavailable' });
  for (const stream of [stdout, stderr]) {
    for (const call of stream.mock.calls) {
      assert.ok(!String(call.arguments[0]).includes(privateText));
      assert.ok(!String(call.arguments[0]).includes(token));
    }
  }
});

test('the next UTC midnight clears counters even if the event loop delays the timer', async t => {
  const { app, post } = await setup(t);
  t.mock.timers.enable({ apis: ['Date', 'setTimeout'], now: Date.parse('2026-12-20T23:59:59.000Z') });
  assert.equal((await post(sample)).statusCode, 204);
  t.mock.timers.tick(999);
  assert.equal(app.syncTotals()['0.1.0+40/ios/success'], 1);
  t.mock.timers.tick(1);
  assert.deepEqual(app.syncTotals(), {});
  assert.equal((await post(sample)).statusCode, 204);
  t.mock.timers.setTime(Date.parse('2026-12-22T00:00:00.000Z'));
  assert.equal((await post(sample)).statusCode, 204);
  assert.deepEqual(app.syncTotals(), { '0.1.0+40/ios/success': 1 });
});

test('one shared request budget and a hard cardinality limit bound anonymous counters', async t => {
  const { app, post } = await setup(t);
  t.mock.timers.enable({ apis: ['Date'], now: Date.parse('2026-12-20T12:00:00.000Z') });
  const report = (i: number) => ({ ...sample, version: '0.1.0+' + i });
  for (let i = 0; i < 600; i++) assert.equal((await post(report(i))).statusCode, 204);
  const limited = await app.inject({ method: 'POST', url, payload: sample, remoteAddress: '192.0.2.17' });
  assert.equal(limited.statusCode, 429);
  assert.equal(limited.headers['x-ratelimit-remaining'], undefined);
  assert.equal((await app.inject('/healthz')).statusCode, 200);
  t.mock.timers.tick(60_001);
  for (let i = 600; i < 1024; i++) assert.equal((await post(report(i))).statusCode, 204);
  assert.equal((await post(report(1024))).statusCode, 429);
  assert.equal((await post(report(0))).statusCode, 204);
  assert.equal(Object.keys(app.syncTotals()).length, 1024);
});
