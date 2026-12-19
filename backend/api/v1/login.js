const bcrypt = require('bcryptjs');
const { applyCors } = require('../../lib/cors');
const { signUserToken } = require('../../lib/auth');
const { supabase } = require('../../lib/supabase');

// POST /api/v1/login  { phone_number, pin }
// This is what the Flutter app's login screen calls directly —
// no OTP step, the account must already exist (created from the admin panel).
module.exports = async (req, res) => {
  if (applyCors(req, res)) return;
  if (req.method !== 'POST') {
    return res.status(405).json({ message: 'Method not allowed' });
  }

  const { phone_number, pin } = req.body || {};
  if (!phone_number || !pin) {
    return res.status(400).json({ message: 'Phone number and PIN are required' });
  }

  const { data: user, error } = await supabase
    .from('app_users')
    .select('id, phone_number, display_name, pin_hash, is_active')
    .eq('phone_number', phone_number)
    .maybeSingle();

  if (error) return res.status(500).json({ message: error.message });

  if (!user || !user.is_active) {
    return res.status(401).json({ message: 'Invalid phone number or PIN' });
  }

  const pinMatches = await bcrypt.compare(pin, user.pin_hash);
  if (!pinMatches) {
    return res.status(401).json({ message: 'Invalid phone number or PIN' });
  }

  return res.status(200).json({
    token: signUserToken(user.id),
    user: {
      id: user.id,
      phone_number: user.phone_number,
      display_name: user.display_name,
    },
  });
};
