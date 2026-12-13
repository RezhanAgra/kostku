class Room {
  const Room({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.priceMonthly,
    required this.status,
    this.propertyName = '',
    this.floor,
    this.depositAmount = 0,
    this.tenantName,
    this.contractId,
  });

  final String id;
  final String propertyId;
  final String propertyName;
  final String name;
  final int? floor;
  final num priceMonthly;
  final num depositAmount;

  /// available | occupied | maintenance
  final String status;
  final String? tenantName;
  final String? contractId;

  factory Room.fromJson(Map<String, dynamic> json) {
    final active = (json['contracts'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .where((c) => c['status'] == 'active')
        .firstOrNull;
    return Room(
      id: json['id'] as String,
      propertyId: json['property_id'] as String,
      propertyName: (json['properties'] as Map?)?['name'] as String? ?? '',
      name: json['name'] as String,
      floor: json['floor'] as int?,
      priceMonthly: num.parse(json['price_monthly'].toString()),
      depositAmount: num.parse((json['deposit_amount'] ?? 0).toString()),
      status: json['status'] as String,
      tenantName: (active?['tenants'] as Map?)?['full_name'] as String?,
      contractId: active?['id'] as String?,
    );
  }
}
