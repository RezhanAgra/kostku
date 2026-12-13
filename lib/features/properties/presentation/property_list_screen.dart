import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/list_page.dart';
import '../data/property_repository.dart';
import '../domain/property.dart';

class PropertyListScreen extends ConsumerWidget {
  const PropertyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListPage<Property>(
      title: 'Properti',
      value: ref.watch(propertiesProvider),
      emptyMessage: 'Belum ada properti. Tambahkan kost atau kontrakan Anda.',
      emptyIcon: Icons.apartment_outlined,
      actionLabel: 'Properti',
      onAction: () => context.push(AppRoutes.propertyForm),
      itemBuilder: (context, p) => Card(
        child: ListTile(
          leading: const Icon(Icons.apartment),
          title: Text(p.name),
          subtitle: Text(
              '${p.type == 'kost' ? 'Kost' : 'Kontrakan'} - ${p.roomCount} kamar\n${p.address}'),
          isThreeLine: true,
          trailing: IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.propertyForm, extra: p),
          ),
          onTap: () => context.push(AppRoutes.rooms(p.id)),
        ),
      ),
    );
  }
}
