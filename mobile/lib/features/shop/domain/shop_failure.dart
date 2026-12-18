import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop_failure.freezed.dart';

/// Safe, typed shop failures for presentation.
///
/// Server Problem Details messages are never shown verbatim.
@freezed
sealed class ShopFailure with _$ShopFailure {
  const factory ShopFailure.network() = ShopNetworkFailure;

  const factory ShopFailure.rateLimited({required Duration retryAfter}) =
      ShopRateLimitedFailure;

  const factory ShopFailure.validation({
    required Map<String, String> fieldErrors,
  }) = ShopValidationFailure;

  const factory ShopFailure.forbidden() = ShopForbiddenFailure;

  const factory ShopFailure.conflict() = ShopConflictFailure;

  const factory ShopFailure.notFound() = ShopNotFoundFailure;

  const factory ShopFailure.server() = ShopServerFailure;

  const factory ShopFailure.unknown() = ShopUnknownFailure;
}
