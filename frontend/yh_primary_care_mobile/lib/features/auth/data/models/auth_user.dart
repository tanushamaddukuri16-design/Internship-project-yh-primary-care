class AuthUser {
  final String id;
  final String email;
  final String fullName;
  final String role;

  AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  bool get isDoctor => role.toUpperCase() == 'DOCTOR';
  bool get isNurse => role.toUpperCase() == 'NURSE';
  bool get isAdmin => role.toUpperCase() == 'ADMIN';
  bool get isReception => role.toUpperCase() == 'RECEPTION';

  bool get canRegisterPatients => isReception || isAdmin;
  bool get canRecordVitals => isNurse || isAdmin;
  bool get canAddNotes => isDoctor || isAdmin;
  bool get canManagePatientStatus => isDoctor || isAdmin;

  String get displayRole {
    final normalized = role.toUpperCase();

    switch (normalized) {
      case 'DOCTOR':
        return 'Doctor';
      case 'NURSE':
        return 'Nurse';
      case 'ADMIN':
        return 'Admin';
      case 'RECEPTION':
        return 'Reception';
      default:
        return role;
    }
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      fullName: (json['fullName'] ?? json['full_name'] ?? '').toString(),
      role: (json['role'] ?? '').toString().toUpperCase(),
    );
  }
}
