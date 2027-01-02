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

// Discovery only. Trust, session lifetime and revocation always come from the
// database. After a restart each compatible client advertises on its next GET.
const featureLifetime = 30 * 24 * 60 * 60 * 1000;
const featureLimit = 16_384;
const categoryAdvertisement = /^v1(?:\.[0-9a-f]{32})?$/;
class DeviceFeature<T extends boolean | string = boolean> {
  private readonly entries = new Map<string, { expires: number; value: T }>();

  advertise(profileId: string, deviceId: string, key: string, value: T | undefined, lifetime = featureLifetime) {
    const id = `${profileId}/${deviceId}/${key}`;
    const previous = this.entries.get(id);
    this.entries.delete(id);
    if (!value) return previous !== undefined;
    const now = Date.now();
    this.entries.set(id, { expires: now + lifetime, value });
    for (const [oldest, { expires }] of this.entries) {
      if (this.entries.size <= featureLimit && expires > now) break;
      this.entries.delete(oldest);
    }
    return !previous || previous.value !== value || previous.expires <= now;
  }

  current(profileId: string, deviceId: string, key: string) {
    const entry = this.entries.get(`${profileId}/${deviceId}/${key}`);
    return entry && entry.expires > Date.now() ? entry : undefined;
  }

  value(profileId: string, deviceId: string, key: string) {
    return this.current(profileId, deviceId, key)?.value;
  }

  supports(profileId: string, deviceId: string, key: string) {
    return this.value(profileId, deviceId, key) !== undefined;
  }
}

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
  const accounts = new DeviceFeature();
  const appRuleAds = new DeviceFeature();
  const registrations = new DeviceFeature<'pending' | 'approved'>();
  // The three formats depend on each other. Keep one expiry and distinguish
  // a device that explicitly withdrew support from a cold discovery cache.
  const entries = new DeviceFeature<'none' | 'entries' | 'days' | 'sessions'>();
  const goals = new DeviceFeature();
  const reminders = new DeviceFeature();
  const alarms = new DeviceFeature();
  const counter = new DeviceFeature();
  const relationships = new DeviceFeature();
  const attachments = new DeviceFeature();
  // Keep the base capability and its extension on the same key and expiry.
  const preferences = new DeviceFeature<'base' | 'holidays'>();
  const statsPreferences = new DeviceFeature();
  const screenTime = new DeviceFeature();
  const noteFolders = new DeviceFeature();
  const noteSort = new DeviceFeature();
  const noteFolderColors = new DeviceFeature();
  const categories = new DeviceFeature<string>();
  await app.register(rateLimit, { max: 60, timeWindow: '1 minute', cache: 2000 });
  app.get('/v1/trust', async req => {
    const auth = principal(req);
    const appRules = req.headers['x-denoti-sync-features'] === 'app-rules-v1';
    const accountSync = req.headers['x-denoti-account-sync'] === 'v1';
    const areaEntries = req.headers['x-denoti-area-entries'] === 'v1';
    const goalSync = areaEntries && req.headers['x-denoti-goals'] === 'v1';
    const reminderSync = goalSync && req.headers['x-denoti-reminders'] === 'v1';
    const alarmSync = reminderSync && req.headers['x-denoti-alarms'] === 'v1';
    const counterSync = reminderSync && req.headers['x-denoti-counter'] === 'v1';
    const relationshipSync = counterSync && req.headers['x-denoti-relationships'] === 'v1';
    const attachmentSync = req.headers['x-denoti-attachments'] === 'v1';
    const preferenceSync = req.headers['x-denoti-preferences'] === 'v1';
    const holidaySync = preferenceSync && req.headers['x-denoti-holiday-preferences'] === 'v1';
    const statsSync = preferenceSync && req.headers['x-denoti-stats-preferences'] === 'v1';
    const screenTimeSync = req.headers['x-denoti-screen-time'] === 'v1';
    const healthDaySync = areaEntries && req.headers['x-denoti-health-days'] === 'v1';
    const workoutSync = healthDaySync && req.headers['x-denoti-workout-sessions'] === 'v1';
    const healthDiscovery = healthDaySync && req.headers['x-denoti-health-discovery'] === 'v1';
    const folderSync = req.headers['x-denoti-note-folders'] === 'v1';
    const sortSync = folderSync && req.headers['x-denoti-note-sort'] === 'v1';
    const colorSync = folderSync && req.headers['x-denoti-note-folder-colors'] === 'v1';
    const categoryHeader = req.headers['x-denoti-categories'];
    const devices = await store.trustDevices(auth, appRules);
    const here = devices.find(d => d.id === auth.deviceId);
    const categorySync = here?.trusted && typeof categoryHeader === 'string' && categoryAdvertisement.test(categoryHeader);
    if (here) {
      const device = [auth.profileId, here.id, here.publicKey] as const;
      // A device losing trust must also withdraw its previous declarations.
      // They cannot become visible again until it advertises as trusted.
      const advertise = (feature: DeviceFeature, enabled: boolean) =>
        feature.advertise(...device, here.trusted && enabled);
      const format = holidaySync ? 'holidays' : 'base';
      const areaFormat = workoutSync ? 'sessions' : healthDaySync ? 'days' : areaEntries ? 'entries' : 'none';
      // Always update every advertisement. One GET can change several
      // formats, but an unchanged refresh must never trigger a reply loop.
      const changed = [
        // Persisted rules can be withdrawn on the first GET after a restart.
        here.appRulesChanged ?? advertise(appRuleAds, here.appRules),
        advertise(accounts, accountSync),
        entries.advertise(...device, here.trusted ? areaFormat : undefined),
        advertise(goals, goalSync),
        advertise(reminders, reminderSync),
        advertise(alarms, alarmSync),
        advertise(counter, counterSync),
        advertise(relationships, relationshipSync),
        advertise(attachments, attachmentSync),
        advertise(noteFolders, folderSync),
        advertise(noteSort, sortSync),
        advertise(noteFolderColors, colorSync),
        preferences.advertise(...device, here.trusted && preferenceSync ? format : undefined),
        advertise(statsPreferences, statsSync),
        advertise(screenTime, screenTimeSync),
        categories.advertise(...device, categorySync ? categoryHeader : undefined),
      ];
      if (here.trusted && changed.some(Boolean)) relay.rosterChanged(auth.profileId, auth.deviceId);
    }
    // Older clients reject every unexpected property on a device.
    return { devices: devices.map(({ id, platform, publicKey, trusted, appRules: rules }) => {
      const format = areaEntries && trusted ? entries.current(auth.profileId, id, publicKey) : undefined;
      const hasEntries = format !== undefined && format.value !== 'none';
      const hasHealth = healthDaySync && (format?.value === 'days' || format?.value === 'sessions');
      const hasGoals = goalSync && hasEntries && goals.supports(auth.profileId, id, publicKey);
      const hasReminders = reminderSync && hasGoals && reminders.supports(auth.profileId, id, publicKey);
      const hasCounter = counterSync && hasReminders && counter.supports(auth.profileId, id, publicKey);
      const preferenceFormat = preferenceSync && trusted && preferences.value(auth.profileId, id, publicKey);
      const hasFolders = folderSync && trusted && noteFolders.supports(auth.profileId, id, publicKey);
      const categoryVersion = categorySync && trusted && categories.value(auth.profileId, id, publicKey);
      return {
        id, platform, publicKey, trusted,
        ...(appRules && { appRules: rules }),
        ...(accountSync && { accountSync: trusted && accounts.supports(auth.profileId, id, publicKey) }),
        ...(areaEntries && { areaEntries: hasEntries }),
        ...(goalSync && { goals: hasGoals }),
        ...(reminderSync && { reminders: hasReminders }),
        ...(alarmSync && { alarms: hasReminders && alarms.supports(auth.profileId, id, publicKey) }),
        ...(counterSync && { counter: hasCounter }),
        ...(relationshipSync && { relationships: hasCounter && relationships.supports(auth.profileId, id, publicKey) }),
        ...(attachmentSync && { attachments: trusted && attachments.supports(auth.profileId, id, publicKey) }),
        ...(preferenceSync && { preferences: Boolean(preferenceFormat) }),
        ...(statsSync && { statsPreferences: Boolean(preferenceFormat) && statsPreferences.supports(auth.profileId, id, publicKey) }),
        ...(screenTimeSync && { screenTime: trusted && screenTime.supports(auth.profileId, id, publicKey) }),
        ...(healthDaySync && { healthDays: hasHealth }),
        ...(workoutSync && { workoutSessions: format?.value === 'sessions' }),
        // Round down to avoid disclosing request times or changing the
        // cached format on every GET. An ordinary refresh emits no hint.
        ...(healthDiscovery && here?.trusted && trusted && (!format || hasHealth) && {
          healthSupportUntil: format ? Math.floor(format.expires / 86_400_000) * 86_400_000 : 0,
        }),
        ...(holidaySync && { holidayPreferences: preferenceFormat === 'holidays' }),
        ...(folderSync && { noteFolders: hasFolders }),
        ...(sortSync && { noteSort: hasFolders && noteSort.supports(auth.profileId, id, publicKey) }),
        ...(colorSync && { noteFolderColors: hasFolders && noteFolderColors.supports(auth.profileId, id, publicKey) }),
        ...(categoryVersion && { categories: categoryVersion }),
      };
    }) };
  });
  for (const [url, mode] of [['/v1/trust', 'manual'], ['/v1/trust/account', 'account']] as const) {
    app.post(url, async (req, reply) => {
      const body = fields(req, ['publicKey']);
      if (!isDevicePublicKey(body?.publicKey)) return invalid(reply);
      const auth = principal(req);
      if (!await store.enroll(auth, body.publicKey, mode)) return conflict(reply);
      const device = [auth.profileId, auth.deviceId, body.publicKey] as const;
      const changed = accounts.advertise(...device, mode === 'account');
      // A retry does not extend a pending request's five-minute lifetime.
      const previous = registrations.value(...device);
      if (mode === 'account') registrations.advertise(...device, 'approved');
      else if (!previous) registrations.advertise(...device, 'pending', 5 * 60_000);
      if (changed || !previous || (mode === 'account' && previous === 'pending')) {
        relay.rosterChanged(auth.profileId, auth.deviceId);
      }
      return reply.code(204).send();
    });
  }
  app.post('/v1/trust/approve', async (req, reply) => {
    const body = fields(req, ['deviceId', 'publicKey']);
    if (!body || typeof body.deviceId !== 'string' || !uuid.test(body.deviceId) ||
        !isDevicePublicKey(body.publicKey)) return invalid(reply);
    const auth = principal(req);
    if (body.deviceId === auth.deviceId) return invalid(reply);
    if (!await store.approve(auth, body.deviceId, body.publicKey)) return conflict(reply);
    if (registrations.advertise(auth.profileId, body.deviceId, body.publicKey, 'approved')) {
      relay.rosterChanged(auth.profileId);
    }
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
    relay.rosterChanged(auth.profileId, deviceId);
    return reply.code(204).send();
  });
  app.delete('/v1/me', async (req, reply) => {
    const auth = principal(req);
    if (!await store.deleteProfile(auth)) return denied(reply);
    relay.disconnect(auth.profileId);
    return reply.code(204).send();
  });
}
