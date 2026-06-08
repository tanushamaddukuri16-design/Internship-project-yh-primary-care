import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import 'models/dashboard_model.dart';

class DashboardService {
  Future<DashboardModel> getDashboard({required String token}) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/dashboard'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load dashboard');
    }

    return DashboardModel.fromJson(jsonDecode(response.body));
  }
}
