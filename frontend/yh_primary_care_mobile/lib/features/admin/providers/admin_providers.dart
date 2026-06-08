import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/admin_service.dart';
import '../data/models/staff_user.dart';

final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService();
});

final staffUsersProvider = FutureProvider<List<StaffUser>>((ref) async {
  final service = ref.read(adminServiceProvider);
  final session = ref.watch(authControllerProvider).valueOrNull;

  if (session == null || !session.user.isAdmin) {
    throw Exception('Admin access required');
  }

  return service.getStaffUsers(token: session.token);
});
