import 'dart:async';

import 'package:dio/dio.dart';

import 'auth_request_options.dart';
import 'auth_token_refresher.dart';
import 'auth_token_store.dart';

typedef AuthRetryRequest =
    Future<Response<dynamic>> Function(RequestOptions requestOptions);

/// Attaches the in-memory access token and retries one 401 after refreshing.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required AuthTokenStore tokens,
    required AuthTokenRefresher refresher,
    required AuthRetryRequest retryRequest,
  }) : _tokens = tokens,
       _refresher = refresher,
       _retryRequest = retryRequest;

  final AuthTokenStore _tokens;
  final AuthTokenRefresher _refresher;
  final AuthRetryRequest _retryRequest;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[skipAuthHeaderKey] != true) {
      final accessToken = _tokens.accessToken;
      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    unawaited(_handleError(err, handler));
  }

  Future<void> _handleError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    final shouldRefresh =
        err.response?.statusCode == 401 &&
        requestOptions.extra[skipAuthRefreshKey] != true &&
        requestOptions.extra[authRetryKey] != true &&
        _tokens.hasRefreshToken;

    if (!shouldRefresh) {
      handler.next(err);
      return;
    }

    try {
      final refreshed = await _refresher.refresh();
      if (!refreshed) {
        // Preserve the refresh failure so callers can distinguish a network or
        // server problem from a genuinely expired session.
        final refreshError = _refresher.lastError;
        handler.next(
          refreshError?.copyWith(requestOptions: requestOptions) ?? err,
        );
        return;
      }

      final accessToken = _tokens.accessToken;
      if (accessToken == null) {
        handler.next(err);
        return;
      }

      requestOptions.extra[authRetryKey] = true;
      requestOptions.headers['Authorization'] = 'Bearer $accessToken';
      final response = await _retryRequest(requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on Object catch (error) {
      handler.next(
        DioException(
          requestOptions: requestOptions,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }
}
