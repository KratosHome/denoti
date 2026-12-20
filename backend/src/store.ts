import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import type { Pool, PoolClient } from 'pg';
import type { Identity } from './oidc.js';

export type Principal = { profileId: string; deviceId: string; sessionId: string };
export type Platform = 'ios' | 'macos' | 'android' | 'linux' | 'windows';
export type SessionGrant = Principal & { token: string; expiresAt: string };
type Device = { id: string; platform: string };

export interface Store {
  authenticate(token: string): Promise<Principal | null>;
  active(principal: Principal): Promise<boolean>;
  devices(profileId: string): Promise<Device[]>;
  providers(profileId: string): Promise<string[]>;
  revoke(principal: Principal): Promise<void>;
}

export interface AuthStore extends Store {
  signIn(identity: Identity, platform: Platform): Promise<SessionGrant>;
  link(principal: Principal, identity: Identity): Promise<boolean>;
}

function tokenDigest(token: string) {
  return createHash('sha256').update(token).digest();
}

const activeSession = `
  SELECT s.profile_id AS "profileId", s.device_id AS "deviceId", s.id AS "sessionId"
    FROM denoti.sessions s
    JOIN denoti.devices d ON d.profile_id = s.profile_id AND d.id = s.device_id
   WHERE s.revoked_at IS NULL AND d.revoked_at IS NULL AND s.expires_at > statement_timestamp()
`;

// Lock even when the identity does not exist yet. Competing sign-ins and
// explicit links must observe the same owner after the first claim commits.
async function lockIdentity(client: PoolClient, { issuer, subject }: Identity) {
  await client.query('SELECT pg_advisory_xact_lock(hashtext($1), hashtext($2))', [issuer, subject]);
}

async function issueSession(
  client: PoolClient, profileId: string, platform: Platform,
): Promise<SessionGrant> {
  const deviceId = randomUUID();
  const token = randomBytes(32).toString('base64url');
  await client.query(
    'INSERT INTO denoti.devices (profile_id, id, platform) VALUES ($1, $2, $3)',
    [profileId, deviceId, platform],
  );
  const { rows } = await client.query<{ id: string; expires_at: Date }>(`
    INSERT INTO denoti.sessions (profile_id, device_id, token_digest, expires_at)
    VALUES ($1, $2, $3, now() + interval '1 hour') RETURNING id, expires_at
  `, [profileId, deviceId, tokenDigest(token)]);
  const session = rows[0]!;
  return { profileId, deviceId, sessionId: session.id, token, expiresAt: session.expires_at.toISOString() };
}

export class PostgresStore implements AuthStore {
  constructor(private readonly pool: Pool) {}

  async signIn(identity: Identity, platform: Platform) {
    return transaction(this.pool, async client => {
      await lockIdentity(client, identity);
      const { issuer, subject, provider } = identity;
      const { rows } = await client.query<{ profile_id: string; provider: string }>(`
        SELECT profile_id, provider FROM denoti.login_methods
         WHERE issuer = $1 AND subject = $2 FOR SHARE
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

  async link({ profileId, deviceId, sessionId }: Principal, identity: Identity) {
    return transaction(this.pool, async client => {
      await lockIdentity(client, identity);
      // Both rows remain locked against revocation until the transaction ends.
      const session = await client.query(activeSession + `
        AND s.profile_id = $1 AND s.device_id = $2 AND s.id = $3 FOR SHARE OF s, d
      `, [profileId, deviceId, sessionId]);
      if (!session.rowCount) return false;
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

  async active({ profileId, deviceId, sessionId }: Principal) {
    const result = await this.pool.query(
      activeSession + ' AND s.profile_id = $1 AND s.device_id = $2 AND s.id = $3',
      [profileId, deviceId, sessionId],
    );
    return result.rowCount === 1;
  }

  async devices(profileId: string) {
    const { rows } = await this.pool.query<Device>(`
      SELECT id, platform FROM denoti.devices
       WHERE profile_id = $1 AND revoked_at IS NULL ORDER BY created_at, id
    `, [profileId]);
    return rows;
  }

  async providers(profileId: string) {
    const { rows } = await this.pool.query<{ provider: string }>(`
      SELECT provider FROM denoti.login_methods WHERE profile_id = $1 ORDER BY provider
    `, [profileId]);
    return rows.map(row => row.provider);
  }

  async revoke({ profileId, deviceId, sessionId }: Principal) {
    await this.pool.query(`
      UPDATE denoti.sessions SET revoked_at = now()
       WHERE profile_id = $1 AND device_id = $2 AND id = $3 AND revoked_at IS NULL
    `, [profileId, deviceId, sessionId]);
  }
}

async function transaction<T>(pool: Pool, run: (client: PoolClient) => Promise<T>): Promise<T> {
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
  const sql = await readFile('migrations/001_identity.sql', 'utf8');
  await transaction(pool, async client => {
    // Serialize simultaneous initialization by development and test processes.
    await client.query("SELECT pg_advisory_xact_lock(hashtext('denoti.migrations'))");
    await client.query(sql);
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
      return { deviceId, platform, token };
    }
    const pair: DevelopmentPair = {
      profileId, devices: [await credential('ios'), await credential('macos')],
    };
    await deliver?.(pair);
    return pair;
  });
}
