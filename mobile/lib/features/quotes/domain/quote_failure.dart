import 'package:freezed_annotation/freezed_annotation.dart';

part 'quote_failure.freezed.dart';

/// Safe, typed quote failures for presentation.
///
/// Server Problem Details messages are never shown verbatim.
@freezed
sealed class QuoteFailure with _$QuoteFailure {
  const factory QuoteFailure.network() = QuoteNetworkFailure;

  const factory QuoteFailure.rateLimited({required Duration retryAfter}) =
      QuoteRateLimitedFailure;

  const factory QuoteFailure.validation({
    required Map<String, String> fieldErrors,
  }) = QuoteValidationFailure;

  /// The customer asked to share contact details without a phone on file.
  const factory QuoteFailure.phoneRequiredForConsent() =
      QuotePhoneRequiredForConsentFailure;

  /// The quote can no longer be accepted, declined, revised, or withdrawn.
  const factory QuoteFailure.notAcceptable() = QuoteNotAcceptableFailure;

  const factory QuoteFailure.forbidden() = QuoteForbiddenFailure;

  const factory QuoteFailure.conflict() = QuoteConflictFailure;

  const factory QuoteFailure.notFound() = QuoteNotFoundFailure;

  const factory QuoteFailure.server() = QuoteServerFailure;

  const factory QuoteFailure.unknown() = QuoteUnknownFailure;
}
