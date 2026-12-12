import 'package:dio/dio.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import 'auth_api_client.dart';
import 'auth_failure_mapper.dart';
import 'auth_token_store.dart';
import 'dto/auth_response_dto.dart';

/// Coordinates the auth API with secure token storage.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthApiClient client,
    required AuthTokenStore tokens,
  }) : _client = client,
       _tokens = tokens;

  final AuthApiClient _client;
  final AuthTokenStore _tokens;

  @override
  Future<AuthSession?> restoreSession() async {
    final storedToken = await _tokens.load();
    if (storedToken == null || storedToken.isEmpty) {
      return null;
    }

    try {
      return await _refreshSession(storedToken);
    } on AuthFailure catch (failure) {
      if (failure is SessionExpiredFailure || failure is SuspendedFailure) {
        await _tokens.clear();
      }
      rethrow;
    }
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.login(email: email, password: password);
      return await _persist(response.toSession());
    } on DioException catch (exception) {
      throw mapDioException(exception, operation: AuthOperation.login);
    }
  }

  @override
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final response = await _client.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
      );
      return await _persist(response.toSession());
    } on DioException catch (exception) {
      throw mapDioException(exception, operation: AuthOperation.register);
    }
  }

  @override
  Future<void> logout() async {
    final refreshToken = _tokens.refreshToken ?? await _tokens.load();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _client.logout(refreshToken);
      }
    } on DioException {
      // Local sign-out must succeed even when the server is unreachable.
      // The refresh token is cleared below, so it cannot be replayed here.
    } finally {
      await _tokens.clear();
    }
  }

  @override
  Future<void> logoutAll() async {
    try {
      await _client.logoutAll();
    } on DioException catch (exception) {
      // Do not claim every session ended unless the server confirms it. The
      // caller keeps the local session so the action can be retried.
      throw mapDioException(exception, operation: AuthOperation.logoutAll);
    }
    await _tokens.clear();
  }

  @override
  Future<void> clearLocalSession() => _tokens.clear();

  Future<AuthSession> _refreshSession(String refreshToken) async {
    try {
      final response = await _client.refresh(refreshToken);
      return await _persist(response.toSession());
    } on DioException catch (exception) {
      throw mapDioException(exception, operation: AuthOperation.refresh);
    }
  }

  Future<AuthSession> _persist(AuthSession session) async {
    await _tokens.save(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    return session;
  }
}
