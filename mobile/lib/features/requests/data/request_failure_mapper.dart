import 'package:dio/dio.dart';

import '../domain/request_failure.dart';

/// Converts transport and Problem Details responses into safe failures.
RequestFailure mapRequestDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const RequestFailure.network();
    case DioExceptionType.cancel:
      return const RequestFailure.unknown();
    case DioExceptionType.unknown:
      return const RequestFailure.network();
    case DioExceptionType.badResponse:
      break;
  }

  final response = exception.response;
  final statusCode = response?.statusCode;
  if (statusCode == null) {
    return const RequestFailure.network();
  }

  return switch (statusCode) {
    404 => const RequestFailure.notFound(),
    409 => const RequestFailure.conflict(),
    413 => const RequestFailure.imageTooLarge(),
    415 => const RequestFailure.unsupportedImage(),
    422 => RequestFailure.validation(fieldErrors: _fieldErrors(response?.data)),
    429 => RequestFailure.rateLimited(
      retryAfter: _retryAfter(response?.headers),
    ),
    >= 500 => const RequestFailure.server(),
    _ => const RequestFailure.unknown(),
  };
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
