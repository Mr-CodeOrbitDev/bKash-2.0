import bcrypt from 'bcryptjs';
import { ensureSchema, sql } from '@/lib/db';
import { issueToken, json } from '@/lib/security';

export const runtime = 'nodejs';
import { options as corsOptions } from '@/lib/security';
export async function OPTIONS() { return corsOptions(); }
export async function POST(request: Request) {
  try {
    const body = await request.json();
    const phoneNumber = String(body.phoneNumber ?? '').trim();
    const pin = String(body.pin ?? '');
    if (!/^\+?[0-9]{10,15}$/.test(phoneNumber) || !/^\d{6}$/.test(pin)) {
      return json({ message: 'Enter a valid account number and 6-digit app PIN.' }, 400);
    }
    await ensureSchema();
    const rows = await sql`SELECT id, phone_number, pin_hash, display_name, is_active FROM app_users WHERE phone_number = ${phoneNumber} LIMIT 1`;
    const user = rows[0] as any;
    if (!user || !user.is_active || !(await bcrypt.compare(pin, user.pin_hash))) {
      return json({ message: 'Invalid account number or PIN.' }, 401);
    }
    const token = await issueToken({ sub: String(user.id), role: 'user' });
    return json({ token, user: { id: user.id, phone_number: user.phone_number, first_name: user.display_name, last_name: '', profile_picture: '', balance: '0.00' } });
  } catch (error) {
    console.error('user login failed', error);
    return json({ message: 'Authentication service is temporarily unavailable.' }, 500);
  }
}
