import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../domain/quote_models.dart';
import '../quote_formatters.dart';

/// A labelled estimate field row shared by detail screens.
class QuoteDetailRow extends StatelessWidget {
  const QuoteDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.valueKey,
    this.labelWidth = 116,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(value, key: valueKey, style: textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Read-only quote terms shared by the customer and shop detail screens.
class QuoteTermsCard extends StatelessWidget {
  const QuoteTermsCard({
    super.key,
    required this.labourCostNpr,
    required this.partsCostNpr,
    required this.totalCostNpr,
    required this.partQuality,
    required this.estimatedDaysMin,
    required this.estimatedDaysMax,
    required this.expiresAt,
    required this.keyPrefix,
    this.warrantyDays,
    this.warrantyText,
    this.notes,
    this.conditions,
    this.supersedesText,
    this.revisionReason,
  });

  final int labourCostNpr;
  final int partsCostNpr;
  final int totalCostNpr;
  final PartQuality partQuality;
  final int estimatedDaysMin;
  final int estimatedDaysMax;
  final DateTime expiresAt;
  final int? warrantyDays;
  final String? warrantyText;
  final String? notes;
  final String? conditions;
  final String? supersedesText;
  final String? revisionReason;

  /// Prefix for stable widget keys, e.g. `customer-quote`.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reason = revisionReason?.trim() ?? '';
    final rows = <Widget>[
      QuoteDetailRow(
        label: l10n.quoteDetailTotalLabel,
        value: formatNpr(totalCostNpr),
        valueKey: ValueKey('$keyPrefix-total'),
      ),
      QuoteDetailRow(
        label: l10n.quoteDetailLabourLabel,
        value: formatNpr(labourCostNpr),
      ),
      QuoteDetailRow(
        label: l10n.quoteDetailPartsLabel,
        value: formatNpr(partsCostNpr),
      ),
      QuoteDetailRow(
        label: l10n.quoteDetailQualityLabel,
        value: partQualityLabel(l10n, partQuality),
      ),
      QuoteDetailRow(
        label: l10n.quoteDetailDaysLabel,
        value: quoteEstimatedDaysLabel(
          l10n,
          min: estimatedDaysMin,
          max: estimatedDaysMax,
        ),
      ),
      QuoteDetailRow(
        label: l10n.quoteDetailExpiryLabel,
        value: formatRequestDateTime(expiresAt),
      ),
      QuoteDetailRow(
        label: l10n.quoteDetailWarrantyLabel,
        value: _warrantyText(l10n),
      ),
      if (supersedesText != null)
        QuoteDetailRow(
          label: l10n.quoteDetailSupersedesLabel,
          value: supersedesText!,
        ),
      if (reason.isNotEmpty)
        QuoteDetailRow(
          label: l10n.quoteDetailRevisionReasonLabel,
          value: reason,
        ),
      if (notes?.trim().isNotEmpty == true)
        QuoteDetailRow(label: l10n.quoteDetailNotesLabel, value: notes!.trim()),
      if (conditions?.trim().isNotEmpty == true)
        QuoteDetailRow(
          label: l10n.quoteDetailConditionsLabel,
          value: conditions!.trim(),
        ),
    ];

    return Card(
      key: ValueKey('$keyPrefix-terms-card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < rows.length; index++) ...[
              if (index > 0) const SizedBox(height: AppSpacing.sm),
              rows[index],
            ],
          ],
        ),
      ),
    );
  }

  String _warrantyText(AppLocalizations l10n) {
    final parts = <String>[];
    final days = warrantyDays;
    if (days != null) {
      parts.add(l10n.quoteWarrantyDays(days: days));
    }
    final text = warrantyText?.trim() ?? '';
    if (text.isNotEmpty) {
      parts.add(text);
    }
    if (parts.isEmpty) {
      return l10n.quoteWarrantyNotStated;
    }
    return parts.join(' · ');
  }
}

/// Append-only status timeline for a quote.
class QuoteHistoryTimeline extends StatelessWidget {
  const QuoteHistoryTimeline({
    super.key,
    required this.entries,
    required this.emptyLabel,
  });

  final List<QuoteHistoryEntry> entries;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (entries.isEmpty) {
      return Text(
        emptyLabel,
        key: const ValueKey('quote-history-empty'),
        style: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < entries.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
          _HistoryEntryRow(entry: entries[index]),
        ],
      ],
    );
  }
}

class _HistoryEntryRow extends StatelessWidget {
  const _HistoryEntryRow({required this.entry});

  final QuoteHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final from = entry.fromStatus;
    final transition = from == null
        ? quoteStatusLabel(l10n, entry.toStatus)
        : l10n.quoteHistoryFromTo(
            from: quoteStatusLabel(l10n, from),
            to: quoteStatusLabel(l10n, entry.toStatus),
          );
    final reason = entry.reason?.trim() ?? '';

    return Row(
      key: ValueKey('quote-history-${entry.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Icon(Icons.circle, size: 10, color: colorScheme.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transition,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${quoteHistoryActorLabel(l10n, entry.actor)} · '
                '${formatRequestDateTime(entry.createdAt)}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (reason.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(reason, style: textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
