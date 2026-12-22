// Run from backend/. Only public dependency metadata goes to the npm registry.
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { isDeepStrictEqual } from 'node:util';

const source = process.argv[2] ?? process.cwd();
const read = name => JSON.parse(readFileSync(join(source, name), 'utf8'));
const severities = ['high', 'critical', 'moderate', 'low'];

function verify() {
  const manifest = read('package.json');
  const lock = read('package-lock.json');
  const root = lock.packages[''];
  if (lock.lockfileVersion !== 3 || manifest.name !== lock.name || manifest.version !== lock.version ||
      root.name !== manifest.name || root.version !== manifest.version) throw new Error();

  const project = { name: 'audit-root', version: '0.0.0', private: true };
  for (const section of ['dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies']) {
    if (!isDeepStrictEqual(manifest[section], root[section])) throw new Error();
    if (!manifest[section]) continue;
    project[section] = manifest[section];
    for (const [name, version] of Object.entries(manifest[section])) {
      const entry = lock.packages['node_modules/' + name];
      if (entry?.version !== version || (section === 'dependencies' && entry.dev)) throw new Error();
    }
  }
  // Validate development entries too, even though npm omits them from the audit.
  let production = 0;
  for (const [path, pkg] of Object.entries(lock.packages)) {
    if (!path) continue;
    const name = path.split('node_modules/').at(-1);
    if (!path.startsWith('node_modules/') || !/^(@[a-z0-9._-]+\/)?[a-z0-9._-]+$/.test(name) ||
        pkg.link || !/^\d+\.\d+\.\d+(-[\w.-]+)?$/.test(pkg.version) ||
        pkg.resolved !== 'https://registry.npmjs.org/' + name + '/-/' + name.split('/').at(-1) + '-' + pkg.version + '.tgz' ||
        !/^sha512-[A-Za-z0-9+/]{86}==$/.test(pkg.integrity)) throw new Error();
    if (!pkg.dev) production++;
  }
  if (!production) throw new Error();
  lock.name = project.name;
  lock.version = project.version;
  lock.packages[''] = project;
  return { project, lock, production };
}

function audit({ project, lock }) {
  const cwd = mkdtempSync(join(tmpdir(), 'denoti-npm-'));
  try {
    for (const [file, data] of [['package.json', project], ['package-lock.json', lock]]) {
      writeFileSync(join(cwd, file), JSON.stringify(data), { mode: 0o600 });
    }
    const result = spawnSync('npm', [
      'audit', '--omit=dev', '--package-lock-only', '--ignore-scripts', '--json',
      '--registry=https://registry.npmjs.org/', '--fetch-retries=1', '--fetch-timeout=15000',
    ], {
      cwd, encoding: 'utf8', timeout: 50000, maxBuffer: 8 * 1024 * 1024,
      env: { PATH: process.env.PATH, HOME: cwd, TMPDIR: cwd, LC_ALL: 'C',
        NPM_CONFIG_USERCONFIG: join(cwd, 'user.npmrc'), NPM_CONFIG_GLOBALCONFIG: join(cwd, 'global.npmrc'),
        NPM_CONFIG_CACHE: join(cwd, 'cache'), NPM_CONFIG_UPDATE_NOTIFIER: 'false' },
    });
    if (result.error || ![0, 1].includes(result.status)) return;
    const report = JSON.parse(result.stdout);
    const counts = report.metadata?.vulnerabilities;
    if (report.error || !counts || ![...severities, 'total'].every(key =>
      Number.isSafeInteger(counts[key]) && counts[key] >= 0)) return;
    const sum = severities.reduce((n, key) => n + counts[key], 0);
    if (sum + (counts.info ?? 0) !== counts.total || (result.status === 1 && !counts.total)) return;
    return counts;
  } finally {
    rmSync(cwd, { recursive: true, force: true });
  }
}

let input;
try {
  input = verify();
} catch {
  console.log('LOCKFILE=failed');
  process.exitCode = 1;
}
if (input) {
  console.log('LOCKFILE=verified');
  console.log('PROD_PACKAGES=' + input.production);
  let counts;
  try {
    counts = audit(input);
  } catch {
    // Never forward raw npm output or misreport a network error as a clean audit.
  }
  console.log('NPM_AUDIT=' + (counts ? counts.total ? 'findings' : 'ok' : 'unavailable'));
  if (counts) {
    for (const severity of severities) console.log('NPM_' + severity.toUpperCase() + '=' + counts[severity]);
  }
}
