const bcrypt = require('bcryptjs');
const { applyCors } = require('../../../lib/cors');
const { signAdminToken } = require('../../../lib/auth');

// POST /api/v1/admin/login  { email, password }
module.exports = async (req, res) => {
  if (applyCors(req, res)) return;
  if (req.method !== 'POST') {
    return res.status(405).json({ message: 'Method not allowed' });
  }

  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  const adminEmail = process.env.ADMIN_EMAIL || '';
  const passwordHash = process.env.ADMIN_PASSWORD_HASH || '';

  const emailMatches = email === adminEmail;
  const passwordMatches = passwordHash
    ? await bcrypt.compare(password, passwordHash)
    : false;

  if (!emailMatches || !passwordMatches) {
    return res.status(401).json({ message: 'Invalid credentials' });
  }

  return res.status(200).json({ token: signAdminToken() });
};
