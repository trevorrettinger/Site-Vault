import { cp, mkdir } from 'node:fs/promises';
import { resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const webDir = resolve(root, 'www');

await mkdir(resolve(webDir, 'icons'), { recursive: true });

for (const file of ['index.html', 'supabase-config.js', 'manifest.webmanifest', 'sw.js']) {
  await cp(resolve(root, file), resolve(webDir, file));
}

for (const file of ['icon-192.png', 'icon-512.png']) {
  await cp(resolve(root, 'icons', file), resolve(webDir, 'icons', file));
}
