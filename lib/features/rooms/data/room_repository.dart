import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/room.dart';

class RoomRepository {
  RoomRepository(this._dio);
  final Dio _dio;

  Future<List<Room>> fetchRooms(String propertyId) async {
    if (AppConfig.useMock) return _mockRooms(propertyId);
    try {
      final res = await _dio.get('/properties/$propertyId/rooms');
      final list = (res.data['data'] ?? res.data) as List;
      return list
          .map((e) => Room.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Room>> _mockRooms(String propertyId) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    const statuses = ['occupied', 'available', 'occupied', 'maintenance'];
    return List.generate(
      8,
      (i) => Room(
        id: 'r${i + 1}',
        propertyId: propertyId,
        name: 'A-${(i + 1).toString().padLeft(2, '0')}',
        floor: i < 4 ? 1 : 2,
        priceMonthly: 900000 + (i % 3) * 150000,
        depositAmount: 500000,
        status: statuses[i % statuses.length],
        tenantName: statuses[i % statuses.length] == 'occupied'
            ? 'Penyewa ${i + 1}'
            : null,
      ),
    );
  }
}

final roomRepositoryProvider =
    Provider<RoomRepository>((ref) => RoomRepository(ref.watch(dioProvider)));

/// family: satu provider per properti. Invalidate untuk refresh.
final roomsProvider = FutureProvider.autoDispose.family<List<Room>, String>(
  (ref, propertyId) =>
      ref.watch(roomRepositoryProvider).fetchRooms(propertyId),
);
