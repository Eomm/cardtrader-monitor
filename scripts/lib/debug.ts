import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

// ---------------------------------------------------------------------------
// Lightweight debug / scope helper shared by the batch scripts.
// Configured entirely via environment variables:
//
//   DEBUG=1              enable JSON dumps of API responses + intermediate data
//   DRY_RUN=1            skip all DB writes and Telegram sends
//   WISHLIST_ID=<ct_id>  scope to a single CardTrader wishlist id
//   USER_ID=<user_id>    scope to a single Supabase user id
//   BLUEPRINT_ID=<id>    scope to a single blueprint id
//
// In debug mode, dumps are written to:
//   debug-dumps/<timestamp>/NNN-<name>.json
// ---------------------------------------------------------------------------

function isTruthy(value: string | undefined): boolean {
  return value === '1' || value === 'true';
}

export const DEBUG = isTruthy(process.env.DEBUG);

export const DRY_RUN = isTruthy(process.env.DRY_RUN);

/** Returns a scope env var value, or undefined if unset/empty. */
export function getScope(name: 'WISHLIST_ID' | 'USER_ID' | 'BLUEPRINT_ID'): string | undefined {
  const value = process.env[name];
  return value ? value : undefined;
}

let dumpDir: string | null = null;
let dumpCounter = 0;

function ensureDumpDir(): string {
  if (!dumpDir) {
    const stamp = new Date().toISOString().replace(/[:.]/g, '-');
    dumpDir = join(process.cwd(), 'debug-dumps', stamp);
    mkdirSync(dumpDir, { recursive: true });
    console.log(`[debug] dumping intermediate JSON to ${dumpDir}`);
  }
  return dumpDir;
}

/** In debug mode, stringify `data` to a numbered JSON file. No-op otherwise. */
export function dumpJson(name: string, data: unknown): void {
  if (!DEBUG) return;
  const dir = ensureDumpDir();
  dumpCounter += 1;
  const safe = name.replace(/[^a-z0-9_-]/gi, '_');
  const file = join(dir, `${String(dumpCounter).padStart(3, '0')}-${safe}.json`);
  writeFileSync(file, JSON.stringify(data, replacer, 2));
  console.log(`[debug] wrote ${file}`);
}

// Serialize Map/Set so intermediate structures dump cleanly.
function replacer(_key: string, value: unknown): unknown {
  if (value instanceof Map) return Object.fromEntries(value);
  if (value instanceof Set) return [...value];
  return value;
}

if (DEBUG || DRY_RUN) {
  console.log(
    `[debug] mode active — debug=${DEBUG} dry-run=${DRY_RUN}` +
      `${getScope('WISHLIST_ID') ? ` wishlist=${getScope('WISHLIST_ID')}` : ''}` +
      `${getScope('USER_ID') ? ` user=${getScope('USER_ID')}` : ''}` +
      `${getScope('BLUEPRINT_ID') ? ` blueprint=${getScope('BLUEPRINT_ID')}` : ''}`,
  );
}
