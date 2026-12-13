import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../domain/contract.dart';

class ContractRepository {
  ContractRepository(this._client);
  final SupabaseClient _client;

  Future<List<Contract>> fetchAll() => guard(() async {
        final rows = await _client
            .from('contracts')
            .select('*, tenants(full_name), rooms(name, properties(name))')
            .order('status', ascending: true)
            .order('end_date', ascending: true);
        return rows.map(Contract.fromJson).toList();
      });

  Future<void> create(Map<String, dynamic> values) =>
      guard(() => _client.from('contracts').insert(values));

  Future<void> end(String id) => guard(() =>
      _client.from('contracts').update({'status': 'ended'}).eq('id', id));
}

final contractRepositoryProvider = Provider<ContractRepository>(
  (ref) => ContractRepository(ref.watch(supabaseProvider)),
);

final contractsProvider = FutureProvider.autoDispose<List<Contract>>((ref) {
  ref.watch(dataVersionProvider);
  return ref.watch(contractRepositoryProvider).fetchAll();
});
