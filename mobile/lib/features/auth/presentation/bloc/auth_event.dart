sealed class AuthEvent {
  const AuthEvent();
}

final class AuthRestoreRequested extends AuthEvent {
  const AuthRestoreRequested();
}

final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

final class AuthRegistrationSubmitted extends AuthEvent {
  const AuthRegistrationSubmitted({
    required this.fullName,
    required this.email,
    required this.password,
    this.phone,
  });

  final String fullName;
  final String email;
  final String password;
  final String? phone;
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

final class AuthLogoutAllRequested extends AuthEvent {
  const AuthLogoutAllRequested();
}

/// Published by the refresh interceptor when the session can no longer be
/// renewed. The bloc translates it into an unauthenticated state.
final class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}
