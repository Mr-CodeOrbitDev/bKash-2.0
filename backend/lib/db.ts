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
    // The app_users table is provisioned in Neon by the database owner.
    // Runtime requests only verify access; they must not execute DDL.
    schemaReady = (async () => {
      await sql`SELECT 1 FROM app_users LIMIT 0`;
    })().catch((error) => {
      // Permit a later request to retry if the first schema check fails.
      schemaReady = undefined;
      throw error;
    });
  }

  return schemaReady;
}
