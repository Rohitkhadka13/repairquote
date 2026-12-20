import '../../../l10n/generated/app_localizations.dart';
import '../domain/notification_failure.dart';

/// Maps typed notification failures to reviewed, localized messages.
String notificationFailureMessage(
  AppLocalizations l10n,
  NotificationFailure failure,
) {
  return switch (failure) {
    NotificationNetworkFailure() => l10n.notificationsNetworkError,
    NotificationRateLimitedFailure() => l10n.notificationsRateLimited,
    NotificationNotFoundFailure() => l10n.notificationsNotFoundError,
    NotificationServerFailure() => l10n.notificationsServerError,
    NotificationUnknownFailure() => l10n.notificationsUnknownError,
  };
}
