import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/list_page.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/room_repository.dart';
import '../domain/room.dart';

class RoomListScreen extends ConsumerWidget {
  const RoomListScreen({super.key, required this.propertyId});
  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListPage<Room>(
      title: 'Daftar Kamar',
      value: ref.watch(roomsProvider(propertyId)),
      emptyMessage: 'Belum ada kamar. Tambahkan kamar pertama.',
      emptyIcon: Icons.bed_outlined,
      actionLabel: 'Kamar',
      onAction: () => context.push(AppRoutes.roomForm(propertyId)),
      itemBuilder: (context, room) => _RoomCard(room: room),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});
  final Room room;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text('Kamar ${room.name}'),
            subtitle: Text('${Fmt.rupiah(room.priceMonthly)} / bulan'
                '${room.tenantName == null ? '' : '\n${room.tenantName}'}'),
            trailing: StatusBadge.room(room.status),
            onTap: () => context.push(AppRoutes.roomForm(room.propertyId),
                extra: room),
          ),
          if (room.status == 'available')
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    context.push(AppRoutes.contractForm, extra: room.id),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Isi penyewa'),
              ),
            ),
        ],
      ),
    );
  }
}
