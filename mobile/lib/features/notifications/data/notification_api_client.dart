import 'package:dio/dio.dart';

import '../domain/notification_models.dart';
import 'dto/notification_dtos.dart';

/// Thin HTTP client for owner-scoped in-app notifications.
class NotificationApiClient {
  NotificationApiClient({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<NotificationPage> fetchNotifications({
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get<dynamic>(
      '/notifications',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final dto = NotificationListDto.fromJson(_map(response));
    return NotificationPage(
      items: dto.items.map((item) => item.toEntity()).toList(growable: false),
      total: dto.total,
      limit: dto.limit,
      offset: dto.offset,
      unreadCount: dto.unreadCount,
    );
  }

  Future<AppNotification> markRead(String id) async {
    final response = await _dio.post<dynamic>('/notifications/$id/read');
    return NotificationDto.fromJson(_map(response)).toEntity();
  }

  Future<int> markAllRead() async {
    final response = await _dio.post<dynamic>('/notifications/read-all');
    final markedRead = _map(response)['marked_read'];
    if (markedRead is! int) {
      throw const FormatException('Read-all response is missing a count.');
    }
    return markedRead;
  }

  Map<String, dynamic> _map(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Notification response is not an object.');
    }
    return Map<String, dynamic>.from(data);
  }
}
