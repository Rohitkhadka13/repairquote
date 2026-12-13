import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/catalog/data/catalog_failure_mapper.dart';
import 'package:repairquote/features/catalog/domain/catalog_failure.dart';

DioException _responseError(
  int statusCode, {
  Map<String, List<String>>? headers,
}) {
  final requestOptions = RequestOptions(path: '/catalog/brands');
  return DioException(
    requestOptions: requestOptions,
    response: Response<dynamic>(
      requestOptions: requestOptions,
      statusCode: statusCode,
      headers: headers == null ? null : Headers.fromMap(headers),
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('429 maps to a rate-limit failure with Retry-After', () {
    final failure = mapCatalogDioException(
      _responseError(
        429,
        headers: {
          'retry-after': ['30'],
        },
      ),
    );

    expect(
      failure,
      const CatalogFailure.rateLimited(retryAfter: Duration(seconds: 30)),
    );
  });

  test('429 without a valid header falls back to one minute', () {
    final failure = mapCatalogDioException(
      _responseError(
        429,
        headers: {
          'retry-after': ['later'],
        },
      ),
    );

    expect(
      failure,
      const CatalogFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
  });

  test('5xx responses map to a server failure', () {
    expect(
      mapCatalogDioException(_responseError(503)),
      const CatalogFailure.server(),
    );
  });

  test('transport failures map to a network failure', () {
    final failure = mapCatalogDioException(
      DioException(
        requestOptions: RequestOptions(path: '/catalog/models'),
        type: DioExceptionType.connectionTimeout,
      ),
    );

    expect(failure, const CatalogFailure.network());
  });

  test('unexpected responses map to an unknown failure', () {
    expect(
      mapCatalogDioException(_responseError(422)),
      const CatalogFailure.unknown(),
    );
  });
}
