/// Known notification types emitted by the API.
abstract final class NotificationTypes {
  static const String quoteSubmitted = 'quote_submitted';
  static const String quoteAccepted = 'quote_accepted';
  static const String quoteDeclined = 'quote_declined';
  static const String quoteRevised = 'quote_revised';
  static const String quoteWithdrawn = 'quote_withdrawn';
  static const String requestCancelled = 'request_cancelled';
  static const String requestExpired = 'request_expired';
}

/// One in-app notification owned by the signed-in user.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;

  /// IDs and amounts only; never customer contact or competitor details.
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isUnread => readAt == null;

  String? get requestId {
    final value = data['request_id'];
    return value is String && value.isNotEmpty ? value : null;
  }

  String? get quoteId {
    final value = data['quote_id'];
    return value is String && value.isNotEmpty ? value : null;
  }

  int? get totalCostNpr {
    final value = data['total_cost_npr'];
    return value is int ? value : null;
  }

  /// Shop-side notifications link to shop quote views; customer-side ones
  /// link to customer quote or request views.
  bool get isShopEvent {
    if (type == NotificationTypes.quoteAccepted ||
        type == NotificationTypes.quoteDeclined ||
        type == NotificationTypes.requestCancelled) {
      return true;
    }
    return type == NotificationTypes.requestExpired && quoteId != null;
  }

  AppNotification copyWith({DateTime? readAt}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      data: data,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }
}

/// One page of notifications with the current unread total.
class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
    required this.unreadCount,
  });

  final List<AppNotification> items;
  final int total;
  final int limit;
  final int offset;
  final int unreadCount;
}
