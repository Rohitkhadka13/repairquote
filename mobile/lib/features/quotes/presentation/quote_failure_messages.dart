import '../../../l10n/generated/app_localizations.dart';
import '../domain/quote_failure.dart';

/// Maps typed quote failures to reviewed, localized messages.
///
/// Server Problem Details messages are never shown verbatim.
String quoteFailureMessage(AppLocalizations l10n, QuoteFailure failure) {
  return switch (failure) {
    QuoteNetworkFailure() => l10n.quoteNetworkError,
    QuoteRateLimitedFailure() => l10n.quoteRateLimited,
    QuoteValidationFailure() => l10n.quoteValidationError,
    QuotePhoneRequiredForConsentFailure() => l10n.quoteConsentPhoneError,
    QuoteNotAcceptableFailure() => l10n.quoteNotAcceptableError,
    QuoteForbiddenFailure() => l10n.quoteForbiddenError,
    QuoteConflictFailure() => l10n.quoteConflictError,
    QuoteNotFoundFailure() => l10n.quoteNotFoundError,
    QuoteServerFailure() => l10n.quoteServerError,
    QuoteUnknownFailure() => l10n.quoteUnknownError,
  };
}
