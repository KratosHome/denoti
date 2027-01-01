import assert from 'node:assert/strict';
import { test } from 'node:test';
import { deliver, statusId, supportMessage, telegramSender, type SupportReceipts } from '../src/support_telegram.js';

const env = { TELEGRAM_BOT_TOKEN: '1234:' + 'A'.repeat(35), TELEGRAM_BOT_CHAT_ID: '-1234' };
const text = 'Denoti · Підтримка\nПомилка 🐞 <b>текст</b> https://example.invalid';
const success = { ok: true, result: { message_id: 123, chat: { id: -1234 } } };

test('Telegram sends plain text exactly once to the configured destination with previews disabled', async () => {
  const calls: Request[] = [];
  const send = telegramSender(env, async (url, options) => {
    calls.push(new Request(url, options));
    return Response.json(success);
  });
  assert.ok(send);
  assert.equal(await send(text), 'sent');
  assert.equal(calls.length, 1);
  const request = calls[0]!;
  assert.equal(request.method, 'POST');
  assert.equal(request.redirect, 'error');
  assert.equal(request.url, 'https://api.telegram.org/bot' + env.TELEGRAM_BOT_TOKEN + '/sendMessage');
  assert.equal(request.headers.get('content-type'), 'application/json');
  assert.deepEqual(await request.json(), {
    chat_id: env.TELEGRAM_BOT_CHAT_ID, text, link_preview_options: { is_disabled: true },
  });
  const channel = telegramSender({ ...env, TELEGRAM_BOT_CHAT_ID: '@Channel' }, async () =>
    Response.json({ ok: true, result: { message_id: 41, chat: { id: -1234, username: 'channel' } } }));
  assert.equal(await channel!(text), 'sent');
});

test('missing or malformed bot configuration cannot direct the request elsewhere', () => {
  for (const settings of [{}, { ...env, TELEGRAM_BOT_TOKEN: '' }, { ...env, TELEGRAM_BOT_CHAT_ID: '' },
    { ...env, TELEGRAM_BOT_TOKEN: env.TELEGRAM_BOT_TOKEN + '/getUpdates#' },
    { ...env, TELEGRAM_BOT_CHAT_ID: '1234&parse_mode=HTML' }]) {
    assert.equal(telegramSender(settings), undefined);
  }
});

test('Telegram delivery needs a confirmed message in the configured chat and never auto-retries', async () => {
  for (const [request, expected] of [
    [async () => { throw new DOMException('timeout', 'TimeoutError'); }, 'unknown'],
    [async () => { throw new Error('disconnected'); }, 'unknown'],
    [async () => new Response('invalid body'), 'unknown'],
    [async () => Response.json({ ok: true }), 'unknown'],
    [async () => Response.json({ ok: true, result: { chat: { id: -1234 }, message_id: 0 } }), 'unknown'],
    [async () => Response.json({ ok: true, result: { chat: { id: 9876 }, message_id: 12 } }), 'unknown'],
    [async () => Response.json({ ok: false }, { status: 502 }), 'unknown'],
    [async () => Response.json({ ok: false }, { status: 429 }), 'limited'],
    [async () => Response.json({ ok: false }, { status: 403 }), 'unavailable'],
  ] as const) {
    let calls = 0;
    const send = telegramSender(env, () => { calls++; return request(); });
    assert.equal(await send!(text), expected);
    assert.equal(calls, 1);
  }
});

test('status carries only the ID and submissions render the selected fields as plain text', () => {
  const id = '01234567-89ab-4abc-8765-0123456789ab';
  const payload = { id, topic: 'idea', message: '   ' + text + '  ' };
  assert.equal(statusId({ id }), id);
  assert.equal(statusId(payload), null);
  assert.equal(statusId({ id: id.toUpperCase() }), null);
  assert.deepEqual(supportMessage(payload), { id, text: 'Denoti · Підтримка\n№ ' + id + '\nТема · Ідея\n\n' + text });
  assert.ok(supportMessage({ ...payload, contact: '@Telegram_test', message: '🐞'.repeat(1000) }));
  assert.ok(supportMessage({ ...payload, contact: 'test@example.org', device: { platform: 'macos', version: '0.1.0+116' } }));
  for (const patch of [{ contact: 'invalid' }, { chat_id: '000' }, { topic: '__proto__' }, { message: '' },
    { message: '\ud800' }, { message: '🐞'.repeat(1001) }, { device: { platform: 'ios', version: '0.1.0+116', id } }]) {
    assert.equal(supportMessage({ ...payload, ...patch }), null);
  }
});

test('a lost Telegram response keeps the original ID reserved even on explicit resubmission', async () => {
  const ids = new Set<string>();
  const receipts: SupportReceipts = {
    async claim(id) {
      if (ids.has(id)) return 'unknown';
      ids.add(id);
      return 'new';
    },
    async confirm() { assert.fail('unconfirmed'); },
    async release(id) { ids.delete(id); },
    async status() { return 'unknown'; },
  };
  let calls = 0;
  const send = telegramSender(env, async () => { calls++; throw new Error('disconnected'); });
  assert.ok(send);
  for (let i = 0; i < 2; i++) assert.equal(await deliver({ send, receipts }, 'same-id', text), 'unknown');
  assert.equal(calls, 1);
});
