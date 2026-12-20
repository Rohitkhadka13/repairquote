import 'notification_models.dart';

/// Owner-scoped in-app notification operations.
abstract interface class NotificationRepository {
  Future<NotificationPage> fetchNotifications({int limit = 50, int offset = 0});

  Future<AppNotification> markRead(String id);

  /// Returns the number of notifications newly marked as read.
  Future<int> markAllRead();
}
