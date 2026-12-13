// Test login dengan repository palsu (tanpa jaringan).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kostku/app.dart';
import 'package:kostku/core/network/api_exception.dart';
import 'package:kostku/features/auth/data/auth_repository.dart';
import 'package:kostku/features/auth/domain/app_user.dart';
import 'package:kostku/features/contracts/data/contract_repository.dart';
import 'package:kostku/features/home/data/dashboard_repository.dart';
import 'package:kostku/features/home/domain/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuth implements AuthRepository {
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  AppUser? currentUser;

  @override
  Stream<AppUser?> get changes => _changes.stream;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'rahasia123') {
      throw ApiException('Email atau password salah.');
    }
    _changes.add(AppUser(id: 'u1', name: 'Budi', email: email));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  Future<void> login(WidgetTester tester, String email, String password) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuth()),
        dashboardProvider.overrideWith((ref) => const DashboardSummary(
              totalRooms: 4,
              occupiedRooms: 3,
              emptyRooms: 1,
              incomeMonth: 2700000,
              overdueAmount: 0,
            )),
        contractsProvider.overrideWith((ref) => []),
      ],
      child: const KostKuApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
  }

  testWidgets('login berhasil masuk ke Beranda', (tester) async {
    await login(tester, 'budi@contoh.id', 'rahasia123');

    expect(find.text('Halo, Budi'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
  });

  testWidgets('password salah menampilkan pesan', (tester) async {
    await login(tester, 'budi@contoh.id', 'salahsekali');

    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.text('Halo, Budi'), findsNothing);
  });

  testWidgets('input tidak valid tidak dikirim', (tester) async {
    await login(tester, 'bukan-email', '123');

    expect(find.text('Masukkan email yang valid'), findsOneWidget);
    expect(find.text('Minimal 8 karakter'), findsOneWidget);
  });
}
