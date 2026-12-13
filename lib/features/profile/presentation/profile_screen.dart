import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/actions.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _rename(
      BuildContext context, WidgetRef ref, String current) async {
    var name = current;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah nama'),
        content: TextFormField(
          initialValue: current,
          autofocus: true,
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, name.trim()),
              child: const Text('Simpan')),
        ],
      ),
    );
    if (result == null || result.isEmpty || !context.mounted) return;
    await runAction(context, ref,
        () => ref.read(authRepositoryProvider).updateName(result));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider);
    final repo = ref.read(authRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user?.name ?? '-'),
              subtitle: Text(user?.email ?? ''),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _rename(context, ref, user?.name ?? ''),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => runAction(context, ref, repo.signOut),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
          const SizedBox(height: 32),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () async {
              final yes = await confirm(context,
                  title: 'Hapus akun?',
                  message: 'Akun dan SEMUA data (properti, kamar, penyewa, '
                      'kontrak, tagihan) dihapus permanen.',
                  yes: 'Hapus permanen');
              if (yes && context.mounted) {
                await runAction(context, ref, repo.deleteAccount);
              }
            },
            child: const Text('Hapus akun'),
          ),
        ],
      ),
    );
  }
}
