import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import type { Pool, PoolClient } from 'pg';

export type Principal = { profileId: string; deviceId: string; sessionId: string };
type Device = { id: string; platform: string };

export interface Store {
  authenticate(token: string): Promise<Principal | null>;
  active(principal: Principal): Promise<boolean>;
  devices(profileId: string): Promise<Device[]>;
  providers(profileId: string): Promise<string[]>;
  revoke(principal: Principal): Promise<void>;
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

export class PostgresStore implements Store {
  constructor(private readonly pool: Pool) {}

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

type Credential<Platform extends string> = { deviceId: string; platform: Platform; token: string };
type DevelopmentPair = {
  profileId: string;
  devices: [Credential<'ios'>, Credential<'macos'>];
};

// For the local CLI and isolated integration tests only. No HTTP route issues tokens.
export async function provisionPair(
  pool: Pool,
  deliver?: (pair: DevelopmentPair) => Promise<void>,
): Promise<DevelopmentPair> {
  const credential = <T extends string>(platform: T): Credential<T> => ({
    deviceId: randomUUID(),
    platform,
    token: randomBytes(32).toString('base64url'),
  });
  const pair: DevelopmentPair = {
    profileId: randomUUID(),
    devices: [credential('ios'), credential('macos')],
  };
  return transaction(pool, async client => {
    await client.query('INSERT INTO denoti.profiles (id) VALUES ($1)', [pair.profileId]);
    for (const device of pair.devices) {
      await client.query(`
        INSERT INTO denoti.devices (profile_id, id, platform) VALUES ($1, $2, $3)
      `, [pair.profileId, device.deviceId, device.platform]);
      await client.query(`
        INSERT INTO denoti.sessions (profile_id, device_id, token_digest, expires_at)
        VALUES ($1, $2, $3, now() + interval '1 hour')
      `, [pair.profileId, device.deviceId, tokenDigest(device.token)]);
    }
    await deliver?.(pair);
    return pair;
  });
}
