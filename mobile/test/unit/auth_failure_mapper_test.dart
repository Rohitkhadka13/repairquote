import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/auth/data/auth_failure_mapper.dart';
import 'package:repairquote/features/auth/domain/auth_failure.dart';

DioException _responseError(
  int statusCode, {
  Object? data,
  Map<String, List<String>>? headers,
  String path = '/auth/login',
}) {
  final requestOptions = RequestOptions(path: path);
  return DioException(
    requestOptions: requestOptions,
    response: Response<dynamic>(
      requestOptions: requestOptions,
      statusCode: statusCode,
      data: data,
      headers: headers == null ? null : Headers.fromMap(headers),
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('401 on login is a generic invalid-credentials failure', () {
    final failure = mapDioException(
      _responseError(401, data: {'detail': 'Email or password is incorrect.'}),
      operation: AuthOperation.login,
    );

    expect(failure, const AuthFailure.invalidCredentials());
  });

  test('401 on refresh means the session expired', () {
    final failure = mapDioException(
      _responseError(401, path: '/auth/refresh'),
      operation: AuthOperation.refresh,
    );

    expect(failure, const AuthFailure.sessionExpired());
  });

  test('403 means the account is suspended', () {
    final failure = mapDioException(
      _responseError(403),
      operation: AuthOperation.login,
    );

    expect(failure, const AuthFailure.suspended());
  });

  test('409 on registration means the email is already used', () {
    final failure = mapDioException(
      _responseError(409),
      operation: AuthOperation.register,
    );

    expect(failure, const AuthFailure.emailInUse());
  });

  test('422 exposes field errors without server detail', () {
    final failure = mapDioException(
      _responseError(
        422,
        data: {
          'errors': [
            {
              'field': 'password',
              'code': 'string_too_short',
              'message': 'String should have at least 10 characters',
            },
            {'field': 'email', 'code': 'value_error', 'message': 'Invalid'},
          ],
        },
      ),
      operation: AuthOperation.register,
    );

    expect(
      failure,
      const AuthFailure.validation(
        fieldErrors: {
          'password': 'String should have at least 10 characters',
          'email': 'Invalid',
        },
      ),
    );
  });

  test('429 carries the Retry-After duration', () {
    final failure = mapDioException(
      _responseError(
        429,
        headers: {
          'retry-after': ['90'],
        },
      ),
      operation: AuthOperation.login,
    );

    expect(
      failure,
      const AuthFailure.rateLimited(retryAfter: Duration(seconds: 90)),
    );
  });

  test('429 without a valid header falls back to one minute', () {
    final failure = mapDioException(
      _responseError(
        429,
        headers: {
          'retry-after': ['later'],
        },
      ),
      operation: AuthOperation.login,
    );

    expect(
      failure,
      const AuthFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
  });

  test('5xx responses map to a server failure', () {
    final failure = mapDioException(
      _responseError(503),
      operation: AuthOperation.login,
    );

    expect(failure, const AuthFailure.server());
  });

  test('connection failures map to a network failure', () {
    final failure = mapDioException(
      DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.connectionError,
      ),
      operation: AuthOperation.login,
    );

    expect(failure, const AuthFailure.network());
  });

  test('unexpected status codes map to an unknown failure', () {
    final failure = mapDioException(
      _responseError(418),
      operation: AuthOperation.login,
    );

    expect(failure, const AuthFailure.unknown());
  });
}
