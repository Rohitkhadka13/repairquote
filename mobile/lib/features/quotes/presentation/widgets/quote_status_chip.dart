import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/quote_models.dart';
import '../quote_formatters.dart';

/// A text-and-icon estimate status chip; status is never colour-only.
class QuoteStatusChip extends StatelessWidget {
  const QuoteStatusChip({super.key, required this.status});

  final QuoteStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (status) {
      QuoteStatus.submitted => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        Icons.schedule_outlined,
      ),
      QuoteStatus.accepted => (
        colorScheme.tertiaryContainer,
        colorScheme.onTertiaryContainer,
        Icons.check_circle_outline,
      ),
      QuoteStatus.declined => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        Icons.cancel_outlined,
      ),
      QuoteStatus.withdrawn => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        Icons.undo_outlined,
      ),
      QuoteStatus.expired => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        Icons.timer_off_outlined,
      ),
      QuoteStatus.superseded => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        Icons.swap_horiz_outlined,
      ),
      QuoteStatus.closed => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        Icons.block_outlined,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 4),
          Text(
            quoteStatusLabel(l10n, status),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
