import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/app_user.dart';

class AuthRepository {
  AuthRepository(this._dio, this._tokens);

  final Dio _dio;
  final TokenStorage _tokens;

  Future<AppUser> login(String email, String password) async {
    if (AppConfig.useMock) return _mockLogin(email, password);
    try {
      final res = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = res.data as Map<String, dynamic>;
      await _tokens.save(
        access: data['access_token'] as String,
        refresh: data['refresh_token'] as String?,
      );
      return AppUser.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Dipanggil saat app dibuka: kembalikan user jika token masih valid.
  Future<AppUser?> restoreSession() async {
    final token = await _tokens.readAccess();
    if (token == null) return null;
    if (AppConfig.useMock) {
      return const AppUser(
          id: 'u1', name: 'Pemilik Demo', email: 'owner@kostku.id',
          role: UserRole.owner);
    }
    try {
      final res = await _dio.get('/auth/me');
      return AppUser.fromJson(res.data as Map<String, dynamic>);
    } on DioException {
      await _tokens.clear();
      return null;
    }
  }

  Future<void> logout() => _tokens.clear();

  // ---- Mock: gunakan email "owner@...", "staff@...", atau "tenant@..." ----
  Future<AppUser> _mockLogin(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (password.length < 6) {
      throw ApiException('Email atau password salah.', statusCode: 401);
    }
    final role = email.startsWith('staff')
        ? UserRole.staff
        : email.startsWith('tenant')
            ? UserRole.tenant
            : UserRole.owner;
    await _tokens.save(access: 'mock-token');
    return AppUser(id: 'u1', name: 'Pengguna Demo', email: email, role: role);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider), ref.watch(tokenStorageProvider)),
);
