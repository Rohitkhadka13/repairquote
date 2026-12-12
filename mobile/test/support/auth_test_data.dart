import 'package:repairquote/features/auth/domain/auth_repository.dart';
import 'package:repairquote/features/auth/domain/auth_session.dart';
import 'package:repairquote/features/auth/domain/auth_user.dart';

AuthUser buildUser({
  String id = '00000000-0000-0000-0000-000000000001',
  String fullName = 'Sita Sharma',
  String email = 'sita@example.com',
  String? phone = '+9779812345678',
}) {
  return AuthUser(
    id: id,
    fullName: fullName,
    email: email,
    phone: phone,
    status: 'active',
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

AuthSession buildSession({
  String accessToken = 'access-token',
  String refreshToken = 'refresh-token',
  AuthUser? user,
}) {
  return AuthSession(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresIn: 900,
    refreshExpiresIn: 2_592_000,
    user: user ?? buildUser(),
  );
}

/// In-memory repository for bloc and widget tests.
class FakeAuthRepository implements AuthRepository {
  AuthSession? session;
  Object? restoreFailure;
  Object? loginFailure;
  Object? registerFailure;
  Object? logoutFailure;
  Object? logoutAllFailure;

  int restoreCalls = 0;
  int loginCalls = 0;
  int registerCalls = 0;
  int logoutCalls = 0;
  int logoutAllCalls = 0;
  int clearLocalCalls = 0;

  String? lastLoginEmail;
  String? lastRegisteredName;
  String? lastRegisteredPhone;

  @override
  Future<AuthSession?> restoreSession() async {
    restoreCalls += 1;
    if (restoreFailure != null) {
      throw restoreFailure!;
    }
    return session;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    loginCalls += 1;
    lastLoginEmail = email;
    if (loginFailure != null) {
      throw loginFailure!;
    }
    return session ?? buildSession();
  }

  @override
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    registerCalls += 1;
    lastRegisteredName = fullName;
    lastRegisteredPhone = phone;
    if (registerFailure != null) {
      throw registerFailure!;
    }
    return session ?? buildSession();
  }

  @override
  Future<void> logout() async {
    logoutCalls += 1;
    if (logoutFailure != null) {
      throw logoutFailure!;
    }
    session = null;
  }

  @override
  Future<void> logoutAll() async {
    logoutAllCalls += 1;
    if (logoutAllFailure != null) {
      throw logoutAllFailure!;
    }
    session = null;
  }

  @override
  Future<void> clearLocalSession() async {
    clearLocalCalls += 1;
    session = null;
  }
}
