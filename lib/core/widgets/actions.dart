import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';

/// Menandai apakah sebuah form/aksi sedang dikirim (mencegah kirim ganda).
class FormController extends Notifier<bool> {
  @override
  bool build() => false;

  /// true bila berhasil. Error diteruskan ke pemanggil.
  Future<bool> submit(Future<void> Function() action) async {
    if (state) return false;
    state = true;
    final version = ref.read(dataVersionProvider.notifier);
    try {
      await action();
      version.bump();
      return true;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final formControllerProvider =
    NotifierProvider.autoDispose<FormController, bool>(FormController.new);

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true), child: Text(yes)),
        ],
      ),
    ) ??
    false;

/// Menjalankan aksi satu tombol (hapus, akhiri, dll) dengan pesan error.
Future<bool> runAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final version = ref.read(dataVersionProvider.notifier);
  try {
    await action();
    version.bump();
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    return false;
  }
}
