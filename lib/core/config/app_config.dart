/// Konfigurasi aplikasi. Override lewat --dart-define saat run/build:
///   flutter run --dart-define=API_BASE_URL=https://api.kostku.id --dart-define=USE_MOCK=false
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // 10.0.2.2 = localhost host machine dari emulator Android.
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  /// true = repository memakai data palsu sehingga app jalan tanpa backend.
  static const bool useMock = bool.fromEnvironment('USE_MOCK', defaultValue: true);

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
