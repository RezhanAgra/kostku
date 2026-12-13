/// Konfigurasi aplikasi, diisi saat run/build:
///   flutter run --dart-define-from-file=env.json
class AppConfig {
  AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Kunci publik (anon/publishable). Jangan pernah memakai service_role di app.
  static const String supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
