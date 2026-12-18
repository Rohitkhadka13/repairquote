import '../../../l10n/generated/app_localizations.dart';
import '../domain/shop_failure.dart';

/// Maps typed shop failures to reviewed, localized messages.
String shopFailureMessage(AppLocalizations l10n, ShopFailure failure) {
  return switch (failure) {
    ShopNetworkFailure() => l10n.shopNetworkError,
    ShopRateLimitedFailure() => l10n.shopRateLimited,
    ShopValidationFailure() => l10n.shopValidationError,
    ShopForbiddenFailure() => l10n.shopForbiddenError,
    ShopConflictFailure() => l10n.shopConflictError,
    ShopNotFoundFailure() => l10n.shopNotFoundError,
    ShopServerFailure() => l10n.shopServerError,
    ShopUnknownFailure() => l10n.shopUnknownError,
  };
}
