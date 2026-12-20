import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_failure.freezed.dart';

/// Safe, typed notification failures for presentation.
@freezed
sealed class NotificationFailure with _$NotificationFailure {
  const factory NotificationFailure.network() = NotificationNetworkFailure;

  const factory NotificationFailure.rateLimited({
    required Duration retryAfter,
  }) = NotificationRateLimitedFailure;

  const factory NotificationFailure.notFound() = NotificationNotFoundFailure;

  const factory NotificationFailure.server() = NotificationServerFailure;

  const factory NotificationFailure.unknown() = NotificationUnknownFailure;
}
