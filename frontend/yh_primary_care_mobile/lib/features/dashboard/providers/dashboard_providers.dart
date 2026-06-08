import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/dashboard_service.dart';
import '../data/models/dashboard_model.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService();
});

final dashboardProvider = FutureProvider<DashboardModel>((ref) async {
  final service = ref.read(dashboardServiceProvider);
  final session = ref.watch(authControllerProvider).valueOrNull;

  if (session == null) {
    throw Exception('Sign in to view the dashboard');
  }

  return service.getDashboard(token: session.token);
});
