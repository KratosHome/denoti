import {
  createHash, createPublicKey, diffieHellman, generateKeyPairSync, randomBytes, randomUUID,
} from 'node:crypto';
import { readFile } from 'node:fs/promises';
import type { Pool, PoolClient } from 'pg';
import type { Identity } from './oidc.js';

export type Principal = { profileId: string; deviceId: string; sessionId: string };
export type Platform = 'ios' | 'macos' | 'android' | 'linux' | 'windows';
export type SessionGrant = Principal & { token: string; expiresAt: string };
type Device = { id: string; platform: string };
export type TrustDevice = Device & {
  publicKey: string; trusted: boolean; appRules: boolean; appRulesChanged?: boolean;
};
export type RotatedGrant = SessionGrant & { refreshToken: string };

export interface Store {
  authenticate(token: string): Promise<Principal | null>;
  active(principal: Principal): Promise<boolean>;
  devices(profileId: string, recipient?: Principal): Promise<Device[]>;
  providers(profileId: string): Promise<string[]>;
  revoke(principal: Principal): Promise<void>;
}

export interface AuthStore extends Store {
  signIn(identity: Identity, platform: Platform): Promise<SessionGrant>;
  link(principal: Principal, identity: Identity): Promise<boolean>;
}

const MAX_QUEUE_ROWS = 16_384;
const MAX_QUEUE_BYTES = 64 * 1024 * 1024;
type Enqueued = { type: 'queued'; expiresAt: string } | { type: 'ack'; ciphertext: Buffer };
type QueuedChange = { operationId: string; ciphertext: Buffer };

export interface QueueStore {
  enqueue(auth: Principal, to: string, operationId: string, ciphertext: Buffer): Promise<Enqueued | null>;
  pendingSenders(auth: Principal): Promise<string[]>;
  nextChange(auth: Principal, from: string): Promise<QueuedChange | null>;
  acknowledge(auth: Principal, from: string, operationId: string, ciphertext: Buffer): Promise<boolean>;
  settle(auth: Principal, to: string, operationId: string): Promise<boolean>;
  supersede(auth: Principal, to: string, operationId: string): Promise<boolean>;
  purgeQueue(): Promise<number>;
}

export interface TrustStore extends AuthStore, QueueStore {
  trustDevices(auth: Principal, appRules: boolean): Promise<TrustDevice[]>;
  enroll(auth: Principal, publicKey: string, mode?: 'manual' | 'account'): Promise<boolean>;
  approve(auth: Principal, deviceId: string, publicKey: string): Promise<boolean>;
  trusted(auth: Principal): Promise<boolean>;
  renew(auth: Principal): Promise<string | null>;
  rotate(refreshToken: string): Promise<RotatedGrant | null>;
  revokeDevice(auth: Principal, deviceId: string): Promise<boolean>;
  deleteProfile(auth: Principal): Promise<boolean>;
}

function tokenDigest(token: string) {
  return createHash('sha256').update(token).digest();
}

// Pins compare exact bytes, so a coordinate must have a single encoding.
const fieldLimit = Buffer.from('7f' + 'ff'.repeat(30) + 'ed', 'hex');
export function isDevicePublicKey(value: unknown): value is string {
  if (typeof value !== 'string' || !/^[A-Za-z0-9_-]{43}$/.test(value)) return false;
  const bytes = Buffer.from(value, 'base64url');
  if (bytes.toString('base64url') !== value || bytes.reverse().compare(fieldLimit) >= 0) return false;
  try {
    const publicKey = createPublicKey({ format: 'jwk', key: { kty: 'OKP', crv: 'X25519', x: value } });
    // Ask OpenSSL to reject unusable public keys with a disposable validation key.
    const { privateKey } = generateKeyPairSync('x25519');
    const probe = diffieHellman({ privateKey, publicKey });
    const valid = !probe.equals(Buffer.alloc(32));
    probe.fill(0);
    return valid;
  } catch {
    return false;
  }
}

const activeSession = `
  SELECT s.profile_id AS "profileId", s.device_id AS "deviceId", s.id AS "sessionId"
    FROM denoti.sessions s
    JOIN denoti.devices d ON d.profile_id = s.profile_id AND d.id = s.device_id
   WHERE s.revoked_at IS NULL AND d.revoked_at IS NULL AND s.expires_at > statement_timestamp()
`;

const currentSession = activeSession +
  ' AND s.profile_id = $1 AND s.device_id = $2 AND s.id = $3';
const trustedSession = currentSession + ' AND d.trusted_at IS NOT NULL';
const principalIds = (auth: Principal) => [auth.profileId, auth.deviceId, auth.sessionId];

// An expired access grant can still be renewed by its trusted device. Once
// both grants expire, the device must enroll again with fresh credentials.
const liveDevice = `
  d.revoked_at IS NULL AND EXISTS (
    SELECT 1 FROM denoti.sessions g
     WHERE g.profile_id = d.profile_id AND g.device_id = d.id AND g.revoked_at IS NULL
       AND (g.expires_at > statement_timestamp() OR g.refresh_expires_at > statement_timestamp())
  )`;

// Session expiry while the sender is offline must not invalidate an accepted
// packet. Logout and revocation delete that device's rows transactionally.
const inbox = `
  FROM denoti.sync_queue q
  JOIN denoti.devices d ON d.profile_id = q.profile_id AND d.id = q.sender_id
  WHERE q.profile_id = $1 AND q.recipient_id = $2 AND EXISTS (${trustedSession})
    AND q.ciphertext IS NOT NULL AND q.expires_at > statement_timestamp()
    AND d.trusted_at IS NOT NULL AND d.revoked_at IS NULL
`;

// Preserve the key needed to open an incoming change or recover an ACK for
// this device's outgoing change. Neither exception authorizes a new upload.
const visibleDevice = `(
  (${liveDevice}) OR d.id IN (SELECT q.sender_id ${inbox})
  OR (d.trusted_at IS NOT NULL AND d.revoked_at IS NULL AND EXISTS (${trustedSession}) AND EXISTS (
    SELECT 1 FROM denoti.sync_queue q
     WHERE q.profile_id = $1 AND q.sender_id = $2 AND q.recipient_id = d.id
       AND q.receipt IS NOT NULL AND q.expires_at > statement_timestamp()
  ))
)`;
const queueKey = 'profile_id = $1 AND sender_id = $2 AND recipient_id = $3 AND operation_id = $4';

async function hasTrustedDevice(client: PoolClient, profileId: string) {
  const result = await client.query(`
    SELECT 1 FROM denoti.devices d
     WHERE d.profile_id = $1 AND d.trusted_at IS NOT NULL AND ${liveDevice} LIMIT 1
  `, [profileId]);
  return result.rowCount === 1;
}

// Lock before inspecting trust. In particular, concurrent first enrollments
// and a last-device logout must not both observe an empty trusted set.
async function lockProfile(client: PoolClient, profileId: string) {
  const result = await client.query('SELECT id FROM denoti.profiles WHERE id = $1 FOR UPDATE', [profileId]);
  return result.rowCount === 1;
}

async function authorize(client: PoolClient, auth: Principal, requireTrust = true) {
  if (!await lockProfile(client, auth.profileId)) return false;
  const session = await client.query(requireTrust ? trustedSession : currentSession, principalIds(auth));
  return session.rowCount === 1;
}

async function revokeFamily(client: PoolClient, profileId: string, deviceId: string) {
  const result = await client.query(`
    UPDATE denoti.devices SET revoked_at = statement_timestamp()
     WHERE profile_id = $1 AND id = $2 AND revoked_at IS NULL
  `, [profileId, deviceId]);
  if (!result.rowCount) return false;
  await client.query(`
    DELETE FROM denoti.sync_queue WHERE profile_id = $1 AND (sender_id = $2 OR recipient_id = $2)
  `, [profileId, deviceId]);
  await client.query(`
    UPDATE denoti.sessions SET revoked_at = statement_timestamp()
     WHERE profile_id = $1 AND device_id = $2 AND revoked_at IS NULL
  `, [profileId, deviceId]);
  return true;
}

// Lock even when the identity does not exist yet. Competing sign-ins and
// explicit links must observe the same owner after the first claim commits.
async function lockIdentity(client: PoolClient, { issuer, subject }: Identity) {
  await client.query('SELECT pg_advisory_xact_lock(hashtext($1), hashtext($2))', [issuer, subject]);
}

async function issueSession(
  client: PoolClient, profileId: string, platform: Platform,
): Promise<SessionGrant> {
  const deviceId = randomUUID();
  await client.query(
    'INSERT INTO denoti.devices (profile_id, id, platform) VALUES ($1, $2, $3)',
    [profileId, deviceId, platform],
  );
  return accessGrant(client, profileId, deviceId);
}

async function accessGrant(
  client: PoolClient, profileId: string, deviceId: string,
): Promise<SessionGrant> {
  const token = randomBytes(32).toString('base64url');
  const { rows } = await client.query<{ id: string; expires_at: Date }>(`
    INSERT INTO denoti.sessions (profile_id, device_id, token_digest, created_at, expires_at)
    VALUES ($1, $2, $3, statement_timestamp(), statement_timestamp() + interval '1 hour')
    RETURNING id, expires_at
  `, [profileId, deviceId, tokenDigest(token)]);
  const session = rows[0]!;
  return { profileId, deviceId, sessionId: session.id, token, expiresAt: session.expires_at.toISOString() };
}

async function refreshGrant(client: PoolClient, sessionId: string) {
  const refreshToken = randomBytes(32).toString('base64url');
  const result = await client.query(`
    UPDATE denoti.sessions
       SET refresh_digest = $2, refresh_expires_at = statement_timestamp() + interval '30 days'
     WHERE id = $1 AND refresh_digest IS NULL AND revoked_at IS NULL
       AND expires_at > statement_timestamp()
  `, [sessionId, tokenDigest(refreshToken)]);
  return result.rowCount ? refreshToken : null;
}

export class PostgresStore implements TrustStore {
  constructor(private readonly pool: Pool) {}

  async signIn(identity: Identity, platform: Platform) {
    return transaction(this.pool, async client => {
      await lockIdentity(client, identity);
      const { issuer, subject, provider } = identity;
      const { rows } = await client.query<{ profile_id: string; provider: string }>(`
        SELECT profile_id, provider FROM denoti.login_methods m
          JOIN denoti.profiles p ON p.id = m.profile_id
         WHERE issuer = $1 AND subject = $2 FOR UPDATE OF p
      `, [issuer, subject]);
      const existing = rows[0];
      if (existing && existing.provider !== provider) throw new Error('Identity provider mismatch');
      const profileId = existing?.profile_id ?? randomUUID();
      if (!existing) {
        await client.query('INSERT INTO denoti.profiles (id) VALUES ($1)', [profileId]);
        await client.query(`
          INSERT INTO denoti.login_methods (profile_id, provider, issuer, subject)
          VALUES ($1, $2, $3, $4)
        `, [profileId, provider, issuer, subject]);
      }
      return issueSession(client, profileId, platform);
    });
  }

  async link(auth: Principal, identity: Identity) {
    const { profileId } = auth;
    return transaction(this.pool, async client => {
      await lockIdentity(client, identity);
      if (!await authorize(client, auth, false)) return false;
      if (await hasTrustedDevice(client, profileId) &&
          !(await client.query(trustedSession, principalIds(auth))).rowCount) return false;
      const params = [profileId, identity.provider, identity.issuer, identity.subject];
      const inserted = await client.query(`
        INSERT INTO denoti.login_methods (profile_id, provider, issuer, subject)
        VALUES ($1, $2, $3, $4) ON CONFLICT DO NOTHING
      `, params);
      if (inserted.rowCount) return true;
      // A retry is successful only for the exact same existing association.
      const existing = await client.query(`
        SELECT 1 FROM denoti.login_methods
         WHERE profile_id = $1 AND provider = $2 AND issuer = $3 AND subject = $4
      `, params);
      return existing.rowCount === 1;
    });
  }

  async authenticate(token: string) {
    if (!/^[A-Za-z0-9_-]{43}$/.test(token)) return null;
    const { rows } = await this.pool.query<Principal>(
      activeSession + ' AND s.token_digest = $1', [tokenDigest(token)],
    );
    return rows[0] ?? null;
  }

  async active(auth: Principal) {
    const result = await this.pool.query(currentSession, principalIds(auth));
    return result.rowCount === 1;
  }

  async trusted(auth: Principal) {
    const result = await this.pool.query(trustedSession, principalIds(auth));
    return result.rowCount === 1;
  }

  async trustDevices(auth: Principal, appRules?: boolean): Promise<TrustDevice[]> {
    const { rows } = await this.pool.query<Device & {
      public_key: Buffer; trusted: boolean; app_rules: boolean; app_rules_changed: boolean;
    }>(`
      WITH caller AS (${currentSession}), advertised AS (
        UPDATE denoti.devices SET app_rules = $4
         WHERE profile_id = $1 AND id = $2 AND app_rules <> $4 AND EXISTS (SELECT 1 FROM caller)
         RETURNING id, app_rules
      )
      SELECT d.id, d.platform, d.public_key, d.trusted_at IS NOT NULL AS trusted,
             COALESCE(a.app_rules, d.app_rules) AS app_rules, a.id IS NOT NULL AS app_rules_changed
        FROM denoti.devices d
        LEFT JOIN advertised a ON a.id = d.id
       WHERE d.profile_id = $1 AND EXISTS (SELECT 1 FROM caller) AND ${visibleDevice}
         AND (d.trusted_at IS NOT NULL OR d.pending_until > statement_timestamp())
       ORDER BY d.created_at, d.id
    `, [...principalIds(auth), appRules]);
    return rows.map(({ id, platform, public_key, trusted, app_rules, app_rules_changed }) => ({
      id, platform, publicKey: public_key.toString('base64url'), trusted, appRules: app_rules,
      ...(id === auth.deviceId && appRules !== undefined && { appRulesChanged: app_rules_changed }),
    }));
  }

  async enroll(auth: Principal, publicKey: string, mode: 'manual' | 'account' = 'manual') {
    if (!isDevicePublicKey(publicKey)) return false;
    const key = Buffer.from(publicKey, 'base64url');
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth, false)) return false;
      // Only the current, authenticated session can enroll its own immutable key.
      // Legacy requests still require approval after the first device.
      const trustNow = mode === 'account' || !await hasTrustedDevice(client, auth.profileId);
      const result = await client.query(`
        UPDATE denoti.devices d
           SET public_key = $3,
               trusted_at = CASE WHEN $4 THEN COALESCE(d.trusted_at, statement_timestamp()) ELSE d.trusted_at END,
               pending_until = CASE
                 WHEN $4 OR d.trusted_at IS NOT NULL THEN NULL
                 WHEN d.pending_until > statement_timestamp() THEN d.pending_until
                 ELSE statement_timestamp() + interval '5 minutes' END
         WHERE d.profile_id = $1 AND d.id = $2 AND d.revoked_at IS NULL
           AND (d.public_key IS NULL OR d.public_key = $3)
           AND NOT EXISTS (
             SELECT 1 FROM denoti.devices other
              WHERE other.profile_id = $1 AND other.id <> $2 AND other.public_key = $3
           )
      `, [auth.profileId, auth.deviceId, key, trustNow]);
      return result.rowCount === 1;
    });
  }

  async approve(auth: Principal, deviceId: string, publicKey: string) {
    if (auth.deviceId === deviceId || !isDevicePublicKey(publicKey)) return false;
    const key = Buffer.from(publicKey, 'base64url');
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth)) return false;
      const result = await client.query(`
        UPDATE denoti.devices d
           SET trusted_at = COALESCE(d.trusted_at, statement_timestamp()), pending_until = NULL
         WHERE d.profile_id = $1 AND d.id = $2 AND d.public_key = $3 AND ${liveDevice}
           AND (d.trusted_at IS NOT NULL OR d.pending_until > statement_timestamp())
      `, [auth.profileId, deviceId, key]);
      return result.rowCount === 1;
    });
  }

  async renew(auth: Principal) {
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth)) return null;
      return refreshGrant(client, auth.sessionId);
    });
  }

  async rotate(refreshToken: string): Promise<RotatedGrant | null> {
    if (!/^[A-Za-z0-9_-]{43}$/.test(refreshToken)) return null;
    return transaction(this.pool, async client => {
      const digest = tokenDigest(refreshToken);
      const owner = await client.query<{ profile_id: string }>(
        'SELECT profile_id FROM denoti.sessions WHERE refresh_digest = $1', [digest],
      );
      const profileId = owner.rows[0]?.profile_id;
      if (!profileId || !await lockProfile(client, profileId)) return null;
      const { rows } = await client.query<{ id: string; device_id: string; replay: boolean; expired: boolean }>(`
        SELECT s.id, s.device_id, s.revoked_at IS NOT NULL AS replay,
               s.refresh_expires_at <= statement_timestamp() AS expired
          FROM denoti.sessions s
          JOIN denoti.devices d ON d.id = s.device_id AND d.profile_id = s.profile_id
         WHERE s.refresh_digest = $1 AND d.profile_id = $2
           AND d.revoked_at IS NULL AND d.trusted_at IS NOT NULL
      `, [digest, profileId]);
      const previous = rows[0];
      if (!previous) return null;
      const deviceId = previous.device_id;
      if (previous.replay) {
        // Return normally so revocation survives the transaction.
        await revokeFamily(client, profileId, deviceId);
        return null;
      }
      if (previous.expired) return null;
      await client.query('UPDATE denoti.sessions SET revoked_at = statement_timestamp() WHERE id = $1',
        [previous.id]);
      const grant = await accessGrant(client, profileId, deviceId);
      const next = await refreshGrant(client, grant.sessionId);
      if (!next) throw new Error('Could not rotate session');
      return { ...grant, refreshToken: next };
    });
  }

  async enqueue(auth: Principal, to: string, operationId: string, ciphertext: Buffer): Promise<Enqueued | null> {
    if (auth.deviceId === to || ciphertext.length < 29 || ciphertext.length > 65564) return null;
    const ids = [auth.profileId, auth.deviceId, to, operationId];
    const digest = createHash('sha256').update(ciphertext).digest();
    return transaction(this.pool, async client => {
      // The same profile lock covers revocation, queue limits and insertion order.
      if (!await authorize(client, auth)) return null;
      const target = await client.query<{ live: boolean }>(`
        SELECT (${liveDevice}) AS live FROM denoti.devices d
         WHERE d.profile_id = $1 AND d.id = $2 AND d.trusted_at IS NOT NULL AND d.revoked_at IS NULL
      `, [auth.profileId, to]);
      if (!target.rowCount) return null;
      const { rows } = await client.query<{ digest: Buffer; receipt: Buffer | null; expires_at: Date }>(`
        SELECT digest, receipt, expires_at FROM denoti.sync_queue
         WHERE ${queueKey} AND expires_at > statement_timestamp()
      `, ids);
      const existing = rows[0];
      if (!target.rows[0]!.live && !existing?.receipt) return null;
      if (existing) {
        if (!existing.digest.equals(digest)) return null;
        if (existing.receipt) return { type: 'ack', ciphertext: existing.receipt };
        return { type: 'queued', expiresAt: existing.expires_at.toISOString() };
      }

      // Do not evict a different unacknowledged message to make room.
      const room = await client.query(`
        SELECT 1 FROM denoti.sync_queue
         WHERE profile_id = $1 AND expires_at > statement_timestamp()
        HAVING count(*) < $2 AND COALESCE(sum(octet_length(ciphertext)), 0) <= $3
      `, [auth.profileId, MAX_QUEUE_ROWS, MAX_QUEUE_BYTES - ciphertext.length]);
      if (!room.rowCount) return null;
      await client.query(`DELETE FROM denoti.sync_queue WHERE ${queueKey} AND expires_at <= statement_timestamp()`, ids);
      const result = await client.query<{ expires_at: Date }>(`
        INSERT INTO denoti.sync_queue (profile_id, sender_id, recipient_id, operation_id, digest, ciphertext)
        VALUES ($1, $2, $3, $4, $5, $6) RETURNING expires_at
      `, [...ids, digest, ciphertext]);
      return { type: 'queued', expiresAt: result.rows[0]!.expires_at.toISOString() };
    });
  }

  async pendingSenders(auth: Principal) {
    const { rows } = await this.pool.query<{ sender_id: string }>(`
      SELECT q.sender_id ${inbox}
       GROUP BY q.sender_id ORDER BY min(q.position)
    `, principalIds(auth));
    return rows.map(row => row.sender_id);
  }

  async nextChange(auth: Principal, from: string) {
    const { rows } = await this.pool.query<QueuedChange>(`
      SELECT q.operation_id AS "operationId", q.ciphertext ${inbox}
       AND q.sender_id = $4 ORDER BY q.position LIMIT 1
    `, [...principalIds(auth), from]);
    return rows[0] ?? null;
  }

  async acknowledge(auth: Principal, from: string, operationId: string, ciphertext: Buffer) {
    if (ciphertext.length !== 28) return false;
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth)) return false;
      const saved = await client.query(`
        UPDATE denoti.sync_queue SET ciphertext = NULL, receipt = $5
         WHERE operation_id = $4 AND ciphertext IS NOT NULL AND position = (
           SELECT position FROM denoti.sync_queue
            WHERE profile_id = $1 AND recipient_id = $2 AND sender_id = $3
              AND ciphertext IS NOT NULL AND expires_at > statement_timestamp()
            ORDER BY position LIMIT 1
         )
      `, [auth.profileId, auth.deviceId, from, operationId, ciphertext]);
      return saved.rowCount === 1;
    });
  }

  settle(auth: Principal, to: string, operationId: string) {
    return this.removeOperation(auth, to, operationId, 'settle');
  }

  supersede(auth: Principal, to: string, operationId: string) {
    return this.removeOperation(auth, to, operationId, 'supersede');
  }

  private async removeOperation(
    auth: Principal, to: string, operationId: string, command: 'settle' | 'supersede',
  ) {
    if (auth.deviceId === to) return false;
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth)) return false;
      const params = [auth.profileId, auth.deviceId, to, operationId, command === 'supersede'];
      // Both commands tolerate a lost confirmation. Only explicit supersession
      // permits cancelling ciphertext before an ACK, even after its deadline.
      const allowed = await client.query(`
        SELECT 1 FROM denoti.devices
         WHERE profile_id = $1 AND id = $3 AND trusted_at IS NOT NULL AND revoked_at IS NULL
           AND ($5::boolean OR NOT EXISTS (
             SELECT 1 FROM denoti.sync_queue WHERE ${queueKey} AND ciphertext IS NOT NULL
           ))
      `, params);
      if (!allowed.rowCount) return false;
      await client.query(`
        DELETE FROM denoti.sync_queue WHERE ${queueKey} AND ($5::boolean OR receipt IS NOT NULL)
      `, params);
      return true;
    });
  }

  async purgeQueue() {
    let removed = 0;
    for (;;) {
      const result = await this.pool.query(`
        DELETE FROM denoti.sync_queue WHERE position IN (
          SELECT position FROM denoti.sync_queue WHERE expires_at <= statement_timestamp()
           ORDER BY expires_at LIMIT 1000 FOR UPDATE SKIP LOCKED
        )
      `);
      const batch = result.rowCount ?? 0;
      removed += batch;
      if (batch < 1000) return removed;
    }
  }

  async devices(profileId: string, recipient?: Principal) {
    if (recipient && recipient.profileId !== profileId) return [];
    const filter = recipient ? `EXISTS (${trustedSession}) AND ${visibleDevice}` : liveDevice;
    const { rows } = await this.pool.query<Device>(`
      SELECT d.id, d.platform FROM denoti.devices d
       WHERE d.profile_id = $1 AND d.trusted_at IS NOT NULL AND ${filter}
       ORDER BY d.created_at, d.id
    `, recipient ? principalIds(recipient) : [profileId]);
    return rows;
  }

  async providers(profileId: string) {
    const { rows } = await this.pool.query<{ provider: string }>(`
      SELECT provider FROM denoti.login_methods WHERE profile_id = $1 ORDER BY provider
    `, [profileId]);
    return rows.map(row => row.provider);
  }

  async revoke(auth: Principal) {
    await transaction(this.pool, async client => {
      // Logout must still win if rotation retired this grant between HTTP
      // authentication and acquiring the profile lock.
      if (!await lockProfile(client, auth.profileId)) return;
      const session = await client.query(`
        SELECT 1 FROM denoti.sessions WHERE profile_id = $1 AND device_id = $2 AND id = $3
      `, principalIds(auth));
      if (session.rowCount) await revokeFamily(client, auth.profileId, auth.deviceId);
    });
  }

  async revokeDevice(auth: Principal, deviceId: string) {
    if (auth.deviceId === deviceId) return false;
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth)) return false;
      return revokeFamily(client, auth.profileId, deviceId);
    });
  }

  async deleteProfile(auth: Principal) {
    return transaction(this.pool, async client => {
      if (!await authorize(client, auth)) return false;
      const result = await client.query('DELETE FROM denoti.profiles WHERE id = $1', [auth.profileId]);
      return result.rowCount === 1;
    });
  }
}

export async function transaction<T>(pool: Pool, run: (client: PoolClient) => Promise<T>): Promise<T> {
  const client = await pool.connect();
  let discard = false;
  try {
    await client.query('BEGIN');
    const value = await run(client);
    await client.query('COMMIT');
    return value;
  } catch (error) {
    try {
      await client.query('ROLLBACK');
    } catch {
      discard = true;
    }
    throw error;
  } finally {
    client.release(discard);
  }
}

export async function migrate(pool: Pool): Promise<void> {
  const scripts = await Promise.all(['001_identity', '002_trust', '003_sync_queue', '004_app_rules']
    .map(name => readFile(`migrations/${name}.sql`, 'utf8')));
  await transaction(pool, async client => {
    // Serialize simultaneous initialization by development and test processes.
    await client.query("SELECT pg_advisory_xact_lock(hashtext('denoti.migrations'))");
    for (const sql of scripts) await client.query(sql);
  });
}

type Credential<T extends Platform> = { deviceId: string; platform: T; token: string };
type DevelopmentPair = {
  profileId: string;
  devices: [Credential<'ios'>, Credential<'macos'>];
};

// For the local CLI and isolated integration tests only.
export async function provisionPair(
  pool: Pool,
  deliver?: (pair: DevelopmentPair) => Promise<void>,
): Promise<DevelopmentPair> {
  return transaction(pool, async client => {
    const profileId = randomUUID();
    await client.query('INSERT INTO denoti.profiles (id) VALUES ($1)', [profileId]);
    async function credential<T extends Platform>(platform: T): Promise<Credential<T>> {
      const { deviceId, token } = await issueSession(client, profileId, platform);
      const key = generateKeyPairSync('x25519').publicKey.export({ format: 'jwk' });
      await client.query(`
        UPDATE denoti.devices SET trusted_at = now(), public_key = $2 WHERE id = $1
      `, [deviceId, Buffer.from(key.x!, 'base64url')]);
      return { deviceId, platform, token };
    }
    const pair: DevelopmentPair = {
      profileId, devices: [await credential('ios'), await credential('macos')],
    };
    await deliver?.(pair);
    return pair;
  });
}
