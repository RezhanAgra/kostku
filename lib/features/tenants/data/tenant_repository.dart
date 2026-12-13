import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../domain/tenant.dart';

class TenantRepository {
  TenantRepository(this._client);
  final SupabaseClient _client;

  Future<List<Tenant>> fetchAll() => guard(() async {
        final rows = await _client
            .from('tenants')
            .select()
            .order('full_name', ascending: true);
        return rows.map(Tenant.fromJson).toList();
      });

  Future<void> save(Map<String, dynamic> values, {String? id}) => guard(() =>
      id == null
          ? _client.from('tenants').insert(values)
          : _client.from('tenants').update(values).eq('id', id));

  Future<void> delete(String id) =>
      guard(() => _client.from('tenants').delete().eq('id', id));
}

final tenantRepositoryProvider = Provider<TenantRepository>(
  (ref) => TenantRepository(ref.watch(supabaseProvider)),
);

final tenantsProvider = FutureProvider.autoDispose<List<Tenant>>((ref) {
  ref.watch(dataVersionProvider);
  return ref.watch(tenantRepositoryProvider).fetchAll();
});
