/// Credenciales de Supabase.
///
/// La `publishableKey` es segura de incluir en el cliente: está protegida por RLS
/// (el rol `anon` solo puede SELECT/UPDATE según las políticas). NUNCA incluir aquí
/// la `service_role` key.
abstract final class SupabaseConfig {
  static const String url = 'https://nabmpdxjcivsqiygezxs.supabase.co';
  static const String publishableKey =
      'sb_publishable_gCeg5jQjpIePWcngBnE__Q_MWiV_9BX';
}
