class PatientNote {
  final String id;
  final String patientId;
  final String doctorId;
  final String note;
  final DateTime? createdAt;
  final String? authorName;
  final String? authorRole;

  PatientNote({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.note,
    required this.createdAt,
    required this.authorName,
    required this.authorRole,
  });

  factory PatientNote.fromJson(Map<String, dynamic> json) {
    final user = json['users'];

    return PatientNote(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      doctorId: (json['doctor_id'] ?? json['doctorId'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      createdAt: DateTime.tryParse(
        (json['created_at'] ?? json['createdAt'] ?? '').toString(),
      ),
      authorName: user is Map ? user['full_name']?.toString() : null,
      authorRole: user is Map ? user['role']?.toString() : null,
    );
  }
}
