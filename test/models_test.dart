import 'package:flutter_test/flutter_test.dart';
import 'package:kostku/core/network/api_exception.dart';
import 'package:kostku/features/billing/domain/invoice.dart';
import 'package:kostku/features/rooms/domain/room.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('Invoice: angka string, sisa, dan status telat', () {
    final invoice = Invoice.fromJson(const {
      'id': 'i1',
      'invoice_number': 'INV-202612-0001',
      'due_date': '2026-12-05',
      'total_amount': '900000.00',
      'paid_amount': 400000,
      'status': 'partial',
    });

    expect(invoice.remaining, 500000);
    expect(invoice.statusOn(DateTime(2026, 12, 5, 23)), 'partial');
    expect(invoice.statusOn(DateTime(2026, 12, 6)), 'overdue');
  });

  test('Room: nama penyewa diambil dari kontrak aktif saja', () {
    final room = Room.fromJson(const {
      'id': 'r1',
      'property_id': 'p1',
      'name': 'A-01',
      'price_monthly': 900000,
      'status': 'occupied',
      'contracts': [
        {'id': 'k1', 'status': 'ended', 'tenants': {'full_name': 'Lama'}},
        {'id': 'k2', 'status': 'active', 'tenants': {'full_name': 'Baru'}},
      ],
    });

    expect(room.tenantName, 'Baru');
    expect(room.contractId, 'k2');
  });

  test('ApiException menerjemahkan error Supabase', () {
    expect(
      ApiException.from(const PostgrestException(message: 'x', code: '23505'))
          .message,
      'Data yang sama sudah ada.',
    );
    expect(
      ApiException.from(const AuthException('x', code: 'invalid_credentials'))
          .message,
      'Email atau password salah.',
    );
    expect(ApiException.from(Exception('socket')).message,
        contains('internet'));
  });
}
