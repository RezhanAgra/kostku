import 'package:supabase_flutter/supabase_flutter.dart';

/// Error yang sudah ramah pengguna; dipakai di seluruh lapisan UI.
class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is PostgrestException) {
      return ApiException(switch (error.code) {
        // Pesan dari "raise exception" di database sudah berbahasa Indonesia.
        'P0001' => error.message,
        '23505' => 'Data yang sama sudah ada.',
        '23503' => 'Data masih dipakai oleh data lain, jadi tidak bisa dihapus.',
        '23514' => 'Ada isian yang tidak valid.',
        _ => 'Terjadi kesalahan di server. Coba lagi.',
      });
    }
    if (error is AuthException && error is! AuthRetryableFetchException) {
      return ApiException(switch (error.code) {
        'invalid_credentials' => 'Email atau password salah.',
        'email_not_confirmed' =>
          'Email belum dikonfirmasi. Cek kotak masuk email Anda.',
        'user_already_exists' => 'Email sudah terdaftar.',
        'weak_password' => 'Password terlalu lemah.',
        'otp_expired' => 'Kode salah atau sudah kedaluwarsa.',
        'over_email_send_rate_limit' =>
          'Terlalu sering meminta email. Coba beberapa menit lagi.',
        _ => error.message,
      });
    }
    return ApiException('Tidak bisa terhubung ke server. Cek internet Anda.');
  }

  @override
  String toString() => message;
}

/// Menjalankan panggilan Supabase dan menerjemahkan error-nya.
Future<T> guard<T>(Future<T> Function() run) async {
  try {
    return await run();
  } catch (e) {
    throw ApiException.from(e);
  }
}
