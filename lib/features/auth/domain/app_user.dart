enum UserRole {
  owner,
  staff,
  tenant;

  static UserRole parse(String? value) => UserRole.values.firstWhere(
        (r) => r.name == value,
        orElse: () => UserRole.tenant,
      );

  bool get isManager => this == UserRole.owner || this == UserRole.staff;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: UserRole.parse(json['role'] as String?),
      );
}
