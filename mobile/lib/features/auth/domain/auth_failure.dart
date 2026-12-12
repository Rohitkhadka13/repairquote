import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_failure.freezed.dart';

/// Safe, typed authentication failures for presentation.
///
/// Messages from the server are deliberately not shown verbatim. The UI maps
/// each variant to a reviewed local string.
@freezed
sealed class AuthFailure with _$AuthFailure {
  const factory AuthFailure.invalidCredentials() = InvalidCredentialsFailure;

  const factory AuthFailure.emailInUse() = EmailInUseFailure;

  const factory AuthFailure.suspended() = SuspendedFailure;

  const factory AuthFailure.sessionExpired() = SessionExpiredFailure;

  const factory AuthFailure.rateLimited({required Duration retryAfter}) =
      RateLimitedFailure;

  const factory AuthFailure.validation({
    required Map<String, String> fieldErrors,
  }) = ValidationFailure;

  const factory AuthFailure.network() = NetworkFailure;

  const factory AuthFailure.server() = ServerFailure;

  const factory AuthFailure.unknown() = UnknownFailure;
}
