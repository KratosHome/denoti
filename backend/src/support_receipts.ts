import { createHmac } from 'node:crypto';
import ipaddr from 'ipaddr.js';
import type { Pool } from 'pg';
import { transaction } from './store.js';
import type { SupportReceipts } from './support_telegram.js';

// Fastify accepts forwarded addresses only from the configured loopback proxy.
// Keep all four IPv4 bytes (including mapped IPv4), or the first 64 bits of IPv6.
export function supportNetwork(ip: string) {
  return Buffer.from(ipaddr.process(ip).toByteArray().slice(0, 8)).toString('hex');
}

export class PostgresSupportReceipts implements SupportReceipts {
  readonly #key: Buffer | undefined;

  constructor(private readonly pool: Pool, secret: string) {
    if (secret) this.#key = createHmac('sha256', secret).update('denoti/support/quota/v1').digest();
  }

  async prepare() {
    // Upgrade the optional support table in place. Existing receipts still deduplicate.
    await transaction(this.pool, async client => {
      await client.query('ALTER TABLE denoti.support_receipts ADD COLUMN IF NOT EXISTS sender_tag bytea');
      await client.query(`CREATE INDEX IF NOT EXISTS support_receipts_sender_time
        ON denoti.support_receipts (sender_tag, created_at)`);
    });
  }

  async claim(id: string, network: string): ReturnType<SupportReceipts['claim']> {
    if (!this.#key) throw new Error('Support unavailable');
    const tag = createHmac('sha256', this.#key).update(network).digest();
    return transaction(this.pool, async client => {
      // Acquire the network lock in a separate statement so the count sees the last commit.
      await client.query('SELECT pg_advisory_xact_lock($1::bigint)', [tag.readBigInt64BE().toString()]);
      const claimed = await client.query(`
        INSERT INTO denoti.support_receipts AS r (id, sender_tag, created_at)
        SELECT $1::uuid, $2::bytea, statement_timestamp()
        WHERE (SELECT count(*) FROM denoti.support_receipts
          WHERE sender_tag = $2 AND created_at > statement_timestamp() - interval '24 hours') < 5
        ON CONFLICT (id) DO UPDATE SET sent = false, sender_tag = excluded.sender_tag,
          created_at = excluded.created_at
        WHERE r.created_at <= excluded.created_at - interval '24 hours'`, [id, tag]);
      if (claimed.rowCount) return 'new';
      const existing = await client.query(`
        SELECT sent FROM denoti.support_receipts
        WHERE id = $1 AND created_at > statement_timestamp() - interval '24 hours'`, [id]);
      if (!existing.rowCount) return 'daily_limit';
      return existing.rows[0].sent ? 'sent' : 'unknown';
    });
  }

  async status(id: string): Promise<'sent' | 'unknown'> {
    const existing = await this.pool.query(`
      SELECT sent FROM denoti.support_receipts
      WHERE id = $1 AND created_at > now() - interval '24 hours'`, [id]);
    return existing.rows[0]?.sent ? 'sent' : 'unknown';
  }

  async confirm(id: string) {
    await this.pool.query('UPDATE denoti.support_receipts SET sent = true WHERE id = $1', [id]);
  }

  async release(id: string) {
    await this.pool.query('DELETE FROM denoti.support_receipts WHERE id = $1 AND NOT sent', [id]);
  }

  async purge() {
    await this.pool.query("DELETE FROM denoti.support_receipts WHERE created_at <= now() - interval '24 hours'");
  }
}
