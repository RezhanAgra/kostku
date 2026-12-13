import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kostku/core/network/api_exception.dart';
import 'package:kostku/features/billing/data/invoice_repository.dart';

/// Pengganti jaringan: selalu membalas dengan status dan body yang ditentukan.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);
  final int status;
  final Object body;
  String? requestedPath;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requestedPath = options.path;
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

InvoiceRepository _repo(_FakeAdapter adapter) => InvoiceRepository(
      Dio()..httpClientAdapter = adapter,
      useMock: false,
    );

void main() {
  const json = {
    'id': 'i1',
    'invoice_number': 'INV-202612-0001',
    'due_date': '2026-12-05',
    'total_amount': '900000.00',
    'paid_amount': '400000.00',
    'status': 'partial',
  };

  test('membaca respons berbentuk {data: [...]}', () async {
    final adapter = _FakeAdapter(200, {
      'data': [json],
    });

    final result = await _repo(adapter).fetchInvoices();

    expect(adapter.requestedPath, '/invoices');
    expect(result.single.number, 'INV-202612-0001');
    expect(result.single.dueDate, DateTime(2026, 12, 5));
    expect(result.single.totalAmount, 900000);
    expect(result.single.paidAmount, 400000);
    expect(result.single.status, 'partial');
  });

  test('membaca respons berbentuk list', () async {
    final result = await _repo(_FakeAdapter(200, [json])).fetchInvoices();

    expect(result, hasLength(1));
  });

  test('error server menjadi ApiException', () async {
    final repo = _repo(_FakeAdapter(500, {'message': 'Server sibuk'}));

    await expectLater(
      repo.fetchInvoices(),
      throwsA(isA<ApiException>()
          .having((e) => e.message, 'message', 'Server sibuk')
          .having((e) => e.statusCode, 'statusCode', 500)),
    );
  });

  test('mode mock tidak menyentuh jaringan', () async {
    final adapter = _FakeAdapter(500, {});
    final repo = InvoiceRepository(Dio()..httpClientAdapter = adapter,
        useMock: true);

    expect(await repo.fetchInvoices(), hasLength(3));
    expect(adapter.requestedPath, isNull);
  });
}
