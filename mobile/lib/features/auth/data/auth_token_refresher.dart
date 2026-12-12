import 'package:dio/dio.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_session_events.dart';
import 'auth_api_client.dart';
import 'auth_failure_mapper.dart';
import 'auth_token_store.dart';
import 'dto/auth_response_dto.dart';

/// Refreshes the access token once, even when several requests fail together.
///
/// The interceptor calls [refresh] for every 401. Concurrent callers share the
/// same in-flight future so a single refresh token is never redeemed twice.
class AuthTokenRefresher {
  AuthTokenRefresher({
    required AuthApiClient client,
    required AuthTokenStore tokens,
    required AuthSessionEvents events,
  }) : _client = client,
       _tokens = tokens,
       _events = events;

  final AuthApiClient _client;
  final AuthTokenStore _tokens;
  final AuthSessionEvents _events;

  Future<bool>? _inFlight;
  DioException? _lastError;

  /// The refresh failure that caused the most recent [refresh] to return
  /// `false`, when there was one. Interceptors use this to preserve the real
  /// failure instead of reporting the original 401 as an expired session.
  DioException? get lastError => _lastError;

  Future<bool> refresh() {
    final existing = _inFlight;
    if (existing != null) {
      return existing;
    }
    final future = _performRefresh();
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    });
  }

  Future<bool> _performRefresh() async {
    _lastError = null;
    final storedToken = _tokens.refreshToken;
    if (storedToken == null || storedToken.isEmpty) {
      return false;
    }

    try {
      final response = await _client.refresh(storedToken);
      final session = response.toSession();
      await _tokens.save(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      return true;
    } on DioException catch (exception) {
      _lastError = exception;
      final failure = mapDioException(
        exception,
        operation: AuthOperation.refresh,
      );
      if (failure is SessionExpiredFailure || failure is SuspendedFailure) {
        await _tokens.clear();
        _events.notifyExpired();
      }
      return false;
    }
  }
}
