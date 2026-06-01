import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const templatePath = join(root, 'src', 'index.template.html');
const outDir = join(root, 'dist');
const outPath = join(outDir, 'index.html');

const replacements = {
  __SUPABASE_URL__: process.env.SUPABASE_URL || '',
  __SUPABASE_ANON_KEY__: process.env.SUPABASE_ANON_KEY || '',
  __ADMIN_EMAIL__: process.env.ADMIN_EMAIL || '',
};

const missing = Object.entries(replacements)
  .filter(([, value]) => !value)
  .map(([key]) => key.replace(/^__|__$/g, ''));

if (missing.length && process.env.VERCEL) {
  throw new Error(`Missing Vercel environment variables: ${missing.join(', ')}`);
}

function escapeForSingleQuotedJs(value) {
  return String(value)
    .replace(/\\/g, '\\\\')
    .replace(/'/g, "\\'")
    .replace(/\r?\n/g, '');
}

let html = readFileSync(templatePath, 'utf8');
for (const [token, value] of Object.entries(replacements)) {
  html = html.replaceAll(token, escapeForSingleQuotedJs(value));
}

mkdirSync(outDir, { recursive: true });
writeFileSync(outPath, html);

if (missing.length) {
  console.warn(`Built without these variables: ${missing.join(', ')}. The public page will load, but bookings need Supabase configured.`);
}
