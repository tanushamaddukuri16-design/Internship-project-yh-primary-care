import 'auth_user.dart';

class AuthSession {
  final String token;
  final AuthUser user;

  AuthSession({required this.token, required this.user});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: (json['token'] ?? '').toString(),
      user: AuthUser.fromJson(
        (json['user'] as Map?)?.cast<String, dynamic>() ?? {},
      ),
    );
  }

  AuthSession copyWith({String? token, AuthUser? user}) {
    return AuthSession(token: token ?? this.token, user: user ?? this.user);
  }
}
