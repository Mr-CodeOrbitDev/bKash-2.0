import bcrypt from 'bcryptjs';
import { ensureSchema, sql } from '@/lib/db';
import { json, requireAdmin } from '@/lib/security';

export const runtime = 'nodejs';
import { options as corsOptions } from '@/lib/security';
export async function OPTIONS() { return corsOptions(); }
type Context = { params: Promise<{ id: string }> };
export async function PATCH(request: Request, context: Context) {
  if (!(await requireAdmin(request))) return json({ message: 'Unauthorized' }, 401);
  try {
    const { id } = await context.params;
    const userId = Number(id);
    if (!Number.isSafeInteger(userId) || userId < 1) return json({ message: 'Invalid account id.' }, 400);
    const body = await request.json();
    const displayName = body.displayName === undefined ? null : String(body.displayName).trim().slice(0, 120);
    const isActive = typeof body.isActive === 'boolean' ? body.isActive : null;
    const pin = body.pin === undefined || body.pin === '' ? null : String(body.pin);
    if (pin !== null && !/^\d{6}$/.test(pin)) return json({ message: 'PIN must contain exactly 6 digits.' }, 400);
    const pinHash = pin ? await bcrypt.hash(pin, 12) : null;
    await ensureSchema();
    const rows = await sql`UPDATE app_users SET display_name = COALESCE(${displayName}, display_name), is_active = COALESCE(${isActive}, is_active), pin_hash = COALESCE(${pinHash}, pin_hash), updated_at = NOW() WHERE id = ${userId} RETURNING id, phone_number, display_name, is_active, created_at`;
    if (!rows.length) return json({ message: 'Account not found.' }, 404);
    return json({ user: rows[0] });
  } catch (error) {
    console.error('admin update user failed', error);
    return json({ message: 'Unable to update account.' }, 500);
  }
}

export async function DELETE(request: Request, context: Context) {
  if (!(await requireAdmin(request))) return json({ message: 'Unauthorized' }, 401);
  try {
    const { id } = await context.params;
    const userId = Number(id);
    if (!Number.isSafeInteger(userId) || userId < 1) return json({ message: 'Invalid account id.' }, 400);
    await ensureSchema();
    const rows = await sql`DELETE FROM app_users WHERE id = ${userId} RETURNING id`;
    if (!rows.length) return json({ message: 'Account not found.' }, 404);
    return json({ success: true });
  } catch (error) {
    console.error('admin delete user failed', error);
    return json({ message: 'Unable to delete account.' }, 500);
  }
}
