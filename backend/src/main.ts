import { Pool } from 'pg';
import { buildApp } from './app.js';
import { configureProviders } from './oidc.js';
import { PostgresStore } from './store.js';

async function main() {
  const database = new URL(process.env.DATABASE_URL ?? '');
  const port = Number(process.env.PORT ?? 8787);
  if (!['postgres:', 'postgresql:'].includes(database.protocol) ||
      !Number.isInteger(port) || port < 1 || port > 65535) throw new Error();
  const pool = new Pool({ connectionString: database.href, max: 10,
    connectionTimeoutMillis: 5000, statement_timeout: 5000 });
  pool.on('error', () => console.error('Database connection unavailable.'));
  const app = await buildApp(new PostgresStore(pool), configureProviders(process.env), {
    trustLoopbackProxy: process.env.DENOTI_TRUST_LOOPBACK_PROXY === 'true',
  });
  app.addHook('onClose', async () => pool.end());
  try {
    await pool.query('SELECT 1 FROM denoti.sessions LIMIT 0');
    await app.listen({ host: '127.0.0.1', port });
    console.log('Denoti relay listening on 127.0.0.1:' + port);
  } catch (error) {
    await app.close();
    throw error;
  }
  const stop = () => { void app.close(); };
  process.once('SIGTERM', stop);
  process.once('SIGINT', stop);
}

main().catch(() => {
  console.error('Relay startup failed. Check DATABASE_URL, migrations, PORT and login configuration.');
  process.exitCode = 1;
});
