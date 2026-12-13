import { neon } from '@neondatabase/serverless';

// Do not require production secrets while Next.js is collecting route metadata
// during a CI build. The placeholder is never used for a query: ensureSchema()
// checks DATABASE_URL before any database operation.
const databaseUrl = process.env.DATABASE_URL;
const sql = neon(databaseUrl || 'postgresql://build:build@127.0.0.1:5432/build');

export { sql };

let schemaReady: Promise<void> | undefined;

export function ensureSchema(): Promise<void> {
  if (!databaseUrl) {
    return Promise.reject(new Error('DATABASE_URL is not configured'));
  }

  if (!schemaReady) {
    schemaReady = (async () => {
      await sql`CREATE TABLE IF NOT EXISTS app_users (
        id BIGSERIAL PRIMARY KEY,
        phone_number VARCHAR(32) UNIQUE NOT NULL,
        pin_hash TEXT NOT NULL,
        display_name VARCHAR(120) NOT NULL DEFAULT '',
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      )`;
    })().catch((error) => {
      // Permit a later request to retry if the first schema initialization fails.
      schemaReady = undefined;
      throw error;
    });
  }

  return schemaReady;
}
