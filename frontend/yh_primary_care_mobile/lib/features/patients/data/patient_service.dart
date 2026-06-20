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
