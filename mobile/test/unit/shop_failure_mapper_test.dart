import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/shop/data/shop_failure_mapper.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';

DioException _response(int statusCode, {Object? data, Headers? headers}) {
  final options = RequestOptions(path: '/shop/business');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
      headers: headers,
    ),
  );
}

void main() {
  test('403 maps to a forbidden shop failure', () {
    expect(mapShopDioException(_response(403)), const ShopFailure.forbidden());
  });

  test(
    '404 maps to not found for expected onboarding and ineligible reads',
    () {
      expect(mapShopDioException(_response(404)), const ShopFailure.notFound());
    },
  );

  test('409 maps to a conflict for stale shop changes', () {
    expect(mapShopDioException(_response(409)), const ShopFailure.conflict());
  });

  test('422 extracts safe field errors', () {
    final failure = mapShopDioException(
      _response(
        422,
        data: {
          'errors': [
            {'field': 'phone', 'message': 'Enter a valid phone number.'},
            {'field': 'area_id', 'message': 'Select an active area.'},
          ],
        },
      ),
    );

    expect(
      failure,
      const ShopFailure.validation(
        fieldErrors: {
          'phone': 'Enter a valid phone number.',
          'area_id': 'Select an active area.',
        },
      ),
    );
  });

  test('429 reads Retry-After seconds and falls back to one minute', () {
    expect(
      mapShopDioException(
        _response(
          429,
          headers: Headers.fromMap({
            'retry-after': ['45'],
          }),
        ),
      ),
      const ShopFailure.rateLimited(retryAfter: Duration(seconds: 45)),
    );
    expect(
      mapShopDioException(_response(429)),
      const ShopFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
  });

  test('5xx maps to server and transport errors map to network', () {
    expect(mapShopDioException(_response(503)), const ShopFailure.server());

    final options = RequestOptions(path: '/shop/business');
    expect(
      mapShopDioException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
      const ShopFailure.network(),
    );
    expect(
      mapShopDioException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        ),
      ),
      const ShopFailure.network(),
    );
  });

  test('unexpected status codes map to a generic unknown failure', () {
    expect(mapShopDioException(_response(418)), const ShopFailure.unknown());
  });
}
