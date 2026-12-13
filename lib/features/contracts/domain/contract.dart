class Contract {
  const Contract({
    required this.id,
    required this.tenantName,
    required this.roomName,
    required this.propertyName,
    required this.startDate,
    required this.endDate,
    required this.rentPrice,
    required this.depositAmount,
    required this.status,
  });

  final String id;
  final String tenantName;
  final String roomName;
  final String propertyName;
  final DateTime startDate;
  final DateTime endDate;
  final num rentPrice;
  final num depositAmount;

  /// active | ended
  final String status;

  bool get isActive => status == 'active';

  factory Contract.fromJson(Map<String, dynamic> json) {
    final room = json['rooms'] as Map<String, dynamic>;
    return Contract(
      id: json['id'] as String,
      tenantName: (json['tenants'] as Map)['full_name'] as String,
      roomName: room['name'] as String,
      propertyName: (room['properties'] as Map)['name'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      rentPrice: num.parse(json['rent_price'].toString()),
      depositAmount: num.parse(json['deposit_amount'].toString()),
      status: json['status'] as String,
    );
  }
}
