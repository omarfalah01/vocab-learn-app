/// Supabase project connection details.
///
/// The publishable key is a public client credential — it carries no privileges
/// of its own, since every table is guarded by row-level security. Override
/// either value at build time with `--dart-define` to point at another project.
class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://magfkpwnkacdqfbkwdli.supabase.co',
  );

  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_iWU9AEwoYARKi6GXjnLe7Q_JOsOBeX_',
  );
}
