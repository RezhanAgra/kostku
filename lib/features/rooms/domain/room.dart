class Room {
  const Room({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.priceMonthly,
    required this.status,
    this.floor,
    this.depositAmount = 0,
    this.tenantName,
  });

  final String id;
  final String propertyId;
  final String name;
  final int? floor;
  final num priceMonthly;
  final num depositAmount;

  /// available | occupied | maintenance
  final String status;
  final String? tenantName;

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        id: json['id'] as String,
        propertyId: json['property_id'] as String,
        name: json['name'] as String,
        floor: json['floor'] as int?,
        priceMonthly: num.parse(json['price_monthly'].toString()),
        depositAmount: num.parse((json['deposit_amount'] ?? 0).toString()),
        status: json['status'] as String,
        tenantName: json['tenant_name'] as String?,
      );
}
