import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_failure.freezed.dart';

/// Safe, typed catalogue failures for presentation.
///
/// Server Problem Details messages are never shown verbatim.
@freezed
sealed class CatalogFailure with _$CatalogFailure {
  const factory CatalogFailure.network() = CatalogNetworkFailure;

  const factory CatalogFailure.rateLimited({required Duration retryAfter}) =
      CatalogRateLimitedFailure;

  const factory CatalogFailure.server() = CatalogServerFailure;

  const factory CatalogFailure.unknown() = CatalogUnknownFailure;
}
