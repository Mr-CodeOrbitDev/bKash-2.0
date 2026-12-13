import bcrypt from 'bcryptjs';
import { ensureSchema, sql } from '@/lib/db';
import { json, requireAdmin } from '@/lib/security';

export const runtime = 'nodejs';
import { options as corsOptions } from '@/lib/security';
export async function OPTIONS() { return corsOptions(); }
export async function GET(request: Request) {
  if (!(await requireAdmin(request))) return json({ message: 'Unauthorized' }, 401);
  try {
    await ensureSchema();
    const users = await sql`SELECT id, phone_number, display_name, is_active, created_at FROM app_users ORDER BY created_at DESC`;
    return json({ users });
  } catch (error) {
    console.error('admin list users failed', error);
    return json({ message: 'Unable to load accounts.' }, 500);
  }
}

export async function POST(request: Request) {
  if (!(await requireAdmin(request))) return json({ message: 'Unauthorized' }, 401);
  try {
    const body = await request.json();
    const phone = String(body.phoneNumber ?? '').trim();
    const pin = String(body.pin ?? '');
    const displayName = String(body.displayName ?? '').trim().slice(0, 120);
    if (!/^\+?[0-9]{10,15}$/.test(phone) || !/^\d{6}$/.test(pin)) return json({ message: 'Use a valid account number and exactly 6 digits for the app PIN.' }, 400);
    await ensureSchema();
    const pinHash = await bcrypt.hash(pin, 12);
    const rows = await sql`INSERT INTO app_users (phone_number, pin_hash, display_name) VALUES (${phone}, ${pinHash}, ${displayName}) RETURNING id, phone_number, display_name, is_active, created_at`;
    return json({ user: rows[0] }, 201);
  } catch (error: any) {
    if (error?.code === '23505') return json({ message: 'That account number already exists.' }, 409);
    console.error('admin create user failed', error);
    return json({ message: 'Unable to create account.' }, 500);
  }
}
