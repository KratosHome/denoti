type Delivery = 'sent' | 'unknown' | 'limited' | 'unavailable';
type Sender = (text: string, screenshot?: Buffer<ArrayBuffer>) => Promise<Delivery>;
export type SupportMessage = { id: string; text: string; screenshot?: Buffer<ArrayBuffer> };

const topics = { bug: 'Помилка', idea: 'Ідея', question: 'Питання' };
const platforms = new Set(['ios', 'macos', 'android', 'windows', 'linux', 'fuchsia']);
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;
const version = /^(?:0|[1-9][0-9]{0,3})(?:\.(?:0|[1-9][0-9]{0,3})){2}\+(?:0|[1-9][0-9]{0,9})$/;
const contact = /^(?:@[a-zA-Z][a-zA-Z0-9_]{3,30}[a-zA-Z0-9]|[^\s@]+@[^\s@]+\.[^\s@]+)$/;
const invalidText = /[\x00-\x08\x0b\x0c\x0e-\x1f\x7f\ud800-\udfff]/u;

export interface SupportReceipts {
  claim(id: string, network: string): Promise<'new' | 'sent' | 'unknown' | 'daily_limit'>;
  status(id: string): Promise<'sent' | 'unknown'>;
  confirm(id: string): Promise<void>;
  release(id: string): Promise<void>;
}
export interface Support {
  send: Sender;
  receipts: SupportReceipts;
}

export function statusId(body: unknown) {
  return record(body) && Object.keys(body).length === 1 &&
    typeof body.id === 'string' && uuid.test(body.id) ? body.id : null;
}

// Check the original values before any coercion or removal of unknown properties.
export function supportMessage(body: unknown): SupportMessage | null {
  if (!record(body) || Object.keys(body).some(k => !['id', 'topic', 'message', 'contact', 'device'].includes(k))) {
    return null;
  }
  const { id, topic, message, device } = body;
  const text = typeof message === 'string' ? message.trim() : '';
  if (typeof id !== 'string' || !uuid.test(id) || typeof topic !== 'string' || !Object.hasOwn(topics, topic) ||
      !text || text.length > 2000 || invalidText.test(text)) {
    return null;
  }
  const lines = ['Denoti · Підтримка', '№ ' + id, 'Тема · ' + topics[topic as keyof typeof topics]];
  if (body.contact !== undefined) {
    const value = typeof body.contact === 'string' ? body.contact.trim() : '';
    if (value.length > 160 || invalidText.test(value) || !contact.test(value)) return null;
    lines.push('Контакт · ' + value);
  }
  if (device !== undefined) {
    if (!record(device) || Object.keys(device).length !== 2 ||
        typeof device.platform !== 'string' || !platforms.has(device.platform) ||
        typeof device.version !== 'string' || !version.test(device.version)) return null;
    lines.push('Пристрій · ' + device.platform + ' · ' + device.version);
  }
  return { id, text: [...lines, '', text].join('\n') };
}

function record(value: unknown): value is Record<string, unknown> {
  return !!value && typeof value === 'object' && !Array.isArray(value);
}

export async function deliver(
  { receipts, send }: Support, { id, text, screenshot }: SupportMessage, network: string,
): Promise<Delivery | 'daily_limit'> {
  const state = await receipts.claim(id, network);
  if (state !== 'new') return state;
  try {
    const result = await send(text, screenshot);
    if (result === 'sent') await receipts.confirm(id);
    if (result === 'unavailable' || result === 'limited') await receipts.release(id);
    return result;
  } catch {
    // An unconfirmed claim also covers a crash between delivery and confirmation.
    return 'unknown';
  }
}

function photoForm(chat: string, caption: string, screenshot: Buffer<ArrayBuffer>) {
  const form = new FormData();
  form.set('chat_id', chat);
  form.set('caption', caption);
  form.set('photo', new Blob([screenshot], { type: 'image/jpeg' }), 'screenshot.jpg');
  return form;
}

export function telegramSender(env: NodeJS.ProcessEnv, request = fetch): Sender | undefined {
  const token = env.TELEGRAM_BOT_TOKEN?.trim();
  const chat = env.TELEGRAM_BOT_CHAT_ID?.trim();
  if (!token || !/^[0-9]+:[A-Za-z0-9_-]{30,64}$/.test(token) ||
      !chat || !/^(?:-?[1-9][0-9]{0,18}|@[A-Za-z0-9_]{5,32})$/.test(chat)) return;
  return async (text, screenshot) => {
    try {
      const method = screenshot ? 'sendPhoto' : 'sendMessage';
      const response = await request('https://api.telegram.org/bot' + token + '/' + method, {
        method: 'POST', redirect: 'error', signal: AbortSignal.timeout(7000),
        ...(screenshot ? { body: photoForm(chat, text, screenshot) } : {
          headers: { 'content-type': 'application/json' },
          body: JSON.stringify({ chat_id: chat, text, link_preview_options: { is_disabled: true } }),
        }),
      });
      const body: unknown = await response.json();
      if (!record(body)) return 'unknown';
      if (body.ok === false && response.status >= 400 && response.status < 500) {
        return response.status === 429 ? 'limited' : 'unavailable';
      }
      const result = body.result;
      if (!response.ok || body.ok !== true || !record(result) || !record(result.chat) ||
          typeof result.message_id !== 'number' || !Number.isSafeInteger(result.message_id) ||
          result.message_id <= 0) return 'unknown';
      if (screenshot && (!Array.isArray(result.photo) ||
          !result.photo.some(size => record(size) && typeof size.file_id === 'string' && size.file_id.length > 0))) {
        return 'unknown';
      }
      const destination = chat.startsWith('@')
        ? '@' + String(result.chat.username).toLowerCase() : String(result.chat.id);
      return destination === chat.toLowerCase() ? 'sent' : 'unknown';
    } catch {
      // Telegram may have accepted the request even if the response was lost.
      return 'unknown';
    }
  };
}
