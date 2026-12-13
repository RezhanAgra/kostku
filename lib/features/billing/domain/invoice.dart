class Payment {
  const Payment({
    required this.id,
    required this.amount,
    required this.method,
    required this.paidAt,
  });

  final String id;
  final num amount;

  /// cash | transfer | ewallet
  final String method;
  final DateTime paidAt;

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'] as String,
        amount: num.parse(json['amount'].toString()),
        method: json['method'] as String,
        paidAt: DateTime.parse(json['paid_at'] as String),
      );
}

class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.dueDate,
    required this.totalAmount,
    required this.status,
    this.paidAmount = 0,
    this.tenantName = '',
    this.roomName = '',
    this.payments = const [],
  });

  final String id;
  final String number;
  final DateTime dueDate;
  final num totalAmount;
  final num paidAmount;
  final String tenantName;
  final String roomName;
  final List<Payment> payments;

  /// unpaid | partial | paid | void
  final String status;

  num get remaining => totalAmount - paidAmount;
  bool get isOpen => status == 'unpaid' || status == 'partial';

  /// "overdue" dihitung saat ditampilkan, karena berubah seiring tanggal.
  String statusOn(DateTime now) =>
      isOpen && dueDate.isBefore(DateTime(now.year, now.month, now.day))
          ? 'overdue'
          : status;

  factory Invoice.fromJson(Map<String, dynamic> json) {
    final contract = json['contracts'] as Map<String, dynamic>?;
    return Invoice(
      id: json['id'] as String,
      number: json['invoice_number'] as String,
      dueDate: DateTime.parse(json['due_date'] as String),
      // NUMERIC PostgreSQL bisa dikirim sebagai string.
      totalAmount: num.parse(json['total_amount'].toString()),
      paidAmount: num.parse((json['paid_amount'] ?? 0).toString()),
      status: json['status'] as String,
      tenantName: (contract?['tenants'] as Map?)?['full_name'] as String? ?? '',
      roomName: (contract?['rooms'] as Map?)?['name'] as String? ?? '',
      payments: [
        for (final p in json['payments'] as List? ?? const [])
          Payment.fromJson(p as Map<String, dynamic>),
      ],
    );
  }
}
