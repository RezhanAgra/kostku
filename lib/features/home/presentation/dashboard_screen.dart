import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../auth/presentation/auth_controller.dart';

/// Dashboard. Angka di bawah masih statis; sambungkan ke GET /dashboard/summary.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Halo, ${user?.name ?? ''}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                  child: _StatCard(
                      title: 'Okupansi', value: '75%', icon: Icons.bed)),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      title: 'Kamar kosong',
                      value: '4',
                      icon: Icons.meeting_room_outlined)),
            ],
          ),
          const SizedBox(height: 12),
          _StatCard(
            title: 'Pendapatan bulan ini',
            value: Fmt.rupiah(12500000),
            icon: Icons.payments_outlined,
          ),
          const SizedBox(height: 12),
          _StatCard(
            title: 'Tunggakan',
            value: Fmt.rupiah(2700000),
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 24),
          Text('Kontrak segera berakhir',
              style:
                  text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              title: Text('Kamar A-03 - Penyewa 3'),
              subtitle: Text('Berakhir dalam 12 hari'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.bodySmall),
                  const SizedBox(height: 2),
                  Text(value,
                      style: text.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
