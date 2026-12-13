// Test login memakai mode demo (USE_MOCK=true, default).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kostku/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  // Storage kosong di setiap test, jadi app selalu mulai dari halaman login.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> login(WidgetTester tester, String email, String password) async {
    await tester.pumpWidget(const ProviderScope(child: KostKuApp()));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    // Lewati jeda 600 ms di mock login.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('login owner masuk ke Beranda dengan menu Properti',
      (tester) async {
    await login(tester, 'owner@kostku.id', 'rahasia1');

    expect(find.text('Okupansi'), findsOneWidget);
    expect(find.widgetWithText(NavigationDestination, 'Properti'),
        findsOneWidget);
  });

  testWidgets('login tenant tidak menampilkan menu Properti', (tester) async {
    await login(tester, 'tenant@kostku.id', 'rahasia1');

    expect(find.text('Okupansi'), findsOneWidget);
    expect(
        find.widgetWithText(NavigationDestination, 'Properti'), findsNothing);
  });

  testWidgets('input tidak valid tetap di halaman login', (tester) async {
    await login(tester, 'bukan-email', '123');

    expect(find.text('Masukkan email yang valid'), findsOneWidget);
    expect(find.text('Minimal 6 karakter'), findsOneWidget);
    expect(find.text('Okupansi'), findsNothing);
  });
}
