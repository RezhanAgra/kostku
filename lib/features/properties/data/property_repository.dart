import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../domain/property.dart';

class PropertyRepository {
  PropertyRepository(this._client);
  final SupabaseClient _client;

  Future<List<Property>> fetchAll() => guard(() async {
        final rows = await _client
            .from('properties')
            .select('*, rooms(count)')
            .order('name', ascending: true);
        return rows.map(Property.fromJson).toList();
      });

  Future<void> save(Map<String, dynamic> values, {String? id}) => guard(() =>
      id == null
          ? _client.from('properties').insert(values)
          : _client.from('properties').update(values).eq('id', id));

  Future<void> delete(String id) =>
      guard(() => _client.from('properties').delete().eq('id', id));
}

final propertyRepositoryProvider = Provider<PropertyRepository>(
  (ref) => PropertyRepository(ref.watch(supabaseProvider)),
);

final propertiesProvider = FutureProvider.autoDispose<List<Property>>((ref) {
  ref.watch(dataVersionProvider);
  return ref.watch(propertyRepositoryProvider).fetchAll();
});
