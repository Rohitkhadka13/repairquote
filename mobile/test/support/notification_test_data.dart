import 'package:repairquote/features/notifications/domain/notification_failure.dart';
import 'package:repairquote/features/notifications/domain/notification_models.dart';
import 'package:repairquote/features/notifications/domain/notification_repository.dart';

const String notificationId = '00000000-0000-0000-0000-000000000f01';
const String secondNotificationId = '00000000-0000-0000-0000-000000000f02';

AppNotification buildNotification({
  String id = notificationId,
  String type = NotificationTypes.quoteSubmitted,
  String title = 'New estimate received',
  String body = 'A shop submitted an estimate for your repair request.',
  Map<String, dynamic>? data,
  DateTime? readAt,
  DateTime? createdAt,
}) {
  return AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    data:
        data ??
        const {
          'request_id': '00000000-0000-0000-0000-000000000801',
          'quote_id': '00000000-0000-0000-0000-000000000b01',
        },
    readAt: readAt,
    createdAt: createdAt ?? DateTime.utc(2026, 2, 3, 11, 30),
  );
}

/// In-memory notification repository for cubit and widget tests.
class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository({List<AppNotification>? items})
    : items = [...?items];

  final List<AppNotification> items;

  NotificationFailure? fetchFailure;
  NotificationFailure? markReadFailure;
  NotificationFailure? markAllReadFailure;

  int fetchCalls = 0;
  int markReadCalls = 0;
  int markAllReadCalls = 0;
  int? lastLimit;
  int? lastOffset;
  String? lastMarkedId;

  int get unreadCount => items.where((item) => item.isUnread).length;

  @override
  Future<NotificationPage> fetchNotifications({
    int limit = 50,
    int offset = 0,
  }) async {
    fetchCalls += 1;
    lastLimit = limit;
    lastOffset = offset;
    if (fetchFailure != null) {
      throw fetchFailure!;
    }
    final page = items.skip(offset).take(limit).toList(growable: false);
    return NotificationPage(
      items: page,
      total: items.length,
      limit: limit,
      offset: offset,
      unreadCount: unreadCount,
    );
  }

  @override
  Future<AppNotification> markRead(String id) async {
    markReadCalls += 1;
    lastMarkedId = id;
    if (markReadFailure != null) {
      throw markReadFailure!;
    }
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw const NotificationFailure.notFound();
    }
    final existing = items[index];
    final updated = existing.isUnread
        ? existing.copyWith(readAt: DateTime.now().toUtc())
        : existing;
    items[index] = updated;
    return updated;
  }

  @override
  Future<int> markAllRead() async {
    markAllReadCalls += 1;
    if (markAllReadFailure != null) {
      throw markAllReadFailure!;
    }
    final now = DateTime.now().toUtc();
    var marked = 0;
    for (var i = 0; i < items.length; i++) {
      if (items[i].isUnread) {
        items[i] = items[i].copyWith(readAt: now);
        marked += 1;
      }
    }
    return marked;
  }
}
