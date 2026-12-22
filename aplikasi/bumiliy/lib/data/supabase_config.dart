/// Alamat database online (Supabase, proyek "BABY").
///
/// Kunci "publishable" memang boleh ada di aplikasi dan di GitHub. Data tetap
/// aman karena aturan RLS di database. JANGAN pernah menaruh kunci "secret"
/// atau "service_role" di sini.
library;

const supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://gjnbbofvzvehfmwwzyrf.supabase.co',
);
const supabaseKey = String.fromEnvironment(
  'SUPABASE_KEY',
  defaultValue: 'sb_publishable_NicTHyioYwITyl78NWxnOw_ZSgB99I4',
);
