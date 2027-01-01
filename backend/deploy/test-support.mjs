// Run manually on the Mac with Node >=22.19. Never retry an ambiguous delivery.
import { randomUUID } from 'node:crypto';
import { lookup } from 'node:dns/promises';
import { constants } from 'node:fs';
import { open } from 'node:fs/promises';
import { parseEnv } from 'node:util';
import { supportMessage, telegramSender } from '../src/support_telegram.ts';

async function loadSender() {
  const file = await open(new URL('../.env.support', import.meta.url),
    constants.O_RDONLY | constants.O_NOFOLLOW);
  try {
    const stat = await file.stat();
    if (!stat.isFile() || stat.uid !== process.getuid() || stat.mode & 0o077 || stat.size > 1024) return;
    return telegramSender(parseEnv(await file.readFile('utf8')));
  } finally {
    await file.close();
  }
}

const send = await loadSender().catch(() => undefined);
const message = supportMessage({
  id: randomUUID(),
  topic: 'question',
  message: 'Тест Denoti ✅ Перевірка доставки звернення з форми підтримки. Відповідати не потрібно.',
});
if (!send || !message) {
  console.error('SUPPORT_TEST=config_error (check backend/.env.support, mode 600)');
  process.exitCode = 1;
} else if (process.argv.length !== 3 || process.argv[2] !== '--send') {
  console.log('SUPPORT_TEST=config_ok (add --send to send one test message)');
} else if (!await lookup('api.telegram.org').catch(() => false)) {
  console.error('SUPPORT_TEST=offline (nothing sent)');
  process.exitCode = 1;
} else {
  const status = await send(message.text);
  console.log('SUPPORT_TEST=' + status + ' id=' + message.id);
  if (status !== 'sent') process.exitCode = 1;
}
