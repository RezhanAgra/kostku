import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../domain/dashboard_summary.dart';

class DashboardRepository {
  DashboardRepository(this._client);
  final SupabaseClient _client;

  Future<DashboardSummary> fetch(DateTime today) => guard(() async {
        final json = await _client.rpc('dashboard_summary',
            params: {'p_today': Fmt.sqlDate(today)});
        return DashboardSummary.fromJson(json as Map<String, dynamic>);
      });
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(supabaseProvider)),
);

final dashboardProvider = FutureProvider.autoDispose<DashboardSummary>((ref) {
  ref.watch(dataVersionProvider);
  return ref.watch(dashboardRepositoryProvider).fetch(DateTime.now());
});
