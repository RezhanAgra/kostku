// Menguji repository terhadap Supabase sungguhan (lokal). Jalankan:
//   supabase start
//   flutter test test/integration --dart-define-from-file=env.local.json
// Jangan arahkan ke project produksi: test ini membuat dan menghapus akun.

import 'package:flutter_test/flutter_test.dart';
import 'package:kostku/core/config/app_config.dart';
import 'package:kostku/core/network/api_exception.dart';
import 'package:kostku/features/auth/data/auth_repository.dart';
import 'package:kostku/features/billing/data/invoice_repository.dart';
import 'package:kostku/features/contracts/data/contract_repository.dart';
import 'package:kostku/features/home/data/dashboard_repository.dart';
import 'package:kostku/features/properties/data/property_repository.dart';
import 'package:kostku/features/rooms/data/room_repository.dart';
import 'package:kostku/features/tenants/data/tenant_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient _client() => SupabaseClient(
      AppConfig.supabaseUrl,
      AppConfig.supabaseKey,
      authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit, autoRefreshToken: false),
    );

Matcher _fails(String text) => throwsA(
    isA<ApiException>().having((e) => e.message, 'message', contains(text)));

void main() {
  test('alur lengkap dan isolasi antar pemilik', () async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final a = _client();
    final b = _client();
    final authA = AuthRepository(a);
    final authB = AuthRepository(b);
    expect(await authA.signUp('Ani', 'a$stamp@contoh.id', 'rahasia123'), false);
    expect(await authB.signUp('Budi', 'b$stamp@contoh.id', 'rahasia123'), false);

    final properties = PropertyRepository(a);
    final rooms = RoomRepository(a);
    final tenants = TenantRepository(a);
    final contracts = ContractRepository(a);
    final invoices = InvoiceRepository(a);
    final dashboard = DashboardRepository(a);

    await properties.save({'name': 'Melati', 'address': 'Jl. A', 'due_day': 5});
    final property = (await properties.fetchAll()).single;
    final room = {
      'property_id': property.id,
      'name': 'A-01',
      'price_monthly': 900000,
    };
    await rooms.save(room);
    await expectLater(rooms.save(room), _fails('sudah ada'));
    final roomId = (await rooms.fetchAll()).single.id;
    await tenants.save({'full_name': 'Citra', 'phone': '08123456789'});
    final tenantId = (await tenants.fetchAll()).single.id;

    await contracts.create({
      'room_id': roomId,
      'tenant_id': tenantId,
      'start_date': '2026-01-01',
      'end_date': '2027-01-01',
      'rent_price': 900000,
    });
    expect((await rooms.fetchAll()).single.status, 'occupied');
    expect((await rooms.fetchAll()).single.tenantName, 'Citra');
    expect((await properties.fetchAll()).single.roomCount, 1);

    final month = DateTime(2026, 12, 13);
    expect(await invoices.generate(month), 1);
    expect(await invoices.generate(month), 0, reason: 'tidak boleh ganda');
    var invoice = (await invoices.fetchAll()).single;
    expect(invoice.number, 'INV-202612-0001');
    expect(invoice.dueDate, DateTime(2026, 12, 5));
    expect(invoice.tenantName, 'Citra');
    expect((await dashboard.fetch(month)).overdueAmount, 900000);

    await invoices.pay(invoice.id,
        amount: 400000, method: 'cash', paidAt: month);
    await expectLater(
      invoices.pay(invoice.id, amount: 600000, method: 'cash', paidAt: month),
      _fails('melebihi'),
    );
    invoice = (await invoices.fetchAll()).single;
    expect(invoice.status, 'partial');
    expect(invoice.remaining, 500000);
    final summary = await dashboard.fetch(month);
    expect(summary.incomeMonth, 400000);
    expect(summary.overdueAmount, 500000);
    expect(summary.occupancyPercent, 100);

    await expectLater(tenants.delete(tenantId), _fails('masih dipakai'));

    // Pemilik lain tidak bisa melihat, mengubah, atau menumpang data A.
    expect(await PropertyRepository(b).fetchAll(), isEmpty);
    expect(await InvoiceRepository(b).fetchAll(), isEmpty);
    await InvoiceRepository(b).deletePayment(invoice.payments.single.id);
    await PropertyRepository(b).delete(property.id);
    expect((await invoices.fetchAll()).single.paidAmount, 400000);
    await expectLater(
      RoomRepository(b).save({...room, 'name': 'X'}),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      InvoiceRepository(b)
          .pay(invoice.id, amount: 1, method: 'cash', paidAt: month),
      throwsA(isA<ApiException>()),
    );

    // Tanpa login tidak ada akses.
    final anon = _client();
    await expectLater(
        PropertyRepository(anon).fetchAll(), throwsA(isA<ApiException>()));

    await contracts.end((await contracts.fetchAll()).single.id);
    expect((await rooms.fetchAll()).single.status, 'available');

    await invoices.deletePayment(invoice.payments.single.id);
    await invoices.voidInvoice(invoice.id);
    expect((await invoices.fetchAll()).single.status, 'void');

    await authA.updateName('Ani Baru');
    await authA.deleteAccount();
    await expectLater(
        authA.signIn('a$stamp@contoh.id', 'rahasia123'), _fails('salah'));
    await authB.deleteAccount();
  },
      skip: AppConfig.isConfigured ? false : 'butuh Supabase lokal (env)',
      timeout: const Timeout(Duration(minutes: 2)));
}
