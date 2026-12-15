import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_failure.freezed.dart';

/// Safe, typed request failures for presentation.
///
/// Server Problem Details messages are never shown verbatim.
@freezed
sealed class RequestFailure with _$RequestFailure {
  const factory RequestFailure.network() = RequestNetworkFailure;

  const factory RequestFailure.rateLimited({required Duration retryAfter}) =
      RequestRateLimitedFailure;

  const factory RequestFailure.validation({
    required Map<String, String> fieldErrors,
  }) = RequestValidationFailure;

  const factory RequestFailure.conflict() = RequestConflictFailure;

  const factory RequestFailure.notFound() = RequestNotFoundFailure;

  const factory RequestFailure.imageTooLarge() = RequestImageTooLargeFailure;

  const factory RequestFailure.unsupportedImage() =
      RequestUnsupportedImageFailure;

  const factory RequestFailure.server() = RequestServerFailure;

  const factory RequestFailure.unknown() = RequestUnknownFailure;
}
