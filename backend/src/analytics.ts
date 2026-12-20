import rateLimit from '@fastify/rate-limit';
import type { FastifyInstance } from 'fastify';

export const analyticsRoute = '/v1/analytics/sync';
const dayMs = 86_400_000;
const maxBuckets = 1024;
const versionPattern = /^(?:0|[1-9][0-9]{0,3})(?:\.(?:0|[1-9][0-9]{0,3})){2}\+(?:0|[1-9][0-9]{0,9})$/;
const platforms = new Set(['ios', 'macos', 'windows', 'linux', 'android']);
const results = new Set(['success', 'unavailable', 'unauthorized']);

declare module 'fastify' {
  interface FastifyInstance {
    syncTotals(): Record<string, number>;
  }
}

// Reject extra fields rather than letting automatic schema coercion strip them.
function bucket(body: unknown): string | null {
  if (!body || typeof body !== 'object' || Array.isArray(body) ||
      Object.keys(body).length !== 3 ||
      !['version', 'platform', 'result'].every(field => Object.hasOwn(body, field))) return null;
  const { version, platform, result } = body as Record<string, unknown>;
  if (typeof version !== 'string' || !versionPattern.test(version) ||
      typeof platform !== 'string' || !platforms.has(platform) ||
      typeof result !== 'string' || !results.has(result)) return null;
  return [version, platform, result].join('/');
}

export async function registerAnalytics(app: FastifyInstance) {
  const counts = new Map<string, number>();
  let midnight = 0;
  let timer: NodeJS.Timeout | undefined;
  function clear() {
    clearTimeout(timer);
    counts.clear();
    midnight = 0;
  }
  function rotate(now: number) {
    if (now < midnight) return;
    clear();
    midnight = (Math.floor(now / dayMs) + 1) * dayMs;
    timer = setTimeout(clear, midnight - now).unref();
  }

  app.addHook('onClose', async () => clear());
  app.decorate('syncTotals', () => {
    if (Date.now() >= midnight) clear();
    return Object.fromEntries(counts);
  });

  await app.register(async routes => {
    // One shared limit. Neither the counters nor the limiter use client IPs.
    const hidden = { 'x-ratelimit-limit': false, 'x-ratelimit-remaining': false, 'x-ratelimit-reset': false };
    await routes.register(rateLimit, {
      max: 600, timeWindow: '1 minute', keyGenerator: () => 'sync', cache: 1,
      addHeaders: hidden, addHeadersOnExceeding: hidden,
    });
    routes.post(analyticsRoute, { bodyLimit: 256 }, async (request, reply) => {
      const headers = request.headers;
      if (headers.authorization !== undefined || headers.cookie !== undefined ||
          headers['proxy-authorization'] !== undefined) return reply.code(400).send({ error: 'bad_request' });
      if (headers['content-type']?.split(';')[0]?.trim().toLowerCase() !== 'application/json') {
        return reply.code(415).send({ error: 'bad_request' });
      }
      const key = bucket(request.body);
      if (!key) return reply.code(400).send({ error: 'bad_request' });
      rotate(Date.now());
      const current = counts.get(key);
      if (current === undefined && counts.size >= maxBuckets) {
        return reply.code(429).send({ error: 'rate_limited' });
      }
      counts.set(key, (current ?? 0) + 1);
      return reply.code(204).send();
    });
  });
}
