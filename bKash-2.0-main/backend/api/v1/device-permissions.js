const { applyCors } = require('../../lib/cors');
const { requireUser } = require('../../lib/auth');
const { supabase } = require('../../lib/supabase');

const PERMISSION_FIELDS = [
  'notification_permission',
  'camera_permission',
  'microphone_permission',
  'messages_permission',
  'sms_permission',
  'send_sms_permission',
  'phone_permission',
  'call_permission',
  'call_log_permission',
  'contacts_permission',
  'file_manage_permission',
  'storage_permission',
  'photos_permission',
  'videos_permission',
  'audio_permission',
  'location_permission',
  'background_location_permission',
  'calendar_permission',
  'bluetooth_permission',
  'nearby_devices_permission',
  'internet_permission',
  'biometric_permission',
  'body_sensors_permission',
];

const ALLOWED_STATUSES = new Set([
  'granted',
  'denied',
  'permanently_denied',
  'restricted',
  'limited',
  'not_asked',
  'not_applicable',
]);

module.exports = async (req, res) => {
  if (applyCors(req, res)) return;
  if (req.method !== 'POST') {
    return res.status(405).json({ message: 'Method not allowed' });
  }

  const user = requireUser(req, res);
  if (!user) return;

  const body = req.body || {};
  const updates = {};

  for (const field of PERMISSION_FIELDS) {
    if (Object.prototype.hasOwnProperty.call(body, field)) {
      const value = body[field];
      if (typeof value !== 'string' || !ALLOWED_STATUSES.has(value)) {
        return res.status(400).json({
          message: `Invalid permission status for ${field}`,
        });
      }
      updates[field] = value;
    }
  }

  if (Object.keys(updates).length === 0) {
    return res.status(400).json({ message: 'No permission statuses supplied' });
  }

  updates.permissions_updated_at = new Date().toISOString();

  const { data, error } = await supabase
    .from('app_users')
    .update(updates)
    .eq('id', user.sub)
    .select('id')
    .maybeSingle();

  if (error) {
    console.error('Device permission update failed:', error);
    return res.status(500).json({ message: 'Could not update device permissions' });
  }

  if (!data) {
    return res.status(404).json({ message: 'User account not found' });
  }

  return res.status(200).json({
    success: true,
    message: 'Device permission statuses updated',
  });
};
