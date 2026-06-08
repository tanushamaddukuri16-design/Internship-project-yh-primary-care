import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import 'models/auth_session.dart';
import 'models/auth_user.dart';

class AuthService {
  AuthService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'yh_primary_care_auth_token';

  final FlutterSecureStorage _storage;

  Future<AuthSession> login({
    required String email,
    required String password,
    required String role,
  }) async {
    await logout();

    final uri = Uri.parse('${ApiConstants.baseUrl}/auth/login');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'role': role.toUpperCase(),
      }),
    );

    final body = _decodeBody(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw Exception(body['message'] ?? 'Failed to sign in');
    }

    final session = AuthSession.fromJson(body);
    await _storage.write(key: _tokenKey, value: session.token);

    return session;
  }

  Future<AuthSession?> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      return null;
    }

    return sessionFromToken(token);
  }

  Future<AuthSession?> sessionFromToken(String token) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}/auth/me');

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      final body = _decodeBody(response.body);

      if (response.statusCode != 200 || body['success'] == false) {
        await logout();
        return null;
      }

      return AuthSession(
        token: token,
        user: AuthUser.fromJson(
          (body['user'] as Map?)?.cast<String, dynamic>() ?? {},
        ),
      );
    } catch (_) {
      await logout();
      return null;
    }
  }

  Future<void> logout() {
    return _storage.delete(key: _tokenKey);
  }

  Map<String, dynamic> _decodeBody(String body) {
    final decoded = jsonDecode(body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {};
  }
}
