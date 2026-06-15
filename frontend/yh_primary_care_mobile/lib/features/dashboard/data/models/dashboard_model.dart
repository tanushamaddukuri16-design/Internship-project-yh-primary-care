class DashboardPatient {
  final String id;
  final String patientCode;
  final String name;
  final int age;
  final String gender;
  final String priority;
  final String status;
  final DateTime createdAt;

  DashboardPatient({
    required this.id,
    required this.patientCode,
    required this.name,
    required this.age,
    required this.gender,
    required this.priority,
    required this.status,
    required this.createdAt,
  });

  factory DashboardPatient.fromJson(Map<String, dynamic> json) {
    return DashboardPatient(
      id: (json['id'] ?? '').toString(),
      patientCode: (json['patientCode'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      age: json['age'] is int
          ? json['age']
          : int.tryParse(json['age']?.toString() ?? '') ?? 0,
      gender: (json['gender'] ?? 'Unknown').toString(),
      priority: (json['priority'] ?? 'P4').toString(),
      status: (json['status'] ?? 'WAITING').toString(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class DashboardModel {
  final int totalPatients;
  final int p1;
  final int p2;
  final int p3;
  final int p4;
  final int p5;

  final List<DashboardPatient> patients;

  DashboardModel({
    required this.totalPatients,
    required this.p1,
    required this.p2,
    required this.p3,
    required this.p4,
    required this.p5,
    required this.patients,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final summary = (json['summary'] as Map?)?.cast<String, dynamic>() ?? {};

    return DashboardModel(
      totalPatients: _intValue(summary['totalPatients']),
      p1: _intValue(summary['p1']),
      p2: _intValue(summary['p2']),
      p3: _intValue(summary['p3']),
      p4: _intValue(summary['p4']),
      p5: _intValue(summary['p5']),
      patients: ((json['patients'] as List?) ?? [])
          .map(
            (e) => DashboardPatient.fromJson(
              (e as Map?)?.cast<String, dynamic>() ?? {},
            ),
          )
          .toList(),
    );
  }
}

int _intValue(dynamic value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? 0;
}
