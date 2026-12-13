import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../domain/app_user.dart';

/// User yang sedang login (null = belum login).
/// Sesi disimpan dan diperbarui otomatis oleh supabase_flutter.
class AuthController extends Notifier<AppUser?> {
  @override
  AppUser? build() {
    final repo = ref.watch(authRepositoryProvider);
    final sub = repo.changes.listen(
      (user) => state = user,
      onError: (_) {}, // gagal refresh token saat offline; sesi tetap dipakai
    );
    ref.onDispose(sub.cancel);
    return repo.currentUser;
  }

  @override
  bool updateShouldNotify(AppUser? previous, AppUser? next) =>
      previous?.id != next?.id || previous?.name != next?.name;
}

final authControllerProvider =
    NotifierProvider<AuthController, AppUser?>(AuthController.new);
