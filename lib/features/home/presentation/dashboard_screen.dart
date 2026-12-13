import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../contracts/data/contract_repository.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_summary.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider);
    final summary = ref.watch(dashboardProvider);
    final contracts = ref.watch(contractsProvider).value ?? const [];
    final today = DateUtils.dateOnly(DateTime.now());
    final ending = contracts
        .where((c) =>
            c.isActive && c.endDate.difference(today).inDays <= 30)
        .toList();
    void reload() => ref.read(dataVersionProvider.notifier).bump();
    final title = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);

    return Scaffold(
      appBar: AppBar(title: Text('Halo, ${user?.name ?? ''}')),
      body: RefreshIndicator(
        onRefresh: () async => reload(),
        child: AsyncValueView<DashboardSummary>(
          value: summary,
          onRetry: reload,
          builder: (s) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (s.totalRooms == 0) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.rocket_launch_outlined),
                    title: const Text('Mulai dari sini'),
                    subtitle: const Text(
                        'Tambahkan properti, lalu kamar, penyewa, dan kontrak.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(AppRoutes.properties),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          title: 'Okupansi',
                          value: '${s.occupancyPercent}%',
                          icon: Icons.bed)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _StatCard(
                          title: 'Kamar kosong',
                          value: '${s.emptyRooms}',
                          icon: Icons.meeting_room_outlined)),
                ],
              ),
              const SizedBox(height: 12),
              _StatCard(
                title: 'Pendapatan bulan ini',
                value: Fmt.rupiah(s.incomeMonth),
                icon: Icons.payments_outlined,
              ),
              const SizedBox(height: 12),
              _StatCard(
                title: 'Tunggakan',
                value: Fmt.rupiah(s.overdueAmount),
                icon: Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Kontrak sewa'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.contracts),
                ),
              ),
              if (ending.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Kontrak segera berakhir', style: title),
                for (final c in ending) ...[
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      title: Text('Kamar ${c.roomName} - ${c.tenantName}'),
                      subtitle: Text('Berakhir ${Fmt.date(c.endDate)}'),
                      onTap: () => context.push(AppRoutes.contracts),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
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
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 28, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(value,
                      style: theme.textTheme.titleLarge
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
