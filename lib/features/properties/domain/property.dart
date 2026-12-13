class Property {
  const Property({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.dueDay,
    this.roomCount = 0,
  });

  final String id;
  final String name;

  /// kost | kontrakan
  final String type;
  final String address;
  final int dueDay;
  final int roomCount;

  factory Property.fromJson(Map<String, dynamic> json) => Property(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        address: json['address'] as String,
        dueDay: json['due_day'] as int,
        roomCount: ((json['rooms'] as List?)?.firstOrNull?['count'] ?? 0) as int,
      );
}
