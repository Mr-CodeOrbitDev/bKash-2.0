const bcrypt = require('bcryptjs');
const { applyCors } = require('../../../../lib/cors');
const { requireAdmin } = require('../../../../lib/auth');
const { supabase } = require('../../../../lib/supabase');

// PATCH /api/v1/admin/users/:id   { pin? , isActive? }
module.exports = async (req, res) => {
  if (applyCors(req, res)) return;
  if (!requireAdmin(req, res)) return;
  if (req.method !== 'PATCH') {
    return res.status(405).json({ message: 'Method not allowed' });
  }

  const { id } = req.query;
  const { pin, isActive } = req.body || {};
  const updates = {};

  if (typeof pin !== 'undefined') {
    if (!/^\d{6}$/.test(pin)) {
      return res.status(400).json({ message: 'PIN must be exactly 6 digits' });
    }
    updates.pin_hash = await bcrypt.hash(pin, 10);
  }

  if (typeof isActive !== 'undefined') {
    updates.is_active = !!isActive;
  }

  if (Object.keys(updates).length === 0) {
    return res.status(400).json({ message: 'Nothing to update' });
  }

  const { error } = await supabase.from('app_users').update(updates).eq('id', id);
  if (error) return res.status(500).json({ message: error.message });

  return res.status(200).json({ ok: true });
};
