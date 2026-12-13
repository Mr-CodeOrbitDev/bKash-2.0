import bcrypt from 'bcryptjs';
import { ensureSchema, sql } from '@/lib/db';
import { issueToken, json } from '@/lib/security';

export const runtime = 'nodejs';
import { options as corsOptions } from '@/lib/security';
export async function OPTIONS() { return corsOptions(); }
export async function POST(request: Request) {
  try {
    const body = await request.json();
    const phoneNumber = String(body.phoneNumber ?? '').replace(/[\s-]/g, '');
    const pin = String(body.pin ?? '');
    if (!/^\+?[0-9]{10,15}$/.test(phoneNumber) || !/^\d{6}$/.test(pin)) {
      return json({ message: 'Enter a valid account number and 6-digit app PIN.' }, 400);
    }
    await ensureSchema();
    // Match international (+880), country-code (880), and local (01...) forms.
    const digits = phoneNumber.replace(/^\+/, '');
    const localNumber = digits.startsWith('880') ? `0${digits.slice(3)}` : digits;
    const nationalWithoutZero = localNumber.startsWith('0') ? localNumber.slice(1) : localNumber;
    const internationalNumber = localNumber.startsWith('0') ? `+88${localNumber}` : `+880${localNumber}`;
    const rows = await sql`SELECT id, phone_number, pin_hash, display_name, is_active FROM app_users WHERE phone_number = ${phoneNumber} OR phone_number = ${localNumber} OR phone_number = ${nationalWithoutZero} OR phone_number = ${internationalNumber} LIMIT 10`;
    let user: any = null;
    for (const candidate of rows as any[]) {
      if (candidate.is_active && await bcrypt.compare(pin, candidate.pin_hash)) { user = candidate; break; }
    }
    if (!user) {
      return json({ message: 'Invalid account number or PIN.' }, 401);
    }
    const token = await issueToken({ sub: String(user.id), role: 'user' });
    return json({ token, user: { id: user.id, phone_number: user.phone_number, first_name: user.display_name, last_name: '', profile_picture: '', balance: '0.00' } });
  } catch (error) {
    console.error('user login failed', error);
    return json({ message: 'Authentication service is temporarily unavailable.' }, 500);
  }
}
