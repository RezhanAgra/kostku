import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kostku/core/widgets/async_value_view.dart';
import 'package:kostku/core/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

  Widget view(AsyncValue<List<int>> value, {VoidCallback? onRetry}) =>
      AsyncValueView<List<int>>(
        value: value,
        onRetry: onRetry,
        isEmpty: (d) => d.isEmpty,
        emptyMessage: 'Kosong',
        builder: (d) => Text('Isi ${d.length}'),
      );

  testWidgets('StatusBadge.invoice menampilkan label sesuai status',
      (tester) async {
    const labels = {
      'paid': 'Lunas',
      'partial': 'Sebagian',
      'overdue': 'Telat',
      'void': 'Batal',
      'unpaid': 'Belum bayar',
    };
    for (final entry in labels.entries) {
      await pump(tester, StatusBadge.invoice(entry.key));
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
    }
  });

  testWidgets('AsyncValueView: loading', (tester) async {
    await pump(tester, view(const AsyncLoading()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AsyncValueView: data dan kosong', (tester) async {
    await pump(tester, view(const AsyncData([1, 2])));
    expect(find.text('Isi 2'), findsOneWidget);

    await pump(tester, view(const AsyncData([])));
    expect(find.text('Kosong'), findsOneWidget);
  });

  testWidgets('AsyncValueView: error bisa dicoba lagi', (tester) async {
    var retried = false;
    await pump(
      tester,
      view(const AsyncError('Gagal', StackTrace.empty),
          onRetry: () => retried = true),
    );

    expect(find.text('Gagal'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    expect(retried, isTrue);
  });
}
