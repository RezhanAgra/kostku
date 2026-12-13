import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/providers.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../domain/invoice.dart';

class InvoiceRepository {
  InvoiceRepository(this._client);
  final SupabaseClient _client;

  static const _columns =
      '*, payments(*), contracts(tenants(full_name), rooms(name))';

  Future<List<Invoice>> fetchAll() => guard(() async {
        final rows = await _client
            .from('invoices')
            .select(_columns)
            .order('due_date', ascending: false)
            .order('invoice_number', ascending: false);
        return rows.map(Invoice.fromJson).toList();
      });

  /// Mengembalikan jumlah tagihan baru. Aman dipanggil berulang.
  Future<int> generate(DateTime month) => guard(() async {
        final count = await _client.rpc('generate_invoices',
            params: {'p_month': Fmt.sqlDate(month)});
        return count as int;
      });

  Future<void> pay(String invoiceId,
          {required num amount,
          required String method,
          required DateTime paidAt}) =>
      guard(() => _client.from('payments').insert({
            'invoice_id': invoiceId,
            'amount': amount,
            'method': method,
            'paid_at': Fmt.sqlDate(paidAt),
          }));

  Future<void> deletePayment(String id) =>
      guard(() => _client.from('payments').delete().eq('id', id));

  Future<void> voidInvoice(String id) => guard(() => _client
      .from('invoices')
      .update({'status': 'void'})
      .eq('id', id)
      .eq('paid_amount', 0));
}

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
  (ref) => InvoiceRepository(ref.watch(supabaseProvider)),
);

final invoicesProvider = FutureProvider.autoDispose<List<Invoice>>((ref) {
  ref.watch(dataVersionProvider);
  return ref.watch(invoiceRepositoryProvider).fetchAll();
});
