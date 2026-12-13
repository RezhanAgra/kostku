import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../domain/room.dart';

class RoomRepository {
  RoomRepository(this._client);
  final SupabaseClient _client;

  static const _columns =
      '*, properties(name), contracts(id, status, tenants(full_name))';

  Future<List<Room>> fetchAll({String? propertyId}) => guard(() async {
        var query = _client.from('rooms').select(_columns);
        if (propertyId != null) query = query.eq('property_id', propertyId);
        final rows = await query.order('name', ascending: true);
        return rows.map(Room.fromJson).toList();
      });

  Future<void> save(Map<String, dynamic> values, {String? id}) => guard(() =>
      id == null
          ? _client.from('rooms').insert(values)
          : _client.from('rooms').update(values).eq('id', id));

  Future<void> delete(String id) =>
      guard(() => _client.from('rooms').delete().eq('id', id));
}

final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => RoomRepository(ref.watch(supabaseProvider)),
);

final roomsProvider =
    FutureProvider.autoDispose.family<List<Room>, String>((ref, propertyId) {
  ref.watch(dataVersionProvider);
  return ref.watch(roomRepositoryProvider).fetchAll(propertyId: propertyId);
});

final allRoomsProvider = FutureProvider.autoDispose<List<Room>>((ref) {
  ref.watch(dataVersionProvider);
  return ref.watch(roomRepositoryProvider).fetchAll();
});
