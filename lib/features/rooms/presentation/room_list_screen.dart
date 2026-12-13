import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/room_repository.dart';
import '../domain/room.dart';

class RoomListScreen extends ConsumerWidget {
  const RoomListScreen({super.key, required this.propertyId});
  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(roomsProvider(propertyId));
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Kamar')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: navigasi ke form kamar (/rooms/form).
        },
        icon: const Icon(Icons.add),
        label: const Text('Kamar'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(roomsProvider(propertyId).future),
        child: AsyncValueView<List<Room>>(
          value: rooms,
          onRetry: () => ref.invalidate(roomsProvider(propertyId)),
          isEmpty: (d) => d.isEmpty,
          emptyMessage: 'Belum ada kamar. Tambahkan kamar pertama.',
          builder: (data) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _RoomCard(room: data[i]),
          ),
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});
  final Room room;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kamar ${room.name}',
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('${Fmt.rupiah(room.priceMonthly)} / bulan',
                      style: text.bodyMedium),
                  if (room.tenantName != null) ...[
                    const SizedBox(height: 2),
                    Text(room.tenantName!, style: text.bodySmall),
                  ],
                ],
              ),
            ),
            StatusBadge.room(room.status),
          ],
        ),
      ),
    );
  }
}
