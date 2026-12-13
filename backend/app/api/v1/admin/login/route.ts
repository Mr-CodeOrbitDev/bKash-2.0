import bcrypt from 'bcryptjs';
import { timingSafeEqual } from 'node:crypto';
import { issueToken, json, options as corsOptions } from '@/lib/security';

export const runtime = 'nodejs';

export async function OPTIONS() {
  return corsOptions();
}

export async function POST(request: Request) {
  try {
    const { email, password } = await request.json();
    const adminEmail = process.env.ADMIN_EMAIL || '';
    const passwordHash = process.env.ADMIN_PASSWORD_HASH || '';
    const configuredPassword = process.env.ADMIN_PASSWORD || '';
    const suppliedPassword = String(password ?? '');

    let passwordValid = false;
    if (passwordHash) {
      passwordValid = await bcrypt.compare(suppliedPassword, passwordHash);
    } else if (configuredPassword) {
      const expected = Buffer.from(configuredPassword, 'utf8');
      const supplied = Buffer.from(suppliedPassword, 'utf8');
      passwordValid = expected.length === supplied.length && timingSafeEqual(expected, supplied);
    }

    if (!adminEmail || (!passwordHash && !configuredPassword) ||
        String(email).toLowerCase() !== adminEmail.toLowerCase() || !passwordValid) {
      return json({ message: 'Invalid admin credentials.' }, 401);
    }

    const token = await issueToken({ sub: adminEmail, role: 'admin' });
    return json({ token, email: adminEmail });
  } catch (error) {
    console.error('admin login failed', error);
    return json({ message: 'Unable to sign in.' }, 500);
  }
}
