import 'package:dio/dio.dart';

import '../domain/notification_failure.dart';

/// Converts transport and Problem Details responses into safe failures.
NotificationFailure mapNotificationDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const NotificationFailure.network();
    case DioExceptionType.cancel:
      return const NotificationFailure.unknown();
    case DioExceptionType.unknown:
      return const NotificationFailure.network();
    case DioExceptionType.badResponse:
      break;
  }

  final response = exception.response;
  final statusCode = response?.statusCode;
  if (statusCode == null) {
    return const NotificationFailure.network();
  }

  return switch (statusCode) {
    404 => const NotificationFailure.notFound(),
    429 => NotificationFailure.rateLimited(
      retryAfter: _retryAfter(response?.headers),
    ),
    >= 500 => const NotificationFailure.server(),
    _ => const NotificationFailure.unknown(),
  };
}

Duration _retryAfter(Headers? headers) {
  final raw = headers?.value('retry-after');
  final seconds = int.tryParse(raw ?? '');
  if (seconds != null && seconds > 0) {
    return Duration(seconds: seconds);
  }
  return const Duration(minutes: 1);
}
