import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/list_page.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/contract_repository.dart';
import '../domain/contract.dart';

class ContractListScreen extends ConsumerWidget {
  const ContractListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListPage<Contract>(
      title: 'Kontrak sewa',
      value: ref.watch(contractsProvider),
      emptyMessage: 'Belum ada kontrak.',
      emptyIcon: Icons.description_outlined,
      actionLabel: 'Kontrak',
      onAction: () => context.push(AppRoutes.contractForm),
      itemBuilder: (context, c) => Card(
        child: Column(
          children: [
            ListTile(
              title: Text(c.tenantName),
              subtitle: Text('${c.propertyName} - Kamar ${c.roomName}\n'
                  '${Fmt.date(c.startDate)} s.d. ${Fmt.date(c.endDate)}\n'
                  '${Fmt.rupiah(c.rentPrice)} / bulan, '
                  'deposit ${Fmt.rupiah(c.depositAmount)}'),
              trailing: StatusBadge.contract(c.status),
            ),
            if (c.isActive)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    final yes = await confirm(context,
                        title: 'Akhiri kontrak?',
                        message:
                            'Kamar ${c.roomName} akan menjadi tersedia lagi.',
                        yes: 'Akhiri');
                    if (yes && context.mounted) {
                      await runAction(context, ref,
                          () => ref.read(contractRepositoryProvider).end(c.id));
                    }
                  },
                  child: const Text('Akhiri kontrak'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
