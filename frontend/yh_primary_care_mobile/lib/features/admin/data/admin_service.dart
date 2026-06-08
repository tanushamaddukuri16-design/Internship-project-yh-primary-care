import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import 'models/staff_user.dart';

class AdminService {
  Future<List<StaffUser>> getStaffUsers({required String token}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/admin/users');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = _decodeBody(response.body);

    if (response.statusCode != 200 || body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to load users');
    }

    final users = (body['users'] as List?) ?? [];

    return users
        .map(
          (user) => StaffUser.fromJson((user as Map).cast<String, dynamic>()),
        )
        .toList();
  }

  Future<StaffUser> createStaffUser({
    required String token,
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/admin/users');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role.toUpperCase(),
      }),
    );

    final body = _decodeBody(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(_errorMessage(body, 'Failed to create user'));
    }

    return StaffUser.fromJson(
      ((body['user'] as Map?) ?? {}).cast<String, dynamic>(),
    );
  }

  Future<StaffUser> updateStaffUser({
    required String token,
    required String userId,
    String? fullName,
    String? email,
    String? password,
    String? role,
    bool? isActive,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/admin/users/$userId');
    final payload = <String, dynamic>{};

    if (fullName != null) {
      payload['fullName'] = fullName;
    }

    if (email != null) {
      payload['email'] = email;
    }

    if (password != null && password.isNotEmpty) {
      payload['password'] = password;
    }

    if (role != null) {
      payload['role'] = role.toUpperCase();
    }

    if (isActive != null) {
      payload['isActive'] = isActive;
    }

    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(payload),
    );

    final body = _decodeBody(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(_errorMessage(body, 'Failed to update user'));
    }

    return StaffUser.fromJson(
      ((body['user'] as Map?) ?? {}).cast<String, dynamic>(),
    );
  }

  Future<StaffUser> deactivateStaffUser({
    required String token,
    required String userId,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/admin/users/$userId');

    final response = await http.delete(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = _decodeBody(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(_errorMessage(body, 'Failed to deactivate user'));
    }

    return StaffUser.fromJson(
      ((body['user'] as Map?) ?? {}).cast<String, dynamic>(),
    );
  }

  Map<String, dynamic> _decodeBody(String body) {
    final decoded = jsonDecode(body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {};
  }

  String _errorMessage(Map<String, dynamic> body, String fallback) {
    if (body['message'] != null) {
      return body['message'].toString();
    }

    final errors = body['errors'];

    if (errors is Map && errors['fieldErrors'] is Map) {
      final fieldErrors = errors['fieldErrors'] as Map;

      for (final value in fieldErrors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
      }
    }

    return fallback;
  }
}
