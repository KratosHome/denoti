import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { test, type TestContext } from 'node:test';
import { Pool } from 'pg';
import { buildApp } from '../src/app.js';
import { migrate } from '../src/store.js';
import { PostgresSupportReceipts, type Support, type SupportReceipts } from '../src/support.js';
import { noTrust } from './trust_fixture.js';

const url = '/v1/support/messages';
const sample = { id: randomUUID(), topic: 'bug', message: 'Зникає рядок 🐞\nДругий рядок' };
const device = { platform: 'ios', version: '0.1.0+116' };

function memoryReceipts(): SupportReceipts {
  const ids = new Map<string, 'sent' | 'unknown'>();
  return {
    async claim(id) {
      const existing = ids.get(id);
      if (existing) return existing;
      ids.set(id, 'unknown');
      return 'new';
    },
    async status(id) { return ids.get(id) ?? 'unknown'; },
    async confirm(id) { ids.set(id, 'sent'); },
    async release(id) { ids.delete(id); },
  };
}

async function setup(t: TestContext, send?: Support['send'], receipts = memoryReceipts()) {
  async function fail(): Promise<never> { throw new Error('Unexpected account access'); }
  const app = await buildApp({
    ...noTrust, authenticate: fail, signIn: fail, link: fail, devices: fail,
    providers: fail, revoke: fail, active: fail,
  }, {}, { support: send ? { send, receipts } : undefined, trustLoopbackProxy: true });
  t.after(() => app.close());
  const post = (payload: object | string = sample, headers: Record<string, string> = {}, ip = '192.0.2.1') =>
    app.inject({ method: 'POST', url, payload, remoteAddress: '127.0.0.1',
      headers: { 'content-type': 'application/json', 'x-forwarded-for': ip, ...headers } });
  return { app, post };
}

test('support includes only the explicitly supplied fields, without account access', async t => {
  const messages: string[] = [];
  const { app, post } = await setup(t, async text => { messages.push(text); return 'sent'; });
  const sent = await post({ ...sample, message: '  ' + sample.message + '  ' });
  assert.equal(sent.statusCode, 200);
  assert.equal(sent.headers['cache-control'], 'no-store');
  assert.deepEqual(sent.json(), { status: 'sent' });
  assert.equal(messages[0], 'Denoti · Підтримка\n№ ' + sample.id + '\nТема · Помилка\n\n' + sample.message);
  const id = randomUUID();
  await post({ ...sample, id, device, contact: 'test@example.org', topic: 'idea' });
  assert.equal(messages[1], 'Denoti · Підтримка\n№ ' + id + '\nТема · Ідея\nКонтакт · test@example.org\n' +
    'Пристрій · ios · 0.1.0+116\n\n' + sample.message);
  await post({ ...sample, id: randomUUID(), topic: 'question', contact: '@denoti_test', message: '🐞'.repeat(1000) });
  assert.ok(messages[2]?.includes('Тема · Питання\nКонтакт · @denoti_test'));
  assert.equal((await app.inject(url)).statusCode, 404);
  assert.deepEqual(app.syncTotals(), {});
});

test('invalid fields, sensitive headers, wrong media types and oversized bodies never reach Telegram', async t => {
  let calls = 0;
  const { app, post } = await setup(t, async () => { calls++; return 'sent'; });
  const invalid = [
    {}, null, [], { ...sample, id: 'not-a-uuid' }, { ...sample, topic: 'other' }, { ...sample, topic: 'toString' },
    { ...sample, topic: ['idea'] }, { ...sample, message: '   ' }, { ...sample, message: true },
    { ...sample, message: '🐞'.repeat(1001) }, { ...sample, message: '\ud800' },
    { ...sample, message: 'x\u0000y' }, { ...sample, chat_id: 1 }, { ...sample, attachment: 'photo' },
    { ...sample, contact: '@name' }, { ...sample, contact: 'a'.repeat(160) + '@example.org' },
    { ...sample, contact: 'not-an-email' }, { ...sample, contact: 'x@y.net\nb@y.net' },
    { ...sample, device: {} }, { ...sample, device: { ...device, log: 'private' } },
    { ...sample, device: { ...device, version: 'invalid' } }, { ...sample, device: { ...device, platform: 'web' } },
  ];
  for (const [i, value] of invalid.entries()) {
    const r = await post(JSON.stringify(value), {}, '192.0.2.' + (i + 2));
    assert.equal(r.statusCode, 400);
    assert.deepEqual(r.json(), { status: 'invalid' });
  }
  for (const [name, expected] of [['authorization', 400], ['cookie', 400], ['proxy-authorization', 400],
    ['origin', 403], ['sec-fetch-site', 403]] as const) {
    const r = await post(sample, { [name]: 'private' });
    assert.equal(r.statusCode, expected);
    assert.ok(!r.body.includes('private'));
  }
  assert.equal((await post('a'.repeat(16385), {}, '203.0.113.1')).statusCode, 413);
  assert.equal((await post('{}', { 'content-type': 'text/plain' }, '203.0.113.1')).statusCode, 415);
  assert.equal((await post('{', {}, '203.0.113.1')).statusCode, 400);
  assert.equal((await app.inject({ method: 'POST', url: url + '?test', payload: sample })).statusCode, 400);
  assert.equal(calls, 0);
});

test('concurrent submissions and repeated successful submissions deliver one message', async t => {
  let release!: () => void;
  const pending = new Promise<void>(resolve => { release = resolve; });
  let started!: () => void;
  const sending = new Promise<void>(resolve => { started = resolve; });
  let calls = 0;
  const { post } = await setup(t, async () => { calls++; started(); await pending; return 'sent'; });
  const first = post().then(r => r);
  await sending;
  try {
    const second = await post();
    assert.equal(second.statusCode, 202);
    assert.deepEqual(second.json(), { status: 'unknown' });
  } finally {
    release();
  }
  assert.equal((await first).statusCode, 200);
  assert.deepEqual((await post()).json(), { status: 'sent' });
  assert.equal(calls, 1);
});

test('only a definite rejection permits a retry, unknown delivery stays reserved across restarts', async t => {
  const receipts = memoryReceipts();
  let calls = 0;
  const { post } = await setup(t, async () => {
    calls++;
    if (calls === 1) return 'limited';
    if (calls === 2) return 'unavailable';
    throw new Error('PRIVATE-TEXT');
  }, receipts);
  assert.equal((await post()).statusCode, 429);
  assert.equal((await post()).statusCode, 503);
  assert.deepEqual((await post()).json(), { status: 'unknown' });
  const restart = await setup(t, async () => { calls++; return 'sent'; }, receipts);
  assert.equal((await restart.post()).statusCode, 202);
  assert.equal(calls, 3);
});

test('missing configuration and receipt storage errors fail closed without leaking details', async t => {
  const disabled = await setup(t);
  assert.equal((await disabled.post()).statusCode, 503);
  const receipts = memoryReceipts();
  let calls = 0;
  const { post } = await setup(t, async () => { calls++; return 'sent'; }, receipts);
  const claim = receipts.claim;
  receipts.claim = async () => { throw new Error('PRIVATE-DB'); };
  assert.deepEqual((await post()).json(), { status: 'unavailable' });
  assert.equal(calls, 0);
  receipts.claim = claim;
  receipts.confirm = async () => { throw new Error('PRIVATE-DB'); };
  assert.deepEqual((await post()).json(), { status: 'unknown' });
  assert.equal((await post()).statusCode, 202);
  assert.equal(calls, 1);
});

test('status checks accept only an ID and never reserve it or send Telegram messages', async t => {
  const receipts = memoryReceipts();
  let calls = 0;
  const { app, post } = await setup(t, async () => { calls++; return 'sent'; }, receipts);
  const id = sample.id;
  const status = (payload: object, ip = '203.0.113.1') => app.inject({ method: 'POST',
    url: url + '/status', payload, remoteAddress: '127.0.0.1', headers: { 'x-forwarded-for': ip } });
  const unseen = await status({ id });
  assert.equal(unseen.statusCode, 202);
  assert.deepEqual(unseen.json(), { status: 'unknown' });
  assert.equal((await status({ id, message: 'private' })).statusCode, 400);
  assert.equal((await status({ id: 'invalid' })).statusCode, 400);
  const pending = randomUUID();
  assert.equal(await receipts.claim(pending), 'new');
  assert.equal((await status({ id: pending })).statusCode, 202);
  assert.equal(calls, 0);
  assert.equal((await post()).statusCode, 200);
  const done = await status({ id });
  assert.equal(done.statusCode, 200);
  assert.deepEqual(done.json(), { status: 'sent' });
  assert.equal((await post({ ...sample, id: randomUUID() }, {}, '203.0.113.1')).statusCode, 429);
  assert.equal(calls, 1);
  const disabled = await setup(t);
  const noConfig = await disabled.app.inject({ method: 'POST', url: url + '/status', payload: { id } });
  assert.equal(noConfig.statusCode, 503);
});

test('per-IP and shared support rate limits do not spend the session budget', async t => {
  let calls = 0;
  const { post, app } = await setup(t, async () => { calls++; return 'sent'; });
  for (let n = 0; n < 20; n++) {
    const ip = '203.0.113.' + (1 + Math.floor(n / 5));
    assert.equal((await post({ ...sample, id: randomUUID() }, {}, ip)).statusCode, 200);
    if (n === 4) {
      const limited = await post(sample, {}, ip);
      assert.equal(limited.statusCode, 429);
      assert.deepEqual(limited.json(), { status: 'limited' });
    }
  }
  assert.equal((await post()).statusCode, 429);
  assert.equal(calls, 20);
  assert.equal((await app.inject('/v1/me')).statusCode, 401);
  assert.equal((await app.inject('/healthz')).statusCode, 200);
});

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;
test('PostgreSQL persists only ID, time and delivery state, expiring after 24 hours', {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
}, async t => {
  const pool = new Pool({ connectionString, max: 2 });
  const id = randomUUID();
  t.after(async () => {
    try {
      await pool.query('DELETE FROM denoti.support_receipts WHERE id = $1', [id]);
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);
  const ddl = await readFile('deploy/support-receipts.sql', 'utf8');
  await pool.query(ddl);
  await pool.query(ddl);
  const a = new PostgresSupportReceipts(pool);
  const b = new PostgresSupportReceipts(pool);
  assert.deepEqual((await Promise.all([a.claim(id), b.claim(id)])).sort(), ['new', 'unknown']);
  await a.confirm(id);
  assert.equal(await b.status(id), 'sent');
  assert.equal(await b.claim(id), 'sent');
  await b.release(id);
  const result = await pool.query('SELECT * FROM denoti.support_receipts WHERE id = $1', [id]);
  assert.deepEqual(result.fields.map(f => f.name).sort(), ['created_at', 'id', 'sent']);
  assert.equal(result.rows[0].sent, true);
  const expire = () => pool.query(
    "UPDATE denoti.support_receipts SET created_at = now() - interval '25 hours' WHERE id = $1", [id]);
  await expire();
  assert.equal(await a.status(id), 'unknown');
  assert.equal(await a.claim(id), 'new');
  await a.release(id);
  assert.equal(await b.claim(id), 'new');
  await expire();
  await a.purge();
  assert.equal((await pool.query('SELECT id FROM denoti.support_receipts WHERE id = $1', [id])).rowCount, 0);
});
