import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/billing/presentation/invoice_list_screen.dart';
import '../../features/complaints/presentation/complaint_list_screen.dart';
import '../../features/home/presentation/dashboard_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/properties/presentation/property_list_screen.dart';
import '../../features/rooms/presentation/room_list_screen.dart';

/// Daftar path supaya tidak ada string literal tersebar.
class AppRoutes {
  AppRoutes._();
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/home';
  static const properties = '/properties';
  static const invoices = '/invoices';
  static const complaints = '/complaints';
  static const profile = '/profile';
  static String rooms(String propertyId) => '/properties/$propertyId/rooms';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Beritahu GoRouter untuk menjalankan ulang redirect saat status auth berubah.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      if (auth.status == AuthStatus.unknown) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (auth.status == AuthStatus.unauthenticated) {
        return loc == AppRoutes.login ? null : AppRoutes.login;
      }
      // authenticated
      if (loc == AppRoutes.splash || loc == AppRoutes.login) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            HomeShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const DashboardScreen()),
          GoRoute(
            path: AppRoutes.properties,
            builder: (_, _) => const PropertyListScreen(),
          ),
          GoRoute(
              path: AppRoutes.invoices,
              builder: (_, _) => const InvoiceListScreen()),
          GoRoute(
              path: AppRoutes.complaints,
              builder: (_, _) => const ComplaintListScreen()),
          GoRoute(
              path: AppRoutes.profile,
              builder: (_, _) => const ProfileScreen()),
        ],
      ),
      // Screen di luar bottom nav (push di atas shell).
      GoRoute(
        path: '/properties/:propertyId/rooms',
        parentNavigatorKey: null,
        builder: (_, state) =>
            RoomListScreen(propertyId: state.pathParameters['propertyId']!),
      ),
    ],
  );
});
