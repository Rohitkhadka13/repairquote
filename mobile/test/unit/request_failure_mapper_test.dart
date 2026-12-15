import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/requests/data/request_failure_mapper.dart';
import 'package:repairquote/features/requests/domain/request_failure.dart';

DioException _response(int statusCode, {Object? data, Headers? headers}) {
  final options = RequestOptions(path: '/repair-requests');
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
  test(
    '404 maps to not found so another owner request is indistinguishable',
    () {
      expect(
        mapRequestDioException(_response(404)),
        const RequestFailure.notFound(),
      );
    },
  );

  test('409 maps to a conflict for closed or duplicate state', () {
    expect(
      mapRequestDioException(_response(409)),
      const RequestFailure.conflict(),
    );
  });

  test('image status codes map to typed image failures', () {
    expect(
      mapRequestDioException(_response(413)),
      const RequestFailure.imageTooLarge(),
    );
    expect(
      mapRequestDioException(_response(415)),
      const RequestFailure.unsupportedImage(),
    );
  });

  test('422 extracts safe field errors', () {
    final failure = mapRequestDioException(
      _response(
        422,
        data: {
          'errors': [
            {'field': 'description', 'message': 'Too short'},
            {'field': 'area_id', 'message': 'Required'},
          ],
        },
      ),
    );

    expect(
      failure,
      const RequestFailure.validation(
        fieldErrors: {'description': 'Too short', 'area_id': 'Required'},
      ),
    );
  });

  test('429 reads Retry-After seconds and falls back to one minute', () {
    expect(
      mapRequestDioException(
        _response(
          429,
          headers: Headers.fromMap({
            'retry-after': ['45'],
          }),
        ),
      ),
      const RequestFailure.rateLimited(retryAfter: Duration(seconds: 45)),
    );
    expect(
      mapRequestDioException(_response(429)),
      const RequestFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
  });

  test('5xx maps to server and transport errors map to network', () {
    expect(
      mapRequestDioException(_response(503)),
      const RequestFailure.server(),
    );

    final options = RequestOptions(path: '/repair-requests');
    expect(
      mapRequestDioException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
      const RequestFailure.network(),
    );
  });

  test('unexpected status codes map to a generic failure', () {
    expect(
      mapRequestDioException(_response(418)),
      const RequestFailure.unknown(),
    );
  });
}
