import 'package:dio/dio.dart';

import '../domain/auth_failure.dart';

/// The request whose failure is being mapped. Some status codes mean
/// different things depending on the call.
enum AuthOperation { login, register, refresh, logout, logoutAll }

/// Converts transport and Problem Details responses into safe domain failures.
AuthFailure mapDioException(
  DioException exception, {
  required AuthOperation operation,
}) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const AuthFailure.network();
    case DioExceptionType.cancel:
      return const AuthFailure.unknown();
    case DioExceptionType.unknown:
      return const AuthFailure.network();
    case DioExceptionType.badResponse:
      break;
  }

  final response = exception.response;
  final statusCode = response?.statusCode;
  if (statusCode == null) {
    return const AuthFailure.network();
  }

  if (statusCode == 422) {
    return AuthFailure.validation(fieldErrors: _fieldErrors(response?.data));
  }

  if (statusCode == 401) {
    return switch (operation) {
      AuthOperation.login => const AuthFailure.invalidCredentials(),
      _ => const AuthFailure.sessionExpired(),
    };
  }

  if (statusCode == 403) {
    return const AuthFailure.suspended();
  }

  if (statusCode == 409 && operation == AuthOperation.register) {
    return const AuthFailure.emailInUse();
  }

  if (statusCode == 429) {
    return AuthFailure.rateLimited(retryAfter: _retryAfter(response?.headers));
  }

  if (statusCode >= 500) {
    return const AuthFailure.server();
  }

  return const AuthFailure.unknown();
}

Map<String, String> _fieldErrors(Object? body) {
  final errors = <String, String>{};
  if (body is! Map) {
    return errors;
  }

  final rawErrors = body['errors'];
  if (rawErrors is! List) {
    return errors;
  }

  for (final item in rawErrors) {
    if (item is! Map) {
      continue;
    }
    final field = item['field'];
    final message = item['message'];
    if (field is String && message is String) {
      errors[field] = message;
    }
  }
  return errors;
}

Duration _retryAfter(Headers? headers) {
  final raw = headers?.value('retry-after');
  final seconds = int.tryParse(raw ?? '');
  if (seconds != null && seconds > 0) {
    return Duration(seconds: seconds);
  }
  return const Duration(minutes: 1);
}
