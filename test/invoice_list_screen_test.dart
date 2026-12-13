import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kostku/core/network/api_exception.dart';
import 'package:kostku/features/billing/data/invoice_repository.dart';
import 'package:kostku/features/billing/domain/invoice.dart';
import 'package:kostku/features/billing/presentation/invoice_list_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Gagal pada panggilan pertama, berhasil pada panggilan berikutnya.
class _FlakyRepository implements InvoiceRepository {
  int calls = 0;

  @override
  Future<List<Invoice>> fetchAll() async {
    if (++calls == 1) throw ApiException('Gagal memuat tagihan');
    return [
      Invoice(
        id: 'i1',
        number: 'INV-202612-0001',
        dueDate: DateTime(2026, 12, 5),
        totalAmount: 900000,
        status: 'unpaid',
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('menampilkan error lalu data setelah Coba lagi', (tester) async {
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        invoiceRepositoryProvider.overrideWithValue(_FlakyRepository()),
      ],
      child: const MaterialApp(home: InvoiceListScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat tagihan'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('INV-202612-0001'), findsOneWidget);
    expect(find.text('Belum bayar'), findsOneWidget);
  });
}
