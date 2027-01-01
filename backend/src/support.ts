import rateLimit from '@fastify/rate-limit';
import type { FastifyInstance } from 'fastify';
import type { Pool } from 'pg';
import { deliver, statusId, supportMessage, type Support, type SupportReceipts } from './support_telegram.js';

export type { Support, SupportReceipts } from './support_telegram.js';
export { telegramSender } from './support_telegram.js';

export const supportRoute = '/v1/support/messages';
export const supportStatusRoute = supportRoute + '/status';

export class PostgresSupportReceipts implements SupportReceipts {
  constructor(private readonly pool: Pool) {}

  async claim(id: string): Promise<'new' | 'sent' | 'unknown'> {
    // Commit before contacting Telegram. Concurrent processes cannot both send.
    const claimed = await this.pool.query(`
      INSERT INTO denoti.support_receipts AS r (id) VALUES ($1)
      ON CONFLICT (id) DO UPDATE SET sent = false, created_at = now()
      WHERE r.created_at <= now() - interval '24 hours'`, [id]);
    if (claimed.rowCount) return 'new';
    return this.status(id);
  }

  async status(id: string): Promise<'sent' | 'unknown'> {
    const existing = await this.pool.query(`
      SELECT sent FROM denoti.support_receipts
      WHERE id = $1 AND created_at > now() - interval '24 hours'`, [id]);
    return existing.rows[0]?.sent ? 'sent' : 'unknown';
  }

  async confirm(id: string) {
    await this.pool.query('UPDATE denoti.support_receipts SET sent = true WHERE id = $1', [id]);
  }

  async release(id: string) {
    await this.pool.query('DELETE FROM denoti.support_receipts WHERE id = $1 AND NOT sent', [id]);
  }

  async purge() {
    await this.pool.query("DELETE FROM denoti.support_receipts WHERE created_at <= now() - interval '24 hours'");
  }
}

export async function registerSupport(app: FastifyInstance, support?: Support) {
  await app.register(rateLimit, { global: false, max: 5, timeWindow: '1 minute', cache: 2000 });
  app.addHook('onRequest', app.rateLimit());
  // Share a bounded rolling budget across both endpoints, regardless of IP.
  const recent: number[] = [];
  app.setErrorHandler((error, _request, reply) => {
    const code = error instanceof Error && 'statusCode' in error ? error.statusCode : undefined;
    if (code === 413 || code === 415 || code === 400) return reply.code(code).send({ status: 'invalid' });
    if (code === 429) return reply.code(429).send({ status: 'limited' });
    return reply.code(503).send({ status: 'unavailable' });
  });
  app.addHook('preHandler', async (request, reply) => {
    const headers = request.headers;
    if (headers['content-type']?.split(';')[0]?.trim().toLowerCase() !== 'application/json') {
      return reply.code(415).send({ status: 'invalid' });
    }
    if (headers.authorization !== undefined || headers.cookie !== undefined ||
        headers['proxy-authorization'] !== undefined) return reply.code(400).send({ status: 'invalid' });
  });
  for (const [url, bodyLimit] of [[supportRoute, 16 * 1024], [supportStatusRoute, 128]] as const) {
    app.post(url, { bodyLimit }, async (request, reply) => {
      const input = url === supportStatusRoute ? statusId(request.body) : supportMessage(request.body);
      if (!input) return reply.code(400).send({ status: 'invalid' });
      if (!support) return reply.code(503).send({ status: 'unavailable' });
      const now = performance.now();
      while (recent.length && recent[0]! <= now - 60_000) recent.shift();
      if (recent.length >= 20) return reply.code(429).send({ status: 'limited' });
      recent.push(now);
      const status = typeof input === 'string'
        ? await support.receipts.status(input)
        : await deliver(support, input.id, input.text);
      return reply.code({ sent: 200, unknown: 202, limited: 429, unavailable: 503 }[status]).send({ status });
    });
  }
}
