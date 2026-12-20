import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/notifications_cubit.dart';
import '../bloc/notifications_state.dart';

/// Bell action with an unread-count badge for authenticated app bars.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<NotificationsCubit>().state;
    final unread = state.unreadCount;
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          key: const ValueKey('notifications-bell'),
          tooltip: l10n.notificationsBellTooltip,
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            final cubit = context.read<NotificationsCubit>();
            if (cubit.state.status == NotificationsStatus.initial) {
              unawaited(cubit.load());
            }
            unawaited(context.push(RoutePaths.notifications));
          },
        ),
        if (unread > 0)
          Positioned(
            right: 3,
            top: 3,
            child: IgnorePointer(
              child: Container(
                key: const ValueKey('notifications-bell-badge'),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.error,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.onError,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
