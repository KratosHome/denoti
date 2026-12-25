import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';
import rateLimit from '@fastify/rate-limit';
import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import type { AuthStore, Platform, Principal } from './store.js';
import type { Identity, Provider, Providers } from './oidc.js';

export const callbackRoute = '/v1/auth/callback/:provider';
const providersList: Provider[] = ['apple', 'google', 'microsoft'];
const platforms: Platform[] = ['ios', 'macos', 'android', 'linux', 'windows'];
const random = () => randomBytes(32).toString('base64url');
const digest = (value: string) => createHash('sha256').update(value).digest('base64url');
const opaque = (value: unknown): value is string =>
  typeof value === 'string' && /^[a-zA-Z0-9_-]{43}$/.test(value);
const matches = (expected: string, value: string) =>
  timingSafeEqual(Buffer.from(expected), Buffer.from(digest(value)));
const invalid = (reply: FastifyReply) => reply.code(400).send({ error: 'invalid_login' });
const denied = (reply: FastifyReply) => reply.code(401).send({ error: 'unauthorized' });
const unavailable = (reply: FastifyReply) => reply.code(503).send({ error: 'unavailable' });

type Flow = {
  provider: Provider;
  platform: Platform;
  returnMode?: 'app';
  sessionId?: string;
  challenge: string;
  nonce: string;
  verifier: string;
  expires: number;
  proof?: { identity: Identity; codeHash: string };
};

type Confirmation = { sessionId: string; identity: Identity; expires: number };

function bodyOf(request: FastifyRequest, keys: string[]): Record<string, string> | null {
  if (request.headers['content-type']?.split(';')[0]?.trim() !== 'application/json') return null;
  const fields = request.body as Record<string, string>;
  if (!fields || Object.keys(fields).length !== keys.length ||
      !keys.every(key => Object.hasOwn(fields, key) && typeof fields[key] === 'string')) return null;
  return fields;
}

function browserResponse(reply: FastifyReply, code?: string) {
  // The return page has no scripts, external assets, links or account data.
  const content = code
    ? '<p>Введи цей код у Denoti на пристрої, де розпочато вхід. Він діє 2 хвилини.</p>' +
      '<strong>' + code + '</strong><p>Нікому не передавай код. Якщо ти не починав вхід, закрий сторінку.</p>'
    : '<p>Вхід не завершено. Повернися в Denoti і спробуй ще раз.</p>';
  return reply.code(code ? 200 : 400).type('text/html; charset=utf-8')
    .header('Content-Security-Policy', "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
    .header('Referrer-Policy', 'no-referrer')
    .header('X-Content-Type-Options', 'nosniff')
    .send('<!doctype html><html lang="uk"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">' +
      '<title>Denoti</title><style>body{background:#0c1020;color:#f6f6ff;font:17px/1.5 system-ui;display:grid;' +
      'place-items:center;min-height:95vh;margin:auto}main{max-width:26rem;padding:2rem}strong{font:700 clamp(1.25rem,6vw,2rem) monospace;' +
      'letter-spacing:.08em;color:#76ddc1}h1{color:#c2b0ff}p{color:#c7cde0}</style><main><h1>Denoti</h1>' +
      content + '</main></html>');
}

function appResponse(reply: FastifyReply, state: string,
  result: { code: string } | { error: 'access_denied' | 'invalid_login' }) {
  // Only the initiating client has the flow ID and verifier. Never redirect to a supplied URI.
  const query = new URLSearchParams({ state, ...result });
  return reply.code(303)
    .header('Location', 'app.denoti.journal:/auth/callback?' + query)
    .header('Referrer-Policy', 'no-referrer')
    .send();
}

export async function registerLogin(app: FastifyInstance, store: AuthStore, providers: Providers) {
  const flows = new Map<string, Flow>();
  const confirmations = new Map<string, Confirmation>();
  const enabled = providersList.filter(id => providers[id] !== undefined);
  // This process already owns the live relay. A restart invalidates unfinished logins.
  const sweep = setInterval(() => {
    const now = Date.now();
    for (const [key, value] of flows) if (value.expires <= now) flows.delete(key);
    for (const [key, value] of confirmations) if (value.expires <= now) confirmations.delete(key);
  }, 30_000).unref();
  app.addHook('onClose', async () => {
    clearInterval(sweep);
    flows.clear();
    confirmations.clear();
  });
  await app.register(rateLimit, { max: 60, timeWindow: '1 minute', cache: 2000 });
  app.addContentTypeParser('application/x-www-form-urlencoded', { parseAs: 'string' },
    (_req, text, done) => {
      const form = new URLSearchParams(text.toString());
      if (form.getAll('code').length !== 1 || form.getAll('state').length !== 1) return done(null, {});
      done(null, Object.fromEntries(form));
    });

  // A supplied but rejected session must never fall back to a fresh login.
  async function principal(req: FastifyRequest): Promise<Principal | null | undefined> {
    const header = req.headers.authorization;
    if (header === undefined) return undefined;
    const token = /^Bearer ([A-Za-z0-9_-]{43})$/.exec(header)?.[1];
    return token ? store.authenticate(token) : null;
  }

  app.get('/v1/auth/providers', async req => {
    const android = req.headers['x-denoti-platform'] === 'android';
    return { providers: android && !providers.google?.android
      ? enabled.filter(provider => provider !== 'google') : enabled };
  });
  app.post('/v1/auth/start', async (req, reply) => {
    const fields = bodyOf(req, ['provider', 'platform', 'challenge']);
    const provider = fields?.provider as Provider;
    const platform = fields?.platform as Platform;
    if (!fields || !providersList.includes(provider) || !platforms.includes(platform) ||
        !opaque(fields.challenge)) return invalid(reply);
    const returnMode = req.headers['x-denoti-return'];
    if (returnMode !== undefined && (returnMode !== 'app' || provider !== 'google' ||
        (platform !== 'ios' && platform !== 'macos'))) return invalid(reply);
    const login = providers[provider];
    if (!login || flows.size + confirmations.size >= 2048) return unavailable(reply);
    const auth = await principal(req);
    if (auth === null) return denied(reply);
    const flowId = random();
    const state = digest(flowId);
    const flow: Flow = { provider, platform, returnMode, challenge: fields.challenge,
      nonce: random(), verifier: random(), expires: Date.now() + 300_000, sessionId: auth?.sessionId };
    if (provider === 'google' && platform === 'android') {
      if (!login.android) return unavailable(reply);
      flows.set(state, flow);
      return { flowId, clientId: login.android.clientId, nonce: flow.nonce };
    }
    const url = login.authorization({ state, nonce: flow.nonce, verifier: flow.verifier });
    flows.set(state, flow);
    return returnMode ? { flowId, url, returnMode } : { flowId, url };
  });

  app.route<{ Params: { provider: Provider } }>({
    method: ['GET', 'POST'], url: callbackRoute, bodyLimit: 16_384,
    async handler(req, reply) {
      const { provider } = req.params;
      const apple = provider === 'apple';
      if (!enabled.includes(provider) ||
          (apple ? req.method !== 'POST' || req.url.includes('?') ||
            req.headers['content-type']?.split(';')[0]?.trim() !== 'application/x-www-form-urlencoded' ||
            (req.headers.origin !== undefined && req.headers.origin !== 'https://appleid.apple.com')
            : req.method !== 'GET')) return browserResponse(reply);
      const fields = (apple ? req.body : req.query) as Record<string, unknown>;
      const state = fields?.state;
      const code = fields?.code;
      if (!opaque(state)) return browserResponse(reply);
      const flow = flows.get(state);
      if (!flow || flow.proof || flow.provider !== provider ||
          (provider === 'google' && flow.platform === 'android')) return browserResponse(reply);
      flows.delete(state);
      if (flow.expires <= Date.now()) return browserResponse(reply);
      const failed = () => flow.returnMode === 'app' && flow.expires > Date.now()
        ? appResponse(reply, state, { error: fields.error === 'access_denied' ? 'access_denied' : 'invalid_login' })
        : browserResponse(reply);
      if (fields.error !== undefined || typeof code !== 'string' || !code.length || code.length > 4096) {
        return failed();
      }
      try {
        const identity = await providers[provider]!.exchange({
          code, nonce: flow.nonce, verifier: flow.verifier,
        });
        if (identity.provider !== provider || flow.expires <= Date.now()) return failed();
        const handoff = flow.returnMode === 'app' ? random() : randomBytes(6).toString('hex').toUpperCase();
        flow.proof = { identity, codeHash: digest(handoff) };
        flow.expires = Date.now() + 120_000;
        flows.set(state, flow);
        return flow.returnMode === 'app' ? appResponse(reply, state, { code: handoff }) : browserResponse(reply, handoff);
      } catch {
        return failed();
      }
    },
  });

  app.post('/v1/auth/finish', { bodyLimit: 16_384 }, async (req, reply) => {
    const fields = bodyOf(req, ['flowId', 'verifier', 'code']) ??
      bodyOf(req, ['flowId', 'verifier', 'idToken']);
    if (!fields || !opaque(fields.flowId) || !opaque(fields.verifier)) return invalid(reply);
    const state = digest(fields.flowId);
    const flow = flows.get(state);
    if (!flow) return invalid(reply);
    // Consume before any asynchronous work. A failed proof needs a new start.
    flows.delete(state);
    if (flow.expires <= Date.now() || !matches(flow.challenge, fields.verifier)) return invalid(reply);
    const auth = await principal(req);
    if (auth === null || auth?.sessionId !== flow.sessionId) return denied(reply);
    let identity: Identity;
    if (flow.provider === 'google' && flow.platform === 'android') {
      const android = providers.google?.android;
      if (!android || !fields.idToken || fields.idToken.length > 12288) return invalid(reply);
      try {
        identity = await android.verify(fields.idToken, flow.nonce);
      } catch {
        return invalid(reply);
      }
    } else {
      if (!flow.proof || !fields.code ||
          !(flow.returnMode === 'app' ? opaque(fields.code) : /^[A-F0-9]{12}$/.test(fields.code)) ||
          !matches(flow.proof.codeHash, fields.code)) return invalid(reply);
      identity = flow.proof.identity;
    }
    if (identity.provider !== flow.provider || flow.expires <= Date.now()) return invalid(reply);
    if (!auth) return store.signIn(identity, flow.platform);
    const confirmation = random();
    confirmations.set(digest(confirmation), {
      identity, sessionId: auth.sessionId, expires: Date.now() + 120_000,
    });
    return { confirmation };
  });

  app.post('/v1/auth/link', async (req, reply) => {
    const fields = bodyOf(req, ['confirmation']);
    if (!fields || !opaque(fields.confirmation)) return invalid(reply);
    const auth = await principal(req);
    if (!auth) return denied(reply);
    const key = digest(fields.confirmation);
    const proof = confirmations.get(key);
    if (!proof || proof.sessionId !== auth.sessionId || proof.expires <= Date.now()) return invalid(reply);
    confirmations.delete(key);
    if (!await store.link(auth, proof.identity)) return reply.code(409).send({ error: 'conflict' });
    return reply.code(204).send();
  });
}
