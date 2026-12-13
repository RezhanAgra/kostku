import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice.dart';

const _methods = {
  'transfer': 'Transfer',
  'cash': 'Tunai',
  'ewallet': 'E-wallet',
};

class InvoiceDetailScreen extends ConsumerWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(invoicesProvider);
    final repo = ref.read(invoiceRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail tagihan')),
      body: AsyncValueView<List<Invoice>>(
        value: invoices,
        onRetry: () => ref.invalidate(invoicesProvider),
        builder: (all) {
          final inv = all.where((i) => i.id == invoiceId).firstOrNull;
          if (inv == null) {
            return const Center(child: Text('Tagihan tidak ditemukan.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(inv.number),
                      subtitle: Text(
                          '${inv.tenantName} - Kamar ${inv.roomName}\n'
                          'Jatuh tempo ${Fmt.date(inv.dueDate)}'),
                      trailing:
                          StatusBadge.invoice(inv.statusOn(DateTime.now())),
                    ),
                    _Row('Total', Fmt.rupiah(inv.totalAmount)),
                    _Row('Sudah dibayar', Fmt.rupiah(inv.paidAmount)),
                    _Row('Sisa', Fmt.rupiah(inv.remaining)),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final p in inv.payments) ...[
                Card(
                  child: ListTile(
                    title: Text(Fmt.rupiah(p.amount)),
                    subtitle: Text(
                        '${_methods[p.method] ?? p.method} - ${Fmt.date(p.paidAt)}'),
                    trailing: IconButton(
                      tooltip: 'Hapus pembayaran',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final yes = await confirm(context,
                            title: 'Hapus pembayaran?',
                            message: 'Sisa tagihan akan dihitung ulang.',
                            yes: 'Hapus');
                        if (yes && context.mounted) {
                          await runAction(
                              context, ref, () => repo.deletePayment(p.id));
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (inv.isOpen)
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => PaymentFormScreen(invoice: inv))),
                  child: const Text('Catat pembayaran'),
                ),
              if (inv.status == 'unpaid')
                TextButton(
                  onPressed: () async {
                    final yes = await confirm(context,
                        title: 'Batalkan tagihan?',
                        message: 'Tagihan yang dibatalkan tidak bisa dipakai '
                            'atau dibuat ulang untuk bulan yang sama.',
                        yes: 'Batalkan tagihan');
                    if (yes && context.mounted) {
                      await runAction(
                          context, ref, () => repo.voidInvoice(inv.id));
                    }
                  },
                  child: const Text('Batalkan tagihan'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key, required this.invoice});
  final Invoice invoice;

  @override
  ConsumerState<PaymentFormScreen> createState() => _State();
}

class _State extends ConsumerState<PaymentFormScreen> {
  late final _amount = TextEditingController(
      text: widget.invoice.remaining.toStringAsFixed(0));
  String _method = 'transfer';
  DateTime _paidAt = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Catat pembayaran',
      onSubmit: () => ref.read(invoiceRepositoryProvider).pay(
            widget.invoice.id,
            amount: num.parse(_amount.text),
            method: _method,
            paidAt: _paidAt,
          ),
      children: [
        MoneyField(controller: _amount, label: 'Jumlah'),
        DropdownButtonFormField<String>(
          initialValue: _method,
          decoration: const InputDecoration(labelText: 'Metode'),
          items: [
            for (final m in _methods.entries)
              DropdownMenuItem(value: m.key, child: Text(m.value)),
          ],
          onChanged: (v) => _method = v!,
        ),
        DateField(
          label: 'Tanggal bayar',
          value: _paidAt,
          onChanged: (v) => setState(() => _paidAt = v),
        ),
      ],
    );
  }
}
