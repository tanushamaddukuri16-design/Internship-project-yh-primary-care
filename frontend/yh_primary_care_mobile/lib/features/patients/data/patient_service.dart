import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import 'models/patient.dart';
import 'models/patient_details.dart';
import 'models/patient_note.dart';
import 'models/triage_result.dart';

class PatientService {
  Future<List<Patient>> getPatients({
    required String token,
    int page = 1,
    int limit = 20,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients').replace(
      queryParameters: {'page': page.toString(), 'limit': limit.toString()},
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load patients');
    }

    final body = jsonDecode(response.body);

    if (body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to load patients');
    }

    final patients = (body['patients'] as List?) ?? [];

    return patients.map((e) => Patient.fromJson(e)).toList();
  }

  Future<List<Patient>> searchPatients(
    String query, {
    required String token,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/patients/search',
    ).replace(queryParameters: {'search': query});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to search patients');
    }

    final patients = (body['patients'] as List?) ?? [];

    return patients.map((e) => Patient.fromJson(e)).toList();
  }

  Future<PatientDetails> getPatientDetails(
    String id, {
    required String token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$id');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load patient details');
    }

    final body = jsonDecode(response.body);

    if (body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to load patient details');
    }

    return PatientDetails.fromJson(body);
  }

  Future<Patient> createPatient({
    required String token,
    required String firstName,
    String? lastName,
    required int age,
    required String gender,
    String? phone,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'firstName': firstName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
        'age': age,
        'gender': gender,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to create patient');
    }

    return Patient.fromJson(body['patient']);
  }

  Future<TriageResult> submitVitals({
    required String token,
    required String patientId,
    required int systolicBp,
    required int diastolicBp,
    required int heartRate,
    required double temperature,
    required int spo2,
    required int respiratoryRate,
    required int gcs,
    String? symptoms,
    // New triage fields
    String? caseType,
    String avpu = 'A',
    String? caseTypeCustom,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$patientId/vitals');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'systolicBp': systolicBp,
        'diastolicBp': diastolicBp,
        'heartRate': heartRate,
        'temperature': temperature,
        'spo2': spo2,
        'respiratoryRate': respiratoryRate,
        'gcs': gcs,
        if (symptoms != null && symptoms.isNotEmpty) 'symptoms': symptoms,
        if (caseType != null) 'caseType': caseType,
        'avpu': avpu,
        if (caseTypeCustom != null && caseTypeCustom.isNotEmpty)
          'caseTypeCustom': caseTypeCustom,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to save vitals');
    }

    return TriageResult.fromJson(body);
  }

  Future<List<PatientNote>> getPatientNotes(
    String patientId, {
    required String token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$patientId/notes');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load patient notes');
    }

    final body = jsonDecode(response.body);

    if (body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to load patient notes');
    }

    final notes = (body['notes'] as List?) ?? [];

    return notes.map((e) => PatientNote.fromJson(e)).toList();
  }

  Future<PatientNote> addPatientNote({
    required String patientId,
    required String token,
    required String note,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$patientId/notes');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'note': note}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to add note');
    }

    return PatientNote.fromJson(body['note']);
  }

  Future<Patient> updatePatientStatus({
    required String patientId,
    required String token,
    required String status,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$patientId/status');

    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to update patient status');
    }

    return Patient.fromJson(body['patient']);
  }

  Future<void> overrideTriage({
    required String token,
    required String patientId,
    required String priorityLevel,
    String? overrideReason,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/patients/$patientId/triage',
    );

    final response = await http.patch(
    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to search patients');
    }

    final patients = (body['patients'] as List?) ?? [];

    return patients.map((e) => Patient.fromJson(e)).toList();
  }

  Future<PatientDetails> getPatientDetails(
    String id, {
    required String token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$id');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load patient details');
    }

    final body = jsonDecode(response.body);

    if (body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to load patient details');
    }

    return PatientDetails.fromJson(body);
  }

  Future<Patient> createPatient({
    required String token,
    required String firstName,
    String? lastName,
    required int age,
    required String gender,
    String? phone,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'firstName': firstName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
        'age': age,
        'gender': gender,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to create patient');
    }

    return Patient.fromJson(body['patient']);
  }

  Future<TriageResult> submitVitals({
    required String token,
    required String patientId,
    required int systolicBp,
    required int diastolicBp,
    required int heartRate,
    required double temperature,
    required int spo2,
    required int respiratoryRate,
    required int gcs,
    String? symptoms,
    // New triage fields
    String? caseType,
    String avpu = 'A',
    String? caseTypeCustom,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/patients/$patientId/vitals');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'priorityLevel': priorityLevel,
        if (overrideReason != null && overrideReason.isNotEmpty)
          'overrideReason': overrideReason,
        'systolicBp': systolicBp,
        'diastolicBp': diastolicBp,
        'heartRate': heartRate,
        'temperature': temperature,
        'spo2': spo2,
        'respiratoryRate': respiratoryRate,
        'gcs': gcs,
        if (symptoms != null && symptoms.isNotEmpty) 'symptoms': symptoms,
        if (caseType != null) 'caseType': caseType,
        'avpu': avpu,
        if (caseTypeCustom != null && caseTypeCustom.isNotEmpty)
          'caseTypeCustom': caseTypeCustom,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to update triage priority');
    }
  }
}
}
