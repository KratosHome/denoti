import Fastify, { type FastifyRequest } from 'fastify';
import rateLimit from '@fastify/rate-limit';
import websocket from '@fastify/websocket';
import { MAX_FRAME, Relay } from './relay.js';
import type { Principal, TrustStore } from './store.js';
import type { Providers } from './oidc.js';
import { registerRotation, registerTrust } from './trust.js';
import { registerLogin, callbackRoute } from './login.js';
import { registerSupport, supportRoute, supportStatusRoute, type Support } from './support.js';
import { analyticsRoute, registerAnalytics } from './analytics.js';

const syncRoutes = ['/v1/sync', '/v2/sync'];

export async function buildApp(
  store: TrustStore, providers: Providers = {},
  { trustLoopbackProxy = false, support }: { trustLoopbackProxy?: boolean; support?: Support } = {},
) {
  const app = Fastify({
    logger: false,
    trustProxy: trustLoopbackProxy && ((address, hop) => hop === 0 && address === '127.0.0.1'),
    exposeHeadRoutes: false,
    requestTimeout: 10_000,
    bodyLimit: 1024,
  });
  const relay = new Relay(store);
  app.addHook('preClose', async () => relay.close());
  await app.register(websocket, { options: { maxPayload: MAX_FRAME, perMessageDeflate: false } });

  app.setErrorHandler((error, _request, reply) => {
    if (error instanceof Error && 'statusCode' in error &&
        typeof error.statusCode === 'number' && [400, 413, 415, 429].includes(error.statusCode)) {
      return reply.code(error.statusCode).send({ error: error.statusCode === 429 ? 'rate_limited' : 'bad_request' });
    }
    // Never serialize connection strings, tokens, PostgreSQL errors or request details.
    reply.code(503).send({ error: 'unavailable' });
  });
  app.setNotFoundHandler((_req, reply) => reply.code(404).send({ error: 'not_found' }));
  app.addHook('onRequest', async (request, reply) => {
    reply.header('Cache-Control', 'no-store');
    const headers = request.headers;
    const route = request.routeOptions.url;
    // Only the provider callback accepts a browser request. It cannot issue a session.
    if (route === callbackRoute && !request.ws) return;
    if (headers.origin !== undefined || headers['sec-fetch-site'] !== undefined) {
      return reply.code(403).send({ error: 'forbidden' });
    }
    const isSupport = route === supportRoute || route === supportStatusRoute;
    const acceptsBody = request.method === 'POST' && (route === analyticsRoute || isSupport ||
      route?.startsWith('/v1/auth/') || route === '/v1/trust' || route === '/v1/trust/account' ||
      route === '/v1/trust/approve' || route === '/v1/session/rotate');
    if (request.url.includes('?') ||
        (!acceptsBody && (headers['transfer-encoding'] !== undefined ||
          (headers['content-length'] !== undefined && headers['content-length'] !== '0'))) ||
        (request.ws && !syncRoutes.includes(request.url))) {
      if (isSupport) return reply.code(400).send({ status: 'invalid' });
      return reply.code(400).send({ error: 'bad_request' });
    }
  });
  app.get('/healthz', async () => ({ status: 'ok' }));
  await registerAnalytics(app);
  await app.register(routes => registerSupport(routes, support));
  await app.register(routes => registerLogin(routes, store, providers));
  await app.register(routes => registerRotation(routes, store, relay));

  await app.register(async routes => {
    const principals = new WeakMap<FastifyRequest, Principal>();
    // Share a budget across protected routes before looking up any session.
    await routes.register(rateLimit, { global: false, max: 120, timeWindow: '1 minute', cache: 2000 });
    routes.addHook('onRequest', routes.rateLimit());
    routes.addHook('onRequest', async (request, reply) => {
      const token = /^Bearer ([A-Za-z0-9_-]{43})$/.exec(request.headers.authorization ?? '')?.[1];
      const auth = token && await store.authenticate(token);
      if (!auth) {
        return reply.header('WWW-Authenticate', 'Bearer').code(401).send({ error: 'unauthorized' });
      }
      if ((syncRoutes.includes(request.routeOptions.url ?? '') || request.routeOptions.url === '/v1/devices') &&
          !await store.trusted(auth)) {
        return reply.code(403).send({ error: 'forbidden' });
      }
      principals.set(request, auth);
    });
    await routes.register(group => registerTrust(group, store, relay, req => principals.get(req)!));
    routes.get('/v1/me', async request => {
      const { profileId, deviceId, sessionId } = principals.get(request)!;
      return { profileId, deviceId, sessionId, providers: await store.providers(profileId) };
    });
    routes.get('/v1/devices', async request => {
      const auth = principals.get(request)!;
      return { devices: await store.devices(auth.profileId, auth) };
    });
    routes.delete('/v1/session', async (request, reply) => {
      const auth = principals.get(request)!;
      await store.revoke(auth);
      // Logout retires the device family, including a concurrent rotation.
      relay.disconnect(auth.profileId, auth.deviceId);
      relay.rosterChanged(auth.profileId, auth.deviceId);
      return reply.code(204).send();
    });
    for (const url of syncRoutes) {
      routes.route({
        method: 'GET', url,
        handler: (_request, reply) => reply.header('Upgrade', 'websocket').code(426)
          .send({ error: 'upgrade_required' }),
        wsHandler: (socket, request) => relay.attach(
          socket, principals.get(request)!, url === '/v2/sync' ? 'queued' : 'live',
          request.headers['x-denoti-roster-events'] === 'v1',
        ),
      });
    }
  });
  return app;
}
