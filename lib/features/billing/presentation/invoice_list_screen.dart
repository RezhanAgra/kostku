import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/list_page.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice.dart';

class InvoiceListScreen extends ConsumerWidget {
  const InvoiceListScreen({super.key});

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    var count = 0;
    final ok = await runAction(context, ref, () async {
      count = await ref.read(invoiceRepositoryProvider).generate(now);
    });
    if (ok && context.mounted) {
      showMessage(
          context,
          count == 0
              ? 'Semua tagihan ${Fmt.month(now)} sudah dibuat.'
              : '$count tagihan ${Fmt.month(now)} dibuat.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListPage<Invoice>(
      title: 'Tagihan',
      value: ref.watch(invoicesProvider),
      emptyMessage: 'Belum ada tagihan. Buat tagihan untuk kontrak aktif.',
      emptyIcon: Icons.receipt_long_outlined,
      actionLabel: 'Tagihan bulan ini',
      onAction: () => _generate(context, ref),
      itemBuilder: (context, invoice) => Card(
        child: ListTile(
          title: Text(invoice.tenantName.isEmpty
              ? invoice.number
              : '${invoice.tenantName} - ${invoice.roomName}'),
          subtitle: Text('${Fmt.rupiah(invoice.totalAmount)}\n'
              'Jatuh tempo ${Fmt.date(invoice.dueDate)}'),
          isThreeLine: true,
          trailing: StatusBadge.invoice(invoice.statusOn(DateTime.now())),
          onTap: () => context.push(AppRoutes.invoice(invoice.id)),
        ),
      ),
    );
  }
}
