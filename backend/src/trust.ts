import rateLimit from '@fastify/rate-limit';
import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import type { Relay } from './relay.js';
import { isDevicePublicKey, type Principal, type TrustStore } from './store.js';

const uuid = /^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/;
const opaque = (value: unknown): value is string =>
  typeof value === 'string' && /^[a-zA-Z0-9_-]{43}$/.test(value) &&
  Buffer.from(value, 'base64url').toString('base64url') === value;

function fields(request: FastifyRequest, keys: string[]) {
  if (request.headers['content-type']?.split(';')[0]?.trim() !== 'application/json') return null;
  const body = request.body as Record<string, unknown>;
  if (!body || typeof body !== 'object' || Array.isArray(body) ||
      Object.keys(body).length !== keys.length || !keys.every(key => Object.hasOwn(body, key))) return null;
  return body;
}

const invalid = (reply: FastifyReply) => reply.code(400).send({ error: 'bad_request' });
const denied = (reply: FastifyReply) => reply.code(403).send({ error: 'forbidden' });
const conflict = (reply: FastifyReply) => reply.code(409).send({ error: 'conflict' });

export async function registerRotation(app: FastifyInstance, store: TrustStore, relay: Relay) {
  await app.register(rateLimit, { max: 30, timeWindow: '1 minute', cache: 2000 });
  app.post('/v1/session/rotate', async (req, reply) => {
    const body = fields(req, ['refreshToken']);
    if (req.headers.authorization !== undefined || !opaque(body?.refreshToken)) return invalid(reply);
    const grant = await store.rotate(body.refreshToken);
    if (!grant) return reply.code(401).send({ error: 'unauthorized' });
    relay.disconnect(grant.profileId, grant.deviceId);
    return grant;
  });
}

export async function registerTrust(
  app: FastifyInstance, store: TrustStore, relay: Relay, principal: (req: FastifyRequest) => Principal,
) {
  await app.register(rateLimit, { max: 60, timeWindow: '1 minute', cache: 2000 });
  app.get('/v1/trust', async req => {
    const appRules = req.headers['x-denoti-sync-features'] === 'app-rules-v1';
    const devices = await store.trustDevices(principal(req), appRules);
    // Older clients reject every unexpected property on a device.
    return { devices: appRules ? devices : devices.map(({ id, platform, publicKey, trusted }) =>
      ({ id, platform, publicKey, trusted })) };
  });
  app.post('/v1/trust', async (req, reply) => {
    const body = fields(req, ['publicKey']);
    if (!isDevicePublicKey(body?.publicKey)) return invalid(reply);
    if (!await store.enroll(principal(req), body.publicKey)) return conflict(reply);
    return reply.code(204).send();
  });
  app.post('/v1/trust/approve', async (req, reply) => {
    const body = fields(req, ['deviceId', 'publicKey']);
    if (!body || typeof body.deviceId !== 'string' || !uuid.test(body.deviceId) ||
        !isDevicePublicKey(body.publicKey)) return invalid(reply);
    const auth = principal(req);
    if (body.deviceId === auth.deviceId) return invalid(reply);
    if (!await store.approve(auth, body.deviceId, body.publicKey)) return conflict(reply);
    return reply.code(204).send();
  });
  app.post('/v1/session/refresh-token', async (req, reply) => {
    const refreshToken = await store.renew(principal(req));
    if (!refreshToken) return conflict(reply);
    return { refreshToken };
  });
  app.delete<{ Params: { deviceId: string } }>('/v1/trust/:deviceId', async (req, reply) => {
    const { deviceId } = req.params;
    const auth = principal(req);
    if (!uuid.test(deviceId) || deviceId === auth.deviceId) return invalid(reply);
    if (!await store.revokeDevice(auth, deviceId)) return denied(reply);
    relay.disconnect(auth.profileId, deviceId);
    return reply.code(204).send();
  });
  app.delete('/v1/me', async (req, reply) => {
    const auth = principal(req);
    if (!await store.deleteProfile(auth)) return denied(reply);
    relay.disconnect(auth.profileId);
    return reply.code(204).send();
  });
}
