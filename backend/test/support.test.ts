import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { test, type TestContext } from 'node:test';
import { Pool } from 'pg';
import { buildApp } from '../src/app.js';
import { migrate } from '../src/store.js';
import { PostgresSupportReceipts, supportNetwork } from '../src/support_receipts.js';
import type { Support, SupportReceipts } from '../src/support.js';
import { jpeg, paddedScreenshot } from './support_screenshot_fixture.js';
import { noTrust } from './trust_fixture.js';

const url = '/v1/support/messages';
const sample = { id: randomUUID(), topic: 'bug', message: 'Зникає рядок 🐞\nДругий рядок' };
const device = { platform: 'ios', version: '0.1.0+116' };

function memoryReceipts(): SupportReceipts {
  const ids = new Map<string, 'sent' | 'unknown'>();
  const networks = new Map<string, string>();
  return {
    async claim(id, network) {
      const existing = ids.get(id);
      if (existing) return existing;
      if ([...networks.values()].filter(n => n === network).length >= 5) return 'daily_limit';
      networks.set(id, network);
      ids.set(id, 'unknown');
      return 'new';
    },
    async status(id) { return ids.get(id) ?? 'unknown'; },
    async confirm(id) { ids.set(id, 'sent'); },
    async release(id) { ids.delete(id); networks.delete(id); },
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

test('large screenshots have their own size limit but share receipts and rate limits with text', async t => {
  const delivered: { text: string; size?: number }[] = [];
  const { app, post } = await setup(t, async (text, image) => {
    delivered.push({ text, size: image?.length });
    return 'sent';
  });
  const payload = { ...sample, screenshot: paddedScreenshot(2 * 1024 * 1024) };
  const submit = () => app.inject({ method: 'POST', url: url + '/screenshot', payload, remoteAddress: '192.0.2.1' });
  assert.equal((await post(payload, {}, '192.0.2.2')).statusCode, 413);
  const sent = await submit();
  assert.equal(sent.statusCode, 200);
  assert.equal(sent.headers['cache-control'], 'no-store');
  assert.deepEqual(sent.json(), { status: 'sent' });
  const status = () => app.inject({
    method: 'POST', url: url + '/status', payload: { id: sample.id }, remoteAddress: '192.0.2.1',
  });
  assert.deepEqual((await status()).json(), { status: 'sent' });
  assert.equal((await submit()).statusCode, 200);
  assert.equal((await post()).statusCode, 200);
  assert.equal((await status()).statusCode, 200);
  assert.equal((await submit()).statusCode, 200);
  assert.equal((await post()).statusCode, 200);
  assert.equal((await submit()).statusCode, 429);
  assert.equal(delivered.length, 1);
  assert.equal(delivered[0]?.text, 'Denoti · Підтримка\n№ ' + sample.id + '\nТема · Помилка\n\n' + sample.message);
  assert.ok(delivered[0]?.size && delivered[0].size < 1024);
});

test('invalid screenshots and unexpected metadata are rejected before reserving an ID', async t => {
  const receipts = memoryReceipts();
  let calls = 0;
  receipts.claim = async () => { calls++; return 'new'; };
  const { app } = await setup(t, async () => 'sent', receipts);
  const photo = { ...sample, screenshot: jpeg.toString('base64') };
  const invalid = [sample, { ...photo, filename: 'private.jpg' }, { ...photo, screenshot: 'invalid' },
    { ...photo, screenshot: [photo.screenshot] }, { ...photo, message: '🐞'.repeat(351) }];
  for (const payload of invalid) {
    const result = await app.inject({ method: 'POST', url: url + '/screenshot', payload });
    assert.equal(result.statusCode, 400);
    assert.deepEqual(result.json(), { status: 'invalid' });
  }
  const send = (payload: object, headers = {}) => app.inject({
    method: 'POST', url: url + '/screenshot', payload, remoteAddress: '192.0.2.4', headers,
  });
  assert.equal((await send(photo, { authorization: 'private' })).statusCode, 400);
  assert.equal((await send(photo, { origin: 'https://example.org' })).statusCode, 403);
  assert.equal((await send({ ...photo, screenshot: 'A'.repeat(3 * 1024 * 1024) })).statusCode, 413);
  assert.equal(calls, 0);
});

test('invalid images spend the upload budget without reserving messages or blocking text', async t => {
  let sent = 0;
  const { app, post } = await setup(t, async () => { sent++; return 'sent'; });
  for (let i = 0; i <= 20; i++) {
    const response = await app.inject({
      method: 'POST', url: url + '/screenshot', remoteAddress: '198.51.100.' + (i + 1),
      payload: { ...sample, screenshot: Buffer.from('not an image').toString('base64') },
    });
    assert.equal(response.statusCode, i < 20 ? 400 : 429);
  }
  assert.equal(sent, 0);
  assert.equal((await post()).statusCode, 200);
  assert.equal(sent, 1);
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
  assert.equal(await receipts.claim(pending, 'test'), 'new');
  assert.equal((await status({ id: pending })).statusCode, 202);
  assert.equal(calls, 0);
  assert.equal((await post()).statusCode, 200);
  const done = await status({ id });
  assert.equal(done.statusCode, 200);
  assert.deepEqual(done.json(), { status: 'sent' });
  assert.equal((await status({ id })).statusCode, 429);
  assert.equal(calls, 1);
  assert.equal((await post({ ...sample, id: randomUUID() }, {}, '203.0.113.1')).statusCode, 200);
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

test('text and photos share five deliveries per network across API restarts', async t => {
  let calls = 0;
  const receipts = memoryReceipts();
  const start = () => setup(t, async () => { calls++; return 'sent'; }, receipts);
  const first = await start();
  const ip = '2001:db8:1:2::1';
  const photo = { ...sample, screenshot: jpeg.toString('base64') };
  const upload = (server: typeof first, address: string, id: string) => server.app.inject({
    method: 'POST', url: url + '/screenshot', payload: { ...photo, id }, remoteAddress: address,
    headers: { 'x-forwarded-for': '192.0.2.88' },
  });
  assert.equal((await upload(first, ip, sample.id)).statusCode, 200);
  for (let i = 0; i < 4; i++) {
    assert.equal((await first.post({ ...sample, id: randomUUID() }, {}, ip)).statusCode, 200);
  }
  const next = await start();
  const same = '2001:db8:1:2::99';
  const id = randomUUID();
  for (const response of [await next.post({ ...sample, id }, {}, same), await upload(next, same, id)]) {
    assert.equal(response.statusCode, 429);
    assert.deepEqual(response.json(), { status: 'daily_limit' });
  }
  assert.deepEqual((await next.post(sample, {}, same)).json(), { status: 'sent' });
  assert.equal(calls, 5);
  assert.equal((await upload(next, '2001:db8:1:3::1', id)).statusCode, 200);
  assert.equal(calls, 6);
  assert.equal(supportNetwork('192.0.2.1'), supportNetwork('::ffff:192.0.2.1'));
  assert.notEqual(supportNetwork('192.0.2.1'), supportNetwork('192.0.2.2'));
});

const connectionString = process.env.DENOTI_TEST_DATABASE_URL;
test('PostgreSQL reserves five slots atomically and expires network tags with delivery state', {
  skip: !connectionString && 'Set DENOTI_TEST_DATABASE_URL to a disposable database',
}, async t => {
  const pool = new Pool({ connectionString, max: 2 });
  const id = randomUUID();
  const more = Array.from({ length: 8 }, () => randomUUID());
  t.after(async () => {
    try {
      await pool.query('DELETE FROM denoti.support_receipts WHERE id = ANY($1::uuid[])', [[id, ...more]]);
    } finally {
      await pool.end();
    }
  });
  await migrate(pool);
  const ddl = await readFile('deploy/support-receipts.sql', 'utf8');
  await pool.query(ddl);
  await pool.query(ddl);
  const key = randomUUID();
  const network = supportNetwork('192.0.2.1');
  const a = new PostgresSupportReceipts(pool, key);
  const b = new PostgresSupportReceipts(pool, key);
  await a.prepare();
  await b.prepare();
  assert.deepEqual((await Promise.all([a.claim(id, network), b.claim(id, network)])).sort(), ['new', 'unknown']);
  await a.confirm(id);
  assert.equal(await b.status(id), 'sent');
  const claims = await Promise.all(more.map((uuid, i) => (i % 2 ? a : b).claim(uuid, network)));
  assert.equal(claims.filter(x => x === 'new').length, 4);
  assert.equal(claims.filter(x => x === 'daily_limit').length, 4);
  assert.equal(await b.claim(id, network), 'sent');
  const refused = more[claims.indexOf('daily_limit')]!;
  assert.equal(await b.claim(refused, supportNetwork('192.0.2.2')), 'new');
  await b.release(id);
  const result = await pool.query('SELECT * FROM denoti.support_receipts WHERE id = $1', [id]);
  assert.deepEqual(result.fields.map(f => f.name).sort(), ['created_at', 'id', 'sender_tag', 'sent']);
  assert.equal(result.rows[0].sender_tag.length, 32);
  assert.equal(result.rows[0].sent, true);
  const expire = () => pool.query(
    "UPDATE denoti.support_receipts SET created_at = now() - interval '25 hours' WHERE id = $1", [id]);
  await expire();
  assert.equal(await a.status(id), 'unknown');
  assert.equal(await a.claim(id, network), 'new');
  await a.release(id);
  assert.equal(await b.claim(id, network), 'new');
  await expire();
  await a.purge();
  assert.equal((await pool.query('SELECT id FROM denoti.support_receipts WHERE id = $1', [id])).rowCount, 0);
});
