import '../../../l10n/generated/app_localizations.dart';
import '../domain/catalog_failure.dart';

/// Maps typed catalogue failures to reviewed, localized messages.
String catalogFailureMessage(AppLocalizations l10n, CatalogFailure failure) {
  return switch (failure) {
    CatalogNetworkFailure() => l10n.catalogNetworkError,
    CatalogRateLimitedFailure() => l10n.catalogRateLimited,
    CatalogServerFailure() => l10n.catalogServerError,
    CatalogUnknownFailure() => l10n.catalogUnknownError,
  };
}
