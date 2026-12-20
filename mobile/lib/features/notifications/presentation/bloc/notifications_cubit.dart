import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/notification_failure.dart';
import '../../domain/notification_models.dart';
import '../../domain/notification_repository.dart';
import 'notifications_state.dart';

/// Owns the signed-in user's notification list and unread badge count.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({required NotificationRepository repository})
    : _repository = repository,
      super(const NotificationsState());

  static const int pageSize = 50;

  final NotificationRepository _repository;

  Future<void> load() => _load(keepContent: false);

  Future<void> refresh() => _load(keepContent: true);

  void clear() {
    if (!isClosed) {
      emit(const NotificationsState());
    }
  }

  Future<bool> markRead(String id) async {
    final existing = state.items.where((item) => item.id == id).firstOrNull;
    if (existing == null || !existing.isUnread) {
      return true;
    }
    try {
      final updated = await _repository.markRead(id);
      if (isClosed) {
        return false;
      }
      _replace(updated);
      return true;
    } on NotificationFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(actionFailure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(actionFailure: const NotificationFailure.unknown()),
        );
      }
      return false;
    }
  }

  Future<bool> markAllRead() async {
    if (isClosed || state.isMarkingAll || !state.hasUnread) {
      return false;
    }
    emit(state.copyWith(isMarkingAll: true, actionFailure: null));
    try {
      await _repository.markAllRead();
      if (isClosed) {
        return false;
      }
      final now = DateTime.now().toUtc();
      emit(
        state.copyWith(
          items: [
            for (final item in state.items)
              item.isUnread ? item.copyWith(readAt: now) : item,
          ],
          unreadCount: 0,
          isMarkingAll: false,
          actionFailure: null,
        ),
      );
      return true;
    } on NotificationFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isMarkingAll: false, actionFailure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isMarkingAll: false,
            actionFailure: const NotificationFailure.unknown(),
          ),
        );
      }
      return false;
    }
  }

  void clearActionFailure() {
    if (!isClosed && state.actionFailure != null) {
      emit(state.copyWith(actionFailure: null));
    }
  }

  void _replace(AppNotification updated) {
    var removedUnread = false;
    final items = [
      for (final item in state.items)
        if (item.id == updated.id)
          (() {
            if (item.isUnread && !updated.isUnread) {
              removedUnread = true;
            }
            return updated;
          })()
        else
          item,
    ];
    emit(
      state.copyWith(
        items: items,
        unreadCount: removedUnread
            ? (state.unreadCount - 1).clamp(0, state.unreadCount)
            : state.unreadCount,
        actionFailure: null,
      ),
    );
  }

  Future<void> _load({required bool keepContent}) async {
    if (isClosed || state.status == NotificationsStatus.loading) {
      return;
    }
    if (!keepContent || state.items.isEmpty) {
      emit(
        state.copyWith(
          status: NotificationsStatus.loading,
          items: const [],
          failure: null,
          actionFailure: null,
        ),
      );
    } else {
      emit(state.copyWith(failure: null, actionFailure: null));
    }
    try {
      final page = await _repository.fetchNotifications(limit: pageSize);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: NotificationsStatus.ready,
          items: page.items,
          total: page.total,
          unreadCount: page.unreadCount,
          failure: null,
        ),
      );
    } on NotificationFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.items.isEmpty
                ? NotificationsStatus.failure
                : NotificationsStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.items.isEmpty
                ? NotificationsStatus.failure
                : NotificationsStatus.ready,
            failure: const NotificationFailure.unknown(),
          ),
        );
      }
    }
  }
}
