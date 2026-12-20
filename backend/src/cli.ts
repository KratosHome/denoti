import { open, unlink } from 'node:fs/promises';
import { Pool } from 'pg';
import { migrate, provisionPair } from './store.js';

function localDevelopmentDatabase(url: URL) {
  return process.env.NODE_ENV === 'development' &&
    (url.hostname === '127.0.0.1' || url.hostname === '[::1]') &&
    !url.search && !url.hash && url.pathname.length > 1;
}

async function writePair(pool: Pool, file: string) {
  const output = await open(file, 'wx', 0o600);
  try {
    await provisionPair(pool, async pair => {
      await output.writeFile(JSON.stringify(pair) + '\n', 'utf8');
      await output.sync();
    });
  } catch (error) {
    await unlink(file);
    throw error;
  } finally {
    await output.close();
  }
}

async function main() {
  const [command, file, ...rest] = process.argv.slice(2);
  const url = new URL(process.env.DATABASE_URL ?? '');
  if (!['postgres:', 'postgresql:'].includes(url.protocol)) throw new Error();
  const pool = new Pool({ connectionString: url.href, max: 1, connectionTimeoutMillis: 5000 });
  try {
    if (command === 'migrate' && file === undefined) {
      await migrate(pool);
      console.log('Identity and sync queue schema ready.');
    } else if (command === 'provision' && file && !rest.length && localDevelopmentDatabase(url)) {
      await writePair(pool, file);
      console.log('Development credentials saved. Sessions expire in one hour.');
    } else {
      console.error('Use migrate or provision <new-file> with NODE_ENV=development and a local database.');
      process.exitCode = 1;
    }
  } finally {
    await pool.end();
  }
}

// Database errors can include connection parameters or bound identity values.
main().catch(() => {
  console.error('Database command failed. Check DATABASE_URL, migration and output path.');
  process.exitCode = 1;
});
