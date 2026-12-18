import 'package:dio/dio.dart';

import '../domain/shop_failure.dart';

/// Converts transport and Problem Details responses into safe shop failures.
ShopFailure mapShopDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const ShopFailure.network();
    case DioExceptionType.cancel:
      return const ShopFailure.unknown();
    case DioExceptionType.unknown:
      return const ShopFailure.network();
    case DioExceptionType.badResponse:
      break;
  }

  final response = exception.response;
  final statusCode = response?.statusCode;
  if (statusCode == null) {
    return const ShopFailure.network();
  }

  return switch (statusCode) {
    403 => const ShopFailure.forbidden(),
    404 => const ShopFailure.notFound(),
    409 => const ShopFailure.conflict(),
    422 => ShopFailure.validation(fieldErrors: _fieldErrors(response?.data)),
    429 => ShopFailure.rateLimited(retryAfter: _retryAfter(response?.headers)),
    >= 500 => const ShopFailure.server(),
    _ => const ShopFailure.unknown(),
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
