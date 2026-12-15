import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/request_models.dart';

String requestStatusLabel(AppLocalizations l10n, RepairRequestStatus status) {
  return switch (status) {
    RepairRequestStatus.draft => l10n.requestsDraft,
    RepairRequestStatus.submitted => l10n.requestsSubmitted,
    RepairRequestStatus.accepted => l10n.requestsAccepted,
    RepairRequestStatus.cancelled => l10n.requestsCancelled,
    RepairRequestStatus.expired => l10n.requestsExpired,
  };
}

/// A text-and-icon status chip. Status is never conveyed by colour alone.
class RequestStatusChip extends StatelessWidget {
  const RequestStatusChip({super.key, required this.status});

  final RepairRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (status) {
      RepairRequestStatus.draft => (
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
        Icons.edit_note_outlined,
      ),
      RepairRequestStatus.submitted => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        Icons.schedule_outlined,
      ),
      RepairRequestStatus.accepted => (
        colorScheme.tertiaryContainer,
        colorScheme.onTertiaryContainer,
        Icons.check_circle_outline,
      ),
      RepairRequestStatus.cancelled => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        Icons.cancel_outlined,
      ),
      RepairRequestStatus.expired => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        Icons.timer_off_outlined,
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
            requestStatusLabel(l10n, status),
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
