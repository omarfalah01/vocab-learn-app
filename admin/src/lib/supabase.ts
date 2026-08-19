import { createClient } from '@supabase/supabase-js';

// Same Supabase project the Flutter app talks to (see
// flutter_app/lib/services/supabase_config.dart). The publishable key is a
// public client credential — it carries no privileges of its own, since every
// table is guarded by row-level security. Admin access comes entirely from the
// signed-in user's row in `profiles`, checked server-side by RLS policies, not
// from anything this key grants.
const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL ?? 'https://magfkpwnkacdqfbkwdli.supabase.co';
const SUPABASE_PUBLISHABLE_KEY =
  import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY ?? 'sb_publishable_iWU9AEwoYARKi6GXjnLe7Q_JOsOBeX_';

export const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY);
