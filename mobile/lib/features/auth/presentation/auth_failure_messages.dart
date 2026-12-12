import '../../../../l10n/generated/app_localizations.dart';
import '../domain/auth_failure.dart';

/// Maps typed failures to reviewed, localized user-facing messages.
String authFailureMessage(AppLocalizations l10n, AuthFailure failure) {
  return switch (failure) {
    InvalidCredentialsFailure() => l10n.authInvalidCredentials,
    EmailInUseFailure() => l10n.authEmailInUse,
    SuspendedFailure() => l10n.authSuspended,
    SessionExpiredFailure() => l10n.sessionExpiredNotice,
    RateLimitedFailure() => l10n.authRateLimited,
    ValidationFailure() => l10n.authValidationError,
    NetworkFailure() => l10n.authNetworkError,
    ServerFailure() => l10n.authServerError,
    UnknownFailure() => l10n.authUnknownError,
  };
}
