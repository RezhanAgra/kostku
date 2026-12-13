import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../domain/app_user.dart';

class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  AppUser? _map(User? user) => user == null
      ? null
      : AppUser(
          id: user.id,
          name: user.userMetadata?['name'] as String? ?? '',
          email: user.email ?? '',
        );

  AppUser? get currentUser => _map(_client.auth.currentUser);

  Stream<AppUser?> get changes =>
      _client.auth.onAuthStateChange.map((s) => _map(s.session?.user));

  Future<void> signIn(String email, String password) => guard(() =>
      _client.auth.signInWithPassword(email: email, password: password));

  /// true = akun perlu dikonfirmasi lewat email sebelum bisa masuk.
  Future<bool> signUp(String name, String email, String password) =>
      guard(() async {
        final res = await _client.auth
            .signUp(email: email, password: password, data: {'name': name});
        return res.session == null;
      });

  Future<void> sendResetCode(String email) =>
      guard(() => _client.auth.resetPasswordForEmail(email));

  Future<void> resetPassword(String email, String code, String password) =>
      guard(() async {
        await _client.auth
            .verifyOTP(email: email, token: code, type: OtpType.recovery);
        await _client.auth.updateUser(UserAttributes(password: password));
      });

  Future<void> updateName(String name) => guard(() async {
        await _client.auth.updateUser(UserAttributes(data: {'name': name}));
        await _client
            .from('profiles')
            .update({'name': name}).eq('id', _client.auth.currentUser!.id);
      });

  Future<void> signOut() => guard(() => _client.auth.signOut());

  Future<void> deleteAccount() => guard(() async {
        await _client.rpc('delete_my_account');
        await _client.auth.signOut(scope: SignOutScope.local);
      });
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseProvider)),
);
