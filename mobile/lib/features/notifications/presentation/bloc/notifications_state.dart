import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notification_failure.dart';
import '../../domain/notification_models.dart';

part 'notifications_state.freezed.dart';

enum NotificationsStatus { initial, loading, ready, failure }

@freezed
abstract class NotificationsState with _$NotificationsState {
  const NotificationsState._();

  const factory NotificationsState({
    @Default(NotificationsStatus.initial) NotificationsStatus status,
    @Default(<AppNotification>[]) List<AppNotification> items,
    @Default(0) int total,
    @Default(0) int unreadCount,
    NotificationFailure? failure,
    NotificationFailure? actionFailure,
    @Default(false) bool isMarkingAll,
  }) = _NotificationsState;

  bool get isLoading =>
      status == NotificationsStatus.loading ||
      status == NotificationsStatus.initial;

  bool get isEmpty =>
      status == NotificationsStatus.ready && items.isEmpty && failure == null;

  bool get hasUnread => unreadCount > 0;

  bool get isLimited => total > items.length;
}
