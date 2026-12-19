const { createClient } = require('@supabase/supabase-js');

// Service-role key = full access, bypasses Row Level Security.
// This file only ever runs on the server (Vercel function), never in a browser.
const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY,
  { auth: { persistSession: false } }
);

module.exports = { supabase };
