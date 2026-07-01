import 'patient.dart';

class PatientDetails {
  final Patient patient;
  final VitalSigns? latestVitals;
  final TriageAssessment? latestTriage;
  final List<VitalSigns> vitalsHistory;
  final List<TriageAssessment> triageHistory;

  PatientDetails({
    required this.patient,
    required this.latestVitals,
    required this.latestTriage,
    required this.vitalsHistory,
    required this.triageHistory,
  });

  factory PatientDetails.fromJson(Map<String, dynamic> json) {
    return PatientDetails(
      patient: Patient.fromJson(json['patient'] ?? {}),
      latestVitals: json['latestVitals'] == null
          ? null
          : VitalSigns.fromJson(json['latestVitals']),
      latestTriage: json['latestTriage'] == null
          ? null
          : TriageAssessment.fromJson(json['latestTriage']),
      vitalsHistory: ((json['vitalsHistory'] as List?) ?? [])
          .map((e) => VitalSigns.fromJson(e))
          .toList(),
      triageHistory: ((json['triageHistory'] as List?) ?? [])
          .map((e) => TriageAssessment.fromJson(e))
          .toList(),
    );
  }
}

class VitalSigns {
  final String id;
  final String patientId;
  final int? systolicBp;
  final int? diastolicBp;
  final int? heartRate;
  final double? temperature;
  final int? spo2;
  final int? respiratoryRate;
  final int? gcs;
  final String? symptoms;
  final DateTime? recordedAt;

  VitalSigns({
    required this.id,
    required this.patientId,
    required this.systolicBp,
    required this.diastolicBp,
    required this.heartRate,
    required this.temperature,
    required this.spo2,
    required this.respiratoryRate,
    required this.gcs,
    required this.symptoms,
    required this.recordedAt,
  });

  String get bloodPressure {
    if (systolicBp == null || diastolicBp == null) {
      return '--';
    }

    return '$systolicBp/$diastolicBp';
  }

  factory VitalSigns.fromJson(Map<String, dynamic> json) {
    return VitalSigns(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      systolicBp: _intValue(json['systolic_bp'] ?? json['systolicBp']),
      diastolicBp: _intValue(json['diastolic_bp'] ?? json['diastolicBp']),
      heartRate: _intValue(json['heart_rate'] ?? json['heartRate']),
      temperature: _doubleValue(json['temperature']),
      spo2: _intValue(json['spo2']),
      respiratoryRate: _intValue(
        json['respiratory_rate'] ?? json['respiratoryRate'],
      ),
      gcs: _intValue(json['gcs']),
      symptoms: json['symptoms']?.toString(),
      recordedAt: _dateTimeValue(json['recorded_at'] ?? json['recordedAt']),
    );
  }
}

class TriageAssessment {
  final String id;
  final String patientId;
  final String vitalSignId;
  final String priorityLevel;
  final int severityScore;
  final String assessmentReason;
  final DateTime? calculatedAt;
  final String? prioritySource;

  TriageAssessment({
    required this.id,
    required this.patientId,
    required this.vitalSignId,
    required this.priorityLevel,
    required this.severityScore,
    required this.assessmentReason,
    required this.calculatedAt,
    this.prioritySource,
  });

  factory TriageAssessment.fromJson(Map<String, dynamic> json) {
    return TriageAssessment(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      vitalSignId: (json['vital_sign_id'] ?? json['vitalSignId'] ?? '')
          .toString(),
      priorityLevel: (json['priority_level'] ?? json['priorityLevel'] ?? 'P4')
          .toString(),
      severityScore:
          _intValue(json['severity_score'] ?? json['severityScore']) ?? 0,
      assessmentReason:
          (json['assessment_reason'] ?? json['assessmentReason'] ?? '')
              .toString(),
      calculatedAt: _dateTimeValue(
        json['calculated_at'] ?? json['calculatedAt'],
      ),
      prioritySource: json['priority_source']?.toString(),
    );
  }
}

int? _intValue(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString());
}

double? _doubleValue(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is double) {
    return value;
  }

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value.toString());
}

DateTime? _dateTimeValue(dynamic value) {
  if (value == null) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}