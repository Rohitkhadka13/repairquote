import 'package:dio/dio.dart';

import '../domain/catalog_failure.dart';

/// Converts transport and Problem Details responses into safe failures.
CatalogFailure mapCatalogDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const CatalogFailure.network();
    case DioExceptionType.cancel:
      return const CatalogFailure.unknown();
    case DioExceptionType.unknown:
      return const CatalogFailure.network();
    case DioExceptionType.badResponse:
      break;
  }

  final statusCode = exception.response?.statusCode;
  if (statusCode == null) {
    return const CatalogFailure.network();
  }
  if (statusCode == 429) {
    return CatalogFailure.rateLimited(
      retryAfter: _retryAfter(exception.response?.headers),
    );
  }
  if (statusCode >= 500) {
    return const CatalogFailure.server();
  }
  return const CatalogFailure.unknown();
}

Duration _retryAfter(Headers? headers) {
  final raw = headers?.value('retry-after');
  final seconds = int.tryParse(raw ?? '');
  if (seconds != null && seconds > 0) {
    return Duration(seconds: seconds);
  }
  return const Duration(minutes: 1);
}
