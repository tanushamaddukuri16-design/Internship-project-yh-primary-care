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
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'priorityLevel': priorityLevel,
        if (overrideReason != null && overrideReason.isNotEmpty)
          'overrideReason': overrideReason,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to update triage priority');
    }
  }
