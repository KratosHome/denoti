import rateLimit from '@fastify/rate-limit';
import type { FastifyInstance, FastifyRequest } from 'fastify';
import { supportNetwork } from './support_receipts.js';
import { screenshotBodyLimit, supportScreenshot } from './support_screenshot.js';
import { deliver, statusId, supportMessage, type Support } from './support_telegram.js';

export type { Support, SupportReceipts } from './support_telegram.js';
export { telegramSender } from './support_telegram.js';

const supportRoute = '/v1/support/messages';
const photoRoute = supportRoute + '/screenshot';
const statusRoute = supportRoute + '/status';
const routes = [
  [supportRoute, 16 * 1024, supportMessage],
  [photoRoute, screenshotBodyLimit, supportScreenshot],
  [statusRoute, 128, statusId],
] as const;

export function isSupportRoute(url: string | undefined) {
  return routes.some(([path]) => path === url);
}

function minuteBudget() {
  const recent: number[] = [];
  return () => {
    const now = performance.now();
    while (recent.length && recent[0]! <= now - 60_000) recent.shift();
    if (recent.length >= 20) return false;
    recent.push(now);
    return true;
  };
}

export async function registerSupport(app: FastifyInstance, support?: Support) {
  await app.register(rateLimit, {
    global: false, max: 5, timeWindow: '1 minute', cache: 2000,
    keyGenerator: request => (request.routeOptions.url === statusRoute ? 'status:' : 'send:') + supportNetwork(request.ip),
  });
  app.addHook('onRequest', app.rateLimit());
  const allowRequest = minuteBudget();
  const allowUpload = minuteBudget();
  const uploads = new Set<FastifyRequest>();
  app.setErrorHandler((error, _request, reply) => {
    const code = error instanceof Error && 'statusCode' in error ? error.statusCode : undefined;
    if (code === 413 || code === 415 || code === 400) return reply.code(code).send({ status: 'invalid' });
    if (code === 429) return reply.code(429).send({ status: 'limited' });
    return reply.code(503).send({ status: 'unavailable' });
  });
  app.addHook('onRequest', async (request, reply) => {
    const headers = request.headers;
    if (headers['content-type']?.split(';')[0]?.trim().toLowerCase() !== 'application/json') {
      return reply.code(415).send({ status: 'invalid' });
    }
    if (headers.authorization !== undefined || headers.cookie !== undefined ||
        headers['proxy-authorization'] !== undefined) return reply.code(400).send({ status: 'invalid' });
    if (request.routeOptions.url === photoRoute) {
      // Bound memory and decoder work even for uploads that fail validation.
      if (!support) return reply.code(503).send({ status: 'unavailable' });
      if (uploads.size >= 2 || !allowUpload()) return reply.code(429).send({ status: 'limited' });
      uploads.add(request);
    }
  });
  app.addHook('onResponse', async request => { uploads.delete(request); });
  app.addHook('onRequestAbort', async request => { uploads.delete(request); });
  app.addHook('onTimeout', async request => { uploads.delete(request); });
  for (const [url, bodyLimit, parse] of routes) {
    app.post(url, { bodyLimit }, async (request, reply) => {
      const input = await parse(request.body);
      uploads.delete(request);
      if (!input) return reply.code(400).send({ status: 'invalid' });
      if (!support) return reply.code(503).send({ status: 'unavailable' });
      if (!allowRequest()) return reply.code(429).send({ status: 'limited' });
      const status = typeof input === 'string'
        ? await support.receipts.status(input)
        : await deliver(support, input, supportNetwork(request.ip));
      return reply.code({ sent: 200, unknown: 202, limited: 429, daily_limit: 429, unavailable: 503 }[status]).send({ status });
    });
  }
}
