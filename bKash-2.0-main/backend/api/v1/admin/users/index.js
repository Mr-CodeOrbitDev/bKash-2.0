const bcrypt = require('bcryptjs');
const { applyCors } = require('../../../../lib/cors');
const { requireAdmin } = require('../../../../lib/auth');
const { supabase } = require('../../../../lib/supabase');

// GET  /api/v1/admin/users         -> list accounts
// POST /api/v1/admin/users         -> create account { phoneNumber, pin, displayName }
module.exports = async (req, res) => {
  if (applyCors(req, res)) return;
  if (!requireAdmin(req, res)) return;

  if (req.method === 'GET') {
    const { data, error } = await supabase
      .from('app_users')
      .select('id, phone_number, display_name, is_active, created_at')
      .order('created_at', { ascending: false });

    if (error) return res.status(500).json({ message: error.message });
    return res.status(200).json({ users: data });
  }

  if (req.method === 'POST') {
    const { phoneNumber, pin, displayName } = req.body || {};

    if (!phoneNumber || !/^\d{6}$/.test(pin || '')) {
      return res
        .status(400)
        .json({ message: 'A phone number and a 6-digit PIN are required' });
    }

    const pinHash = await bcrypt.hash(pin, 10);

    const { error } = await supabase.from('app_users').insert({
      phone_number: phoneNumber,
      pin_hash: pinHash,
      display_name: displayName || null,
    });

    if (error) {
      if (error.code === '23505') {
        return res.status(409).json({ message: 'This phone number already exists' });
      }
      return res.status(500).json({ message: error.message });
    }

    return res.status(201).json({ ok: true });
  }

  return res.status(405).json({ message: 'Method not allowed' });
};
