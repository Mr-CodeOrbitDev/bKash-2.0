import { ensureSchema, sql } from '@/lib/db';
import { json, readToken } from '@/lib/security';

export const runtime = 'nodejs';
import { options as corsOptions } from '@/lib/security';
export async function OPTIONS() { return corsOptions(); }
export async function GET(request: Request) {
  const token = await readToken(request);
  if (!token || token.role !== 'user' || !token.sub) return json({ message: 'Unauthorized' }, 401);
  try {
    await ensureSchema();
    const rows = await sql`SELECT id, phone_number, display_name FROM app_users WHERE id = ${Number(token.sub)} AND is_active = TRUE LIMIT 1`;
    const user = rows[0] as any;
    if (!user) return json({ message: 'Account is unavailable.' }, 404);
    return json({ id: user.id, phone_number: user.phone_number, first_name: user.display_name, last_name: '', profile_picture: '', balance: '0.00', pin: null });
  } catch (error) {
    console.error('user profile failed', error);
    return json({ message: 'Unable to load account.' }, 500);
  }
}
