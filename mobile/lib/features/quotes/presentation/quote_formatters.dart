import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/quote_models.dart';

/// Formats whole-rupee quote amounts for display.
String formatNpr(int amount) {
  return 'NPR ${NumberFormat.decimalPattern('en_US').format(amount)}';
}

String quoteStatusLabel(AppLocalizations l10n, QuoteStatus status) {
  return switch (status) {
    QuoteStatus.submitted => l10n.quoteStatusSubmitted,
    QuoteStatus.accepted => l10n.quoteStatusAccepted,
    QuoteStatus.declined => l10n.quoteStatusDeclined,
    QuoteStatus.withdrawn => l10n.quoteStatusWithdrawn,
    QuoteStatus.expired => l10n.quoteStatusExpired,
    QuoteStatus.superseded => l10n.quoteStatusSuperseded,
    QuoteStatus.closed => l10n.quoteStatusClosed,
  };
}

String partQualityLabel(AppLocalizations l10n, PartQuality quality) {
  return switch (quality) {
    PartQuality.originalServicePack => l10n.partQualityOriginalServicePack,
    PartQuality.refurbished => l10n.partQualityRefurbished,
    PartQuality.aftermarket => l10n.partQualityAftermarket,
    PartQuality.compatible => l10n.partQualityCompatible,
    PartQuality.unspecified => l10n.partQualityUnspecified,
  };
}

String quoteHistoryActorLabel(AppLocalizations l10n, QuoteHistoryActor actor) {
  return switch (actor) {
    QuoteHistoryActor.customer => l10n.quoteActorCustomer,
    QuoteHistoryActor.shop => l10n.quoteActorShop,
    QuoteHistoryActor.system => l10n.quoteActorSystem,
  };
}

String quoteEstimatedDaysLabel(
  AppLocalizations l10n, {
  required int min,
  required int max,
}) {
  if (min == max) {
    return l10n.quoteSingleDay(days: min);
  }
  return l10n.quoteDayRange(min: min, max: max);
}
