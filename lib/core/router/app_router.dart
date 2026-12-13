import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/billing/presentation/invoice_detail_screen.dart';
import '../../features/billing/presentation/invoice_list_screen.dart';
import '../../features/contracts/presentation/contract_form_screen.dart';
import '../../features/contracts/presentation/contract_list_screen.dart';
import '../../features/home/presentation/dashboard_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/properties/domain/property.dart';
import '../../features/properties/presentation/property_form_screen.dart';
import '../../features/properties/presentation/property_list_screen.dart';
import '../../features/rooms/domain/room.dart';
import '../../features/rooms/presentation/room_form_screen.dart';
import '../../features/rooms/presentation/room_list_screen.dart';
import '../../features/tenants/domain/tenant.dart';
import '../../features/tenants/presentation/tenant_form_screen.dart';
import '../../features/tenants/presentation/tenant_list_screen.dart';

/// Daftar path supaya tidak ada string literal tersebar.
class AppRoutes {
  AppRoutes._();
  static const login = '/login';
  static const home = '/home';
  static const properties = '/properties';
  static const tenants = '/tenants';
  static const invoices = '/invoices';
  static const profile = '/profile';
  static const contracts = '/contracts';
  static const propertyForm = '/property-form';
  static const tenantForm = '/tenant-form';
  static const contractForm = '/contract-form';
  static String rooms(String propertyId) => '/properties/$propertyId/rooms';
  static String roomForm(String propertyId) =>
      '/properties/$propertyId/room-form';
  static String invoice(String id) => '/invoices/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Beritahu GoRouter untuk menjalankan ulang redirect saat status auth berubah.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (previous, next) {
    if (previous?.id != next?.id) refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  GoRoute page(String path, Widget Function(GoRouterState) build) =>
      GoRoute(path: path, builder: (_, state) => build(state));

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = ref.read(authControllerProvider) != null;
      final atLogin = state.matchedLocation == AppRoutes.login;
      if (!loggedIn) return atLogin ? null : AppRoutes.login;
      return atLogin ? AppRoutes.home : null;
    },
    routes: [
      page(AppRoutes.login, (_) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            HomeShell(location: state.matchedLocation, child: child),
        routes: [
          page(AppRoutes.home, (_) => const DashboardScreen()),
          page(AppRoutes.properties, (_) => const PropertyListScreen()),
          page(AppRoutes.tenants, (_) => const TenantListScreen()),
          page(AppRoutes.invoices, (_) => const InvoiceListScreen()),
          page(AppRoutes.profile, (_) => const ProfileScreen()),
        ],
      ),
      // Layar di luar bottom nav (push di atas shell).
      page('/properties/:propertyId/rooms',
          (s) => RoomListScreen(propertyId: s.pathParameters['propertyId']!)),
      page(
          '/properties/:propertyId/room-form',
          (s) => RoomFormScreen(
              propertyId: s.pathParameters['propertyId']!,
              room: s.extra as Room?)),
      page(AppRoutes.propertyForm,
          (s) => PropertyFormScreen(property: s.extra as Property?)),
      page(AppRoutes.tenantForm,
          (s) => TenantFormScreen(tenant: s.extra as Tenant?)),
      page(AppRoutes.contracts, (_) => const ContractListScreen()),
      page(AppRoutes.contractForm,
          (s) => ContractFormScreen(roomId: s.extra as String?)),
      page('/invoices/:id',
          (s) => InvoiceDetailScreen(invoiceId: s.pathParameters['id']!)),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
