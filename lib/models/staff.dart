class StaffMember {
  final String id;
  final String name;
  final String email;
  final String role; // 'owner' | 'manager' | 'cashier'
  final bool active;

  StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
  });

  factory StaffMember.fromMap(String id, Map<String, dynamic> map) {
    return StaffMember(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'cashier',
      active: map['active'] ?? true,
    );
  }
}
