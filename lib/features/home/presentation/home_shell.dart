import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/auth_controller.dart';

class _NavItem {
  const _NavItem(this.path, this.label, this.icon);
  final String path;
  final String label;
  final IconData icon;
}

/// Bottom navigation yang menyesuaikan role (owner/staff vs tenant).
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  static const _manager = [
    _NavItem(AppRoutes.home, 'Beranda', Icons.dashboard_outlined),
    _NavItem(AppRoutes.properties, 'Properti', Icons.apartment_outlined),
    _NavItem(AppRoutes.invoices, 'Tagihan', Icons.receipt_long_outlined),
    _NavItem(AppRoutes.complaints, 'Keluhan', Icons.build_outlined),
    _NavItem(AppRoutes.profile, 'Profil', Icons.person_outline),
  ];

  static const _tenant = [
    _NavItem(AppRoutes.home, 'Beranda', Icons.home_outlined),
    _NavItem(AppRoutes.invoices, 'Tagihan', Icons.receipt_long_outlined),
    _NavItem(AppRoutes.complaints, 'Keluhan', Icons.build_outlined),
    _NavItem(AppRoutes.profile, 'Profil', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authControllerProvider).user?.role ?? UserRole.tenant;
    final items = role.isManager ? _manager : _tenant;

    var index = items.indexWhere((e) => location.startsWith(e.path));
    if (index < 0) index = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(items[i].path),
        destinations: [
          for (final it in items)
            NavigationDestination(icon: Icon(it.icon), label: it.label),
        ],
      ),
    );
  }
}
