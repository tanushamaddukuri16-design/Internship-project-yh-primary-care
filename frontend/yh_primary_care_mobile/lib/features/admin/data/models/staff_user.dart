class StaffUser {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  StaffUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayRole {
    switch (role.toUpperCase()) {
      case 'DOCTOR':
        return 'Doctor';
      case 'NURSE':
        return 'Nurse';
      case 'RECEPTION':
        return 'Reception';
      default:
        return role;
    }
  }

  factory StaffUser.fromJson(Map<String, dynamic> json) {
    return StaffUser(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['fullName'] ?? '').toString(),
      role: (json['role'] ?? '').toString().toUpperCase(),
      isActive: json['is_active'] is bool
          ? json['is_active'] as bool
          : json['isActive'] is bool
          ? json['isActive'] as bool
          : true,
      createdAt: _dateTimeValue(json['created_at'] ?? json['createdAt']),
      updatedAt: _dateTimeValue(json['updated_at'] ?? json['updatedAt']),
    );
  }
}

DateTime? _dateTimeValue(dynamic value) {
  if (value == null) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}
