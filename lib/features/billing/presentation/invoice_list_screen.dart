import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice.dart';

class InvoiceListScreen extends ConsumerWidget {
  const InvoiceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(invoicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan')),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(invoicesProvider.future),
        child: AsyncValueView<List<Invoice>>(
          value: invoices,
          onRetry: () => ref.invalidate(invoicesProvider),
          isEmpty: (d) => d.isEmpty,
          emptyMessage: 'Belum ada tagihan',
          builder: (data) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final invoice = data[i];
              return Card(
                child: ListTile(
                  title: Text(invoice.number),
                  subtitle: Text('${Fmt.rupiah(invoice.totalAmount)}\n'
                      'Jatuh tempo ${Fmt.date(invoice.dueDate)}'),
                  isThreeLine: true,
                  trailing: StatusBadge.invoice(invoice.status),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
