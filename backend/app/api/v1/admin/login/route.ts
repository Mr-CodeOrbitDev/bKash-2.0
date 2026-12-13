import bcrypt from 'bcryptjs';
import { issueToken, json } from '@/lib/security';

export const runtime = 'nodejs';
import { options as corsOptions } from '@/lib/security';
export async function OPTIONS() { return corsOptions(); }
export async function POST(request: Request) {
  try {
    const { email, password } = await request.json();
    const adminEmail = process.env.ADMIN_EMAIL || '';
    const passwordHash = process.env.ADMIN_PASSWORD_HASH || '';
    if (!adminEmail || !passwordHash || String(email).toLowerCase() !== adminEmail.toLowerCase() || !(await bcrypt.compare(String(password ?? ''), passwordHash))) {
      return json({ message: 'Invalid admin credentials.' }, 401);
    }
    const token = await issueToken({ sub: adminEmail, role: 'admin' });
    return json({ token, email: adminEmail });
  } catch (error) {
    console.error('admin login failed', error);
    return json({ message: 'Unable to sign in.' }, 500);
  }
}
