import assert from 'node:assert/strict';
import { test } from 'node:test';
import sharp from 'sharp';
import { supportScreenshot } from '../src/support_screenshot.js';
import { deliver, statusId, supportMessage, telegramSender, type SupportReceipts } from '../src/support_telegram.js';
import { jpeg, paddedScreenshot } from './support_screenshot_fixture.js';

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

test('Telegram receives a re-encoded photo without metadata and one caption in one sendPhoto call', async () => {
  const source = await sharp({ create: { width: 128, height: 96, channels: 3, background: '#ee6699' } })
    .withExif({ IFD0: { ImageDescription: 'private-camera-info' } }).jpeg({ progressive: true }).toBuffer();
  assert.ok(source.includes('private-camera-info'));
  const input = await supportScreenshot({
    id: '01234567-89ab-4abc-8765-0123456789ab', topic: 'bug', message: text, screenshot: source.toString('base64'),
  });
  assert.ok(input?.screenshot);
  const requests: Request[] = [];
  const send = telegramSender(env, async (url, options) => {
    requests.push(new Request(url, options));
    return Response.json({ ok: true, result: { ...success.result, photo: [{ file_id: 'photo-id' }] } });
  });
  assert.ok(send);
  assert.equal(await send(input.text, input.screenshot), 'sent');
  assert.equal(requests.length, 1);
  const request = requests[0]!;
  assert.equal(request.url, 'https://api.telegram.org/bot' + env.TELEGRAM_BOT_TOKEN + '/sendPhoto');
  assert.equal(request.method, 'POST');
  assert.equal(request.redirect, 'error');
  const form = await request.formData();
  assert.deepEqual([...form.keys()].sort(), ['caption', 'chat_id', 'photo']);
  assert.equal(form.get('chat_id'), env.TELEGRAM_BOT_CHAT_ID);
  assert.equal(String(form.get('caption')).replace(/\r\n/g, '\n'), input.text);
  const photo = form.get('photo');
  assert.ok(photo instanceof File);
  assert.equal(photo.name, 'screenshot.jpg');
  assert.equal(photo.type, 'image/jpeg');
  const bytes = Buffer.from(await photo.arrayBuffer());
  assert.deepEqual(bytes, input.screenshot);
  assert.equal(bytes.includes('private-camera-info'), false);
  const metadata = await sharp(bytes).metadata();
  assert.equal(metadata.format, 'jpeg');
  assert.equal(metadata.width, 128);
  assert.equal(metadata.height, 96);
  assert.equal(metadata.exif, undefined);
  assert.equal(metadata.isProgressive, false);
});

test('a missing photo or wrong destination never confirms delivery or triggers a text fallback', async () => {
  for (const result of [success.result, { ...success.result, photo: [] }, { ...success.result, photo: [{}] },
    { ...success.result, chat: { id: 9876 }, photo: [{ file_id: 'photo-id' }] }]) {
    let calls = 0;
    const send = telegramSender(env, async () => { calls++; return Response.json({ ok: true, result }); });
    assert.equal(await send!(text, jpeg), 'unknown');
    assert.equal(calls, 1);
  }
});

test('photo validation bounds a single JPEG, canonical base64, caption and optional fields', async () => {
  const sample = {
    id: '01234567-89ab-4abc-8765-0123456789ab', topic: 'question', message: '🐞'.repeat(350),
    contact: 'a'.repeat(154) + '@a.com', device: { platform: 'android', version: '9999.9999.9999+1234567890' },
    screenshot: jpeg.toString('base64'),
  };
  const valid = await supportScreenshot(sample);
  assert.ok(valid?.screenshot && valid.text.length <= 1024 && valid.text.endsWith(sample.message));
  assert.notDeepEqual(valid.screenshot, jpeg);
  assert.equal(supportMessage(sample), null);
  assert.equal(await supportScreenshot({ ...sample, message: sample.message + 'x' }), null);
  assert.equal(await supportScreenshot({ ...sample, contact: 'bad' }), null);
  const dimensions = (width: number, height: number) => {
    const image = Buffer.from(jpeg);
    const frame = image.indexOf(Buffer.from([0xff, 0xc0]));
    image.writeUInt16BE(height, frame + 5);
    image.writeUInt16BE(width, frame + 7);
    return image.toString('base64');
  };
  const brokenTable = Buffer.from(jpeg);
  brokenTable[brokenTable.indexOf(Buffer.from([0xff, 0xc4])) + 5] = 2;
  const png = await sharp(jpeg).png().toBuffer();
  const tooLarge = paddedScreenshot(2 * 1024 * 1024 + 1);
  for (const screenshot of [null, [], '', 'https://example.org', 'data:image/jpeg;base64,' + sample.screenshot,
    sample.screenshot.replace('2Q==', '2R=='), 'AAAA' + sample.screenshot, sample.screenshot + 'AAAA',
    Buffer.from([0xff, 0xd8, 0xff, 0xd9]).toString('base64'), jpeg.subarray(0, -1).toString('base64'),
    Buffer.concat([jpeg, jpeg]).toString('base64'), Buffer.concat([jpeg, Buffer.from('trailing')]).toString('base64'),
    png.toString('base64'), brokenTable.toString('base64'), dimensions(128, 128),
    dimensions(0, 8), dimensions(8, 2561), dimensions(2561, 2000), dimensions(100, 2001), tooLarge]) {
    assert.equal(await supportScreenshot({ ...sample, screenshot }), null);
  }
  const padded = await supportScreenshot({ ...sample, screenshot: paddedScreenshot(2 * 1024 * 1024) });
  assert.deepEqual(padded?.screenshot, valid.screenshot);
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
  for (let i = 0; i < 2; i++) {
    assert.equal(await deliver({ send, receipts }, { id: 'same-id', text }, '192.0.2.55'), 'unknown');
  }
  assert.equal(calls, 1);
});
