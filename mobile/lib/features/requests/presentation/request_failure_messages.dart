import '../../../l10n/generated/app_localizations.dart';
import '../domain/request_failure.dart';

/// Maps typed request failures to reviewed, localized messages.
String requestFailureMessage(AppLocalizations l10n, RequestFailure failure) {
  return switch (failure) {
    RequestNetworkFailure() => l10n.requestNetworkError,
    RequestRateLimitedFailure() => l10n.requestRateLimited,
    RequestValidationFailure() => l10n.requestValidationError,
    RequestConflictFailure() => l10n.requestConflictError,
    RequestNotFoundFailure() => l10n.requestNotFoundError,
    RequestImageTooLargeFailure() => l10n.requestImageTooLarge,
    RequestUnsupportedImageFailure() => l10n.requestUnsupportedImage,
    RequestServerFailure() => l10n.requestServerError,
    RequestUnknownFailure() => l10n.requestUnknownError,
  };
}
