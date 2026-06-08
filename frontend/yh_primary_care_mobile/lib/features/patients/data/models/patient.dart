class Patient {
  final String id;
  final String patientCode;
  final String firstName;
  final String lastName;
  final int age;
  final String gender;
  final String? phone;
  final String? qrCode;
  final String priority;
  final String status;

  Patient({
    required this.id,
    required this.patientCode,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.gender,
    required this.phone,
    required this.qrCode,
    required this.priority,
    required this.status,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'].toString(),
      patientCode: (json['patient_code'] ?? json['patientCode'] ?? '')
          .toString(),
      firstName: (json['first_name'] ?? json['firstName'] ?? '').toString(),
      lastName: (json['last_name'] ?? json['lastName'] ?? '').toString(),
      age: json['age'] is int
          ? json['age']
          : int.tryParse(json['age']?.toString() ?? '') ?? 0,
      gender: (json['gender'] ?? 'Unknown').toString(),
      phone: json['phone']?.toString(),
      qrCode: (json['qr_code'] ?? json['qrCode'])?.toString(),
      priority: (json['current_priority'] ?? json['priority'] ?? 'P4')
          .toString(),
      status: (json['status'] ?? 'WAITING').toString(),
    );
  }
}
