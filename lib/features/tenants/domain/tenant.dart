class Tenant {
  const Tenant({
    required this.id,
    required this.fullName,
    required this.phone,
    this.notes,
  });

  final String id;
  final String fullName;
  final String phone;
  final String? notes;

  factory Tenant.fromJson(Map<String, dynamic> json) => Tenant(
        id: json['id'] as String,
        fullName: json['full_name'] as String,
        phone: json['phone'] as String,
        notes: json['notes'] as String?,
      );
}
