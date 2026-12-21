import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../domain/notification_models.dart';
import '../bloc/notifications_cubit.dart';
import '../bloc/notifications_state.dart';
import '../notification_failure_messages.dart';

/// Signed-in notification inbox with unread badge, mark-read, and routing.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<NotificationsCubit>();
    if (cubit.state.status == NotificationsStatus.initial) {
      unawaited(cubit.load());
    } else if (cubit.state.status == NotificationsStatus.ready) {
      unawaited(cubit.refresh());
    }
  }

  String? _destinationFor(AppNotification item) {
    final quoteId = item.quoteId;
    final requestId = item.requestId;
    if (item.isShopEvent) {
      if (quoteId != null) {
        return RoutePaths.shopQuoteDetail.replaceFirst(':id', quoteId);
      }
      if (requestId != null) {
        return RoutePaths.shopRequestDetail.replaceFirst(':id', requestId);
      }
      return null;
    }
    if (quoteId != null) {
      return RoutePaths.quoteDetail.replaceFirst(':id', quoteId);
    }
    if (requestId != null) {
      return RoutePaths.requestDetail.replaceFirst(':id', requestId);
    }
    return null;
  }

  Future<void> _open(AppNotification item) async {
    final cubit = context.read<NotificationsCubit>();
    final l10n = AppLocalizations.of(context);
    if (item.isUnread) {
      final ok = await cubit.markRead(item.id);
      if (!mounted) {
        return;
      }
      if (!ok) {
        final failure = cubit.state.actionFailure;
        if (failure != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(notificationFailureMessage(l10n, failure))),
          );
          cubit.clearActionFailure();
        }
      }
    }
    final destination = _destinationFor(item);
    if (destination == null || !mounted) {
      return;
    }
    await context.push(destination);
    if (mounted) {
      await cubit.refresh();
    }
  }

  Future<void> _markAllRead() async {
    final cubit = context.read<NotificationsCubit>();
    final l10n = AppLocalizations.of(context);
    final ok = await cubit.markAllRead();
    if (!mounted || ok) {
      return;
    }
    final failure = cubit.state.actionFailure;
    if (failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notificationFailureMessage(l10n, failure))),
      );
      cubit.clearActionFailure();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<NotificationsCubit>().state;
    final cubit = context.read<NotificationsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (state.items.isNotEmpty && state.hasUnread)
            IconButton(
              key: const ValueKey('notifications-mark-all'),
              tooltip: l10n.notificationsMarkAll,
              onPressed: state.isMarkingAll
                  ? null
                  : () => unawaited(_markAllRead()),
              icon: state.isMarkingAll
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.done_all),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _body(context, l10n, state, cubit),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    NotificationsState state,
    NotificationsCubit cubit,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return Center(
        key: const ValueKey('notifications-loading'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.notificationsLoading),
          ],
        ),
      );
    }

    if (state.status == NotificationsStatus.failure && state.items.isEmpty) {
      return _NotificationsLoadError(
        message: state.failure == null
            ? l10n.notificationsUnknownError
            : notificationFailureMessage(l10n, state.failure!),
        onRetry: () => unawaited(cubit.load()),
      );
    }

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: state.items.isEmpty
          ? ListView(
              key: const ValueKey('notifications-empty'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                const SizedBox(height: AppSpacing.xxl),
                Icon(
                  Icons.notifications_none_outlined,
                  size: 44,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.notificationsEmptyTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.notificationsEmptyBody, textAlign: TextAlign.center),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                if (state.failure != null) ...[
                  _RefreshErrorBanner(
                    message: notificationFailureMessage(l10n, state.failure!),
                    onRetry: cubit.refresh,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(
                  state.unreadCount > 0
                      ? l10n.notificationsUnreadCount(count: state.unreadCount)
                      : l10n.notificationsEmptyTitle,
                  key: const ValueKey('notifications-summary'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in state.items) ...[
                  _NotificationCard(
                    item: item,
                    onTap: () => unawaited(_open(item)),
                    hasDestination: _destinationFor(item) != null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (state.isLimited)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.notificationsLimited,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
    required this.hasDestination,
  });

  final AppNotification item;
  final VoidCallback onTap;
  final bool hasDestination;

  IconData get _icon {
    return switch (item.type) {
      NotificationTypes.quoteSubmitted => Icons.request_quote_outlined,
      NotificationTypes.quoteAccepted => Icons.check_circle_outline,
      NotificationTypes.quoteDeclined => Icons.cancel_outlined,
      NotificationTypes.quoteRevised => Icons.published_with_changes_outlined,
      NotificationTypes.quoteWithdrawn => Icons.undo_outlined,
      NotificationTypes.requestCancelled => Icons.cancel_schedule_send_outlined,
      NotificationTypes.requestExpired => Icons.timer_off_outlined,
      _ => Icons.notifications_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final unread = item.isUnread;

    return Card(
      key: ValueKey('notification-card-${item.id}'),
      clipBehavior: Clip.antiAlias,
      color: unread ? colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (unread)
                Semantics(
                  label: l10n.notificationsUnreadSemantics,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 4,
                      right: AppSpacing.sm,
                    ),
                    child: Container(
                      key: ValueKey('notification-unread-${item.id}'),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(width: 16),
              Icon(
                _icon,
                size: 22,
                color: unread
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(item.body, style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      formatRequestDateTime(item.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasDestination)
                Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsLoadError extends StatelessWidget {
  const _NotificationsLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.notificationsLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('notifications-retry'),
              onPressed: onRetry,
              child: Text(l10n.notificationsRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefreshErrorBanner extends StatelessWidget {
  const _RefreshErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('notifications-error-banner'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: () => unawaited(onRetry()),
            child: Text(l10n.notificationsRetry),
          ),
        ],
      ),
    );
  }
}
