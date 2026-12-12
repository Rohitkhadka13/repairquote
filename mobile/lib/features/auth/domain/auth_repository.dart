import 'auth_failure.dart';
import 'auth_session.dart';

/// Authentication operations available to the presentation layer.
abstract interface class AuthRepository {
  /// Restores a session from the stored refresh token.
  ///
  /// Returns `null` when no refresh token exists. Throws an [AuthFailure] when
  /// the stored token cannot be used.
  Future<AuthSession?> restoreSession();

  Future<AuthSession> login({required String email, required String password});

  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  });

  /// Revokes the current refresh-token family and clears local tokens.
  Future<void> logout();

  /// Revokes every session for the user and clears local tokens.
  Future<void> logoutAll();

  /// Clears tokens without contacting the server.
  Future<void> clearLocalSession();
}
