class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.dueDate,
    required this.totalAmount,
    required this.status,
    this.paidAmount = 0,
  });

  final String id;
  final String number;
  final DateTime dueDate;
  final num totalAmount;
  final num paidAmount;

  /// unpaid | partial | paid | overdue | void
  final String status;

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
        id: json['id'] as String,
        number: json['invoice_number'] as String,
        dueDate: DateTime.parse(json['due_date'] as String),
        // NUMERIC PostgreSQL bisa dikirim sebagai string.
        totalAmount: num.parse(json['total_amount'].toString()),
        paidAmount: num.parse((json['paid_amount'] ?? 0).toString()),
        status: json['status'] as String,
      );
}
