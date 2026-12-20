import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/notifications/data/notification_failure_mapper.dart';
import 'package:repairquote/features/notifications/domain/notification_failure.dart';

DioException _response(int statusCode, {Headers? headers}) {
  final options = RequestOptions(path: '/notifications');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: {'title': 'Error'},
      headers: headers,
    ),
  );
}

DioException _transport(DioExceptionType type) {
  return DioException(
    requestOptions: RequestOptions(path: '/notifications'),
    type: type,
  );
}

void main() {
  test('404 maps to not found', () {
    expect(
      mapNotificationDioException(_response(404)),
      const NotificationFailure.notFound(),
    );
  });

  test('429 reads Retry-After seconds and falls back to one minute', () {
    expect(
      mapNotificationDioException(
        _response(
          429,
          headers: Headers.fromMap({
            'retry-after': ['30'],
          }),
        ),
      ),
      const NotificationFailure.rateLimited(retryAfter: Duration(seconds: 30)),
    );
    expect(
      mapNotificationDioException(_response(429)),
      const NotificationFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
  });

  test('5xx maps to server and unexpected statuses map to unknown', () {
    expect(
      mapNotificationDioException(_response(500)),
      const NotificationFailure.server(),
    );
    expect(
      mapNotificationDioException(_response(418)),
      const NotificationFailure.unknown(),
    );
  });

  test('transport errors map to network or unknown safely', () {
    expect(
      mapNotificationDioException(_transport(DioExceptionType.connectionError)),
      const NotificationFailure.network(),
    );
    expect(
      mapNotificationDioException(_transport(DioExceptionType.sendTimeout)),
      const NotificationFailure.network(),
    );
    expect(
      mapNotificationDioException(_transport(DioExceptionType.badCertificate)),
      const NotificationFailure.network(),
    );
    expect(
      mapNotificationDioException(_transport(DioExceptionType.cancel)),
      const NotificationFailure.unknown(),
    );
  });
}
