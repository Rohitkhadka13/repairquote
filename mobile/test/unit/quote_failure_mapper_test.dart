import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/quotes/data/quote_failure_mapper.dart';
import 'package:repairquote/features/quotes/domain/quote_failure.dart';

DioException _response(int statusCode, {Object? data, Headers? headers}) {
  final options = RequestOptions(path: '/quotes/quote-id');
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

DioException _transport(DioExceptionType type) {
  return DioException(
    requestOptions: RequestOptions(path: '/quotes/quote-id'),
    type: type,
  );
}

void main() {
  test('403, 404, and generic 409 map to typed failures', () {
    expect(
      mapQuoteDioException(_response(403)),
      const QuoteFailure.forbidden(),
    );
    expect(mapQuoteDioException(_response(404)), const QuoteFailure.notFound());
    expect(mapQuoteDioException(_response(409)), const QuoteFailure.conflict());
  });

  test('409 maps a quote-not-acceptable problem URN to not acceptable', () {
    expect(
      mapQuoteDioException(
        _response(
          409,
          data: {
            'type': 'urn:repairquote:error:quote-not-acceptable',
            'title': 'Conflict',
          },
        ),
      ),
      const QuoteFailure.notAcceptable(),
    );
    expect(
      mapQuoteDioException(
        _response(409, data: {'type': 'quote-not-acceptable'}),
      ),
      const QuoteFailure.notAcceptable(),
    );
    expect(
      mapQuoteDioException(
        _response(409, data: {'type': 'urn:repairquote:error:other-conflict'}),
      ),
      const QuoteFailure.conflict(),
    );
  });

  test('422 consent phone error maps to phoneRequiredForConsent', () {
    final failure = mapQuoteDioException(
      _response(
        422,
        data: {
          'type': 'urn:repairquote:error:validation-error',
          'errors': [
            {
              'field': 'phone',
              'code': 'required_for_consent',
              'message': 'Add a phone number.',
            },
          ],
        },
      ),
    );

    expect(failure, const QuoteFailure.phoneRequiredForConsent());
  });

  test('422 extracts safe field errors keyed by field', () {
    final failure = mapQuoteDioException(
      _response(
        422,
        data: {
          'errors': [
            {
              'field': 'labour_cost_npr',
              'code': 'greater_than_equal',
              'message': 'Input should be greater than or equal to 0',
            },
            {
              'field': 'notes',
              'code': 'string_too_long',
              'message': 'String should have at most 1000 characters',
            },
            {
              'field': 'phone',
              'code': 'invalid_phone',
              'message': 'Enter a valid phone number.',
            },
            {'field': 'missing_message'},
            'not-a-map',
          ],
        },
      ),
    );

    expect(
      failure,
      const QuoteFailure.validation(
        fieldErrors: {
          'labour_cost_npr': 'Input should be greater than or equal to 0',
          'notes': 'String should have at most 1000 characters',
          'phone': 'Enter a valid phone number.',
        },
      ),
    );
  });

  test('422 without usable error entries still maps to validation', () {
    expect(
      mapQuoteDioException(_response(422, data: {'title': 'Validation'})),
      const QuoteFailure.validation(fieldErrors: {}),
    );
  });

  test('429 reads Retry-After seconds and falls back to one minute', () {
    expect(
      mapQuoteDioException(
        _response(
          429,
          headers: Headers.fromMap({
            'retry-after': ['45'],
          }),
        ),
      ),
      const QuoteFailure.rateLimited(retryAfter: Duration(seconds: 45)),
    );
    expect(
      mapQuoteDioException(
        _response(
          429,
          headers: Headers.fromMap({
            'retry-after': ['not-a-number'],
          }),
        ),
      ),
      const QuoteFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
    expect(
      mapQuoteDioException(_response(429)),
      const QuoteFailure.rateLimited(retryAfter: Duration(minutes: 1)),
    );
  });

  test('5xx maps to server and unexpected statuses map to unknown', () {
    expect(mapQuoteDioException(_response(500)), const QuoteFailure.server());
    expect(mapQuoteDioException(_response(503)), const QuoteFailure.server());
    expect(mapQuoteDioException(_response(418)), const QuoteFailure.unknown());
  });

  test('transport errors map to network or unknown safely', () {
    expect(
      mapQuoteDioException(_transport(DioExceptionType.connectionTimeout)),
      const QuoteFailure.network(),
    );
    expect(
      mapQuoteDioException(_transport(DioExceptionType.connectionError)),
      const QuoteFailure.network(),
    );
    expect(
      mapQuoteDioException(_transport(DioExceptionType.receiveTimeout)),
      const QuoteFailure.network(),
    );
    expect(
      mapQuoteDioException(_transport(DioExceptionType.unknown)),
      const QuoteFailure.network(),
    );
    expect(
      mapQuoteDioException(_transport(DioExceptionType.cancel)),
      const QuoteFailure.unknown(),
    );
  });
}
