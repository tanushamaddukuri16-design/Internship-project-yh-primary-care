import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_service.dart';
import '../data/models/auth_session.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthSession?>>((ref) {
      return AuthController(ref.read(authServiceProvider));
    });

final currentUserProvider = Provider((ref) {
  return ref.watch(authControllerProvider).valueOrNull?.user;
});

class AuthController extends StateNotifier<AsyncValue<AuthSession?>> {
  AuthController(this._authService) : super(const AsyncValue.loading()) {
    restoreSession();
  }

  final AuthService _authService;
  bool _isRefreshingUser = false;
  DateTime? _lastUserRefreshAt;

  Future<void> restoreSession() async {
    try {
      final session = await _authService.restoreSession();

      state = AsyncValue.data(session);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> login({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final session = await _authService.login(
        email: email,
        password: password,
        role: role,
      );

      state = AsyncValue.data(session);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncValue.data(null);
  }

  Future<void> refreshCurrentUser() async {
    final currentSession = state.valueOrNull;

    if (currentSession == null) {
      return;
    }

    if (_isRefreshingUser) {
      return;
    }

    final lastRefreshAt = _lastUserRefreshAt;
    final now = DateTime.now();

    if (lastRefreshAt != null &&
        now.difference(lastRefreshAt) < const Duration(minutes: 2)) {
      return;
    }

    AuthSession? refreshedSession;

    _isRefreshingUser = true;

    try {
      refreshedSession = await _authService.sessionFromToken(
        currentSession.token,
      );
      _lastUserRefreshAt = now;
    } finally {
      _isRefreshingUser = false;
    }

    if (refreshedSession == null) {
      state = const AsyncValue.data(null);
      return;
    }

    final currentUser = currentSession.user;
    final refreshedUser = refreshedSession.user;

    if (currentUser.id == refreshedUser.id &&
        currentUser.email == refreshedUser.email &&
        currentUser.fullName == refreshedUser.fullName &&
        currentUser.role == refreshedUser.role) {
      return;
    }

    state = AsyncValue.data(refreshedSession);
  }
}
