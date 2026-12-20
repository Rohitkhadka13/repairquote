import 'package:dio/dio.dart';

import '../domain/quote_failure.dart';

/// Converts transport and Problem Details responses into safe quote failures.
QuoteFailure mapQuoteDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const QuoteFailure.network();
    case DioExceptionType.cancel:
      return const QuoteFailure.unknown();
    case DioExceptionType.unknown:
      return const QuoteFailure.network();
    case DioExceptionType.badResponse:
      break;
  }

  final response = exception.response;
  final statusCode = response?.statusCode;
  if (statusCode == null) {
    return const QuoteFailure.network();
  }

  final data = response?.data;
  return switch (statusCode) {
    403 => const QuoteFailure.forbidden(),
    404 => const QuoteFailure.notFound(),
    409 =>
      _isNotAcceptable(data)
          ? const QuoteFailure.notAcceptable()
          : const QuoteFailure.conflict(),
    422 =>
      _requiresConsentPhone(data)
          ? const QuoteFailure.phoneRequiredForConsent()
          : QuoteFailure.validation(fieldErrors: _fieldErrors(data)),
    429 => QuoteFailure.rateLimited(retryAfter: _retryAfter(response?.headers)),
    >= 500 => const QuoteFailure.server(),
    _ => const QuoteFailure.unknown(),
  };
}

bool _isNotAcceptable(Object? body) {
  if (body is! Map) {
    return false;
  }
  final type = body['type'];
  return type is String &&
      (type == 'quote-not-acceptable' ||
          type.endsWith(':quote-not-acceptable'));
}

bool _requiresConsentPhone(Object? body) {
  if (body is! Map) {
    return false;
  }
  final rawErrors = body['errors'];
  if (rawErrors is! List) {
    return false;
  }
  for (final item in rawErrors) {
    if (item is! Map) {
      continue;
    }
    if (item['field'] == 'phone' && item['code'] == 'required_for_consent') {
      return true;
    }
  }
  return false;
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
