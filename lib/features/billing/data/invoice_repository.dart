import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/invoice.dart';

class InvoiceRepository {
  InvoiceRepository(this._dio, {this.useMock = AppConfig.useMock});

  final Dio _dio;
  final bool useMock;

  Future<List<Invoice>> fetchInvoices() async {
    if (useMock) return _mockInvoices();
    try {
      final res = await _dio.get('/invoices');
      final body = res.data;
      final list = (body is Map ? body['data'] : body) as List;
      return list
          .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Invoice>> _mockInvoices() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return [
      Invoice(
        id: 'i1',
        number: 'INV-202612-0001',
        dueDate: DateTime(2026, 12, 5),
        totalAmount: 900000,
        paidAmount: 900000,
        status: 'paid',
      ),
      Invoice(
        id: 'i2',
        number: 'INV-202612-0002',
        dueDate: DateTime(2026, 12, 20),
        totalAmount: 1050000,
        status: 'unpaid',
      ),
      Invoice(
        id: 'i3',
        number: 'INV-202611-0007',
        dueDate: DateTime(2026, 11, 5),
        totalAmount: 900000,
        status: 'overdue',
      ),
    ];
  }
}

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
  (ref) => InvoiceRepository(ref.watch(dioProvider)),
);

final invoicesProvider = FutureProvider.autoDispose<List<Invoice>>(
  (ref) => ref.watch(invoiceRepositoryProvider).fetchInvoices(),
  // Tanpa retry otomatis, supaya error dan tombol "Coba lagi" langsung tampil.
  retry: (_, _) => null,
);
