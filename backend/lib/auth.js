const jwt = require('jsonwebtoken');

// Admin panel session token (short-lived)
function signAdminToken() {
  return jwt.sign({ role: 'admin' }, process.env.JWT_SECRET, { expiresIn: '12h' });
}

// Flutter app session token (long-lived, stays logged in)
function signUserToken(userId) {
  return jwt.sign({ role: 'user', sub: userId }, process.env.JWT_SECRET, {
    expiresIn: '30d',
  });
}

// Use at the top of any admin-only endpoint.
// Returns the decoded token payload, or null after already sending a 401.
function requireAdmin(req, res) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    if (payload.role !== 'admin') throw new Error('not an admin token');
    return payload;
  } catch (err) {
    res.status(401).json({ message: 'Admin session expired. Please sign in again.' });
    return null;
  }
}

module.exports = { signAdminToken, signUserToken, requireAdmin };
