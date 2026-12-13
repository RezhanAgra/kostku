import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  static const _items = [
    (AppRoutes.home, 'Beranda', Icons.dashboard_outlined),
    (AppRoutes.properties, 'Properti', Icons.apartment_outlined),
    (AppRoutes.tenants, 'Penyewa', Icons.people_outline),
    (AppRoutes.invoices, 'Tagihan', Icons.receipt_long_outlined),
    (AppRoutes.profile, 'Profil', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    var index = _items.indexWhere((e) => location.startsWith(e.$1));
    if (index < 0) index = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_items[i].$1),
        destinations: [
          for (final (_, label, icon) in _items)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
