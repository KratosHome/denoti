import Fastify, { type FastifyRequest } from 'fastify';
import websocket from '@fastify/websocket';
import { MAX_FRAME, Relay } from './relay.js';
import type { Principal, Store } from './store.js';

export async function buildApp(store: Store) {
  const app = Fastify({
    logger: false,
    exposeHeadRoutes: false,
    requestTimeout: 10_000,
    bodyLimit: 1024,
  });
  const relay = new Relay(store);
  app.addHook('preClose', async () => relay.close());
  await app.register(websocket, { options: { maxPayload: MAX_FRAME, perMessageDeflate: false } });

  app.setErrorHandler((_error, _request, reply) => {
    // Never serialize connection strings, tokens, PostgreSQL errors or request details.
    reply.code(503).send({ error: 'unavailable' });
  });
  app.setNotFoundHandler((_req, reply) => reply.code(404).send({ error: 'not_found' }));
  app.addHook('onRequest', async (request, reply) => {
    reply.header('Cache-Control', 'no-store');
    const headers = request.headers;
    if (headers.origin !== undefined || headers['sec-fetch-site'] !== undefined) {
      return reply.code(403).send({ error: 'forbidden' });
    }
    if (request.url.includes('?') || headers['transfer-encoding'] !== undefined ||
        (headers['content-length'] !== undefined && headers['content-length'] !== '0') ||
        (request.ws && request.url !== '/v1/sync')) {
      return reply.code(400).send({ error: 'bad_request' });
    }
  });
  app.get('/healthz', async () => ({ status: 'ok' }));

  await app.register(async routes => {
    const principals = new WeakMap<FastifyRequest, Principal>();
    routes.addHook('onRequest', async (request, reply) => {
      const token = /^Bearer ([A-Za-z0-9_-]{43})$/.exec(request.headers.authorization ?? '')?.[1];
      const auth = token && await store.authenticate(token);
      if (!auth) {
        return reply.header('WWW-Authenticate', 'Bearer').code(401).send({ error: 'unauthorized' });
      }
      principals.set(request, auth);
    });
    routes.get('/v1/me', async request => {
      const { profileId, deviceId, sessionId } = principals.get(request)!;
      return { profileId, deviceId, sessionId, providers: await store.providers(profileId) };
    });
    routes.get('/v1/devices', async request => ({
      devices: await store.devices(principals.get(request)!.profileId),
    }));
    routes.delete('/v1/session', async (request, reply) => {
      const auth = principals.get(request)!;
      await store.revoke(auth);
      relay.revoke(auth);
      return reply.code(204).send();
    });
    routes.route({
      method: 'GET',
      url: '/v1/sync',
      handler: (_request, reply) => reply.header('Upgrade', 'websocket').code(426)
        .send({ error: 'upgrade_required' }),
      wsHandler: (socket, request) => relay.attach(socket, principals.get(request)!),
    });
  });
  return app;
}
