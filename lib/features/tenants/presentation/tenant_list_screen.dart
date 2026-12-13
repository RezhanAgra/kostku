import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/list_page.dart';
import '../data/tenant_repository.dart';
import '../domain/tenant.dart';

class TenantListScreen extends ConsumerWidget {
  const TenantListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListPage<Tenant>(
      title: 'Penyewa',
      value: ref.watch(tenantsProvider),
      emptyMessage: 'Belum ada penyewa.',
      emptyIcon: Icons.people_outline,
      actionLabel: 'Penyewa',
      onAction: () => context.push(AppRoutes.tenantForm),
      itemBuilder: (context, t) => Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(t.fullName),
          subtitle: Text(t.phone),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.tenantForm, extra: t),
        ),
      ),
    );
  }
}
