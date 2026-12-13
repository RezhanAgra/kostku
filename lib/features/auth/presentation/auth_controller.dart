import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../domain/app_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState(this.status, [this.user]);
  const AuthState.unknown() : this(AuthStatus.unknown);

  final AuthStatus status;
  final AppUser? user;
}

class AuthController extends Notifier<AuthState> {
  late final AuthRepository _repo = ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthState.unknown();
  }

  Future<void> _restore() async {
    final user = await _repo.restoreSession();
    state = user == null
        ? const AuthState(AuthStatus.unauthenticated)
        : AuthState(AuthStatus.authenticated, user);
  }

  /// Melempar ApiException bila gagal; UI menangkapnya untuk menampilkan pesan.
  Future<void> login(String email, String password) async {
    final user = await _repo.login(email, password);
    state = AuthState(AuthStatus.authenticated, user);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(AuthStatus.unauthenticated);
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
