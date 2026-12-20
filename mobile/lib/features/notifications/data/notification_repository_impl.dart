import 'package:dio/dio.dart';

import '../domain/notification_failure.dart';
import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';
import 'notification_api_client.dart';
import 'notification_failure_mapper.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({required NotificationApiClient client})
    : _client = client;

  final NotificationApiClient _client;

  @override
  Future<NotificationPage> fetchNotifications({
    int limit = 50,
    int offset = 0,
  }) {
    return _guard(
      () => _client.fetchNotifications(limit: limit, offset: offset),
    );
  }

  @override
  Future<AppNotification> markRead(String id) {
    return _guard(() => _client.markRead(id));
  }

  @override
  Future<int> markAllRead() {
    return _guard(_client.markAllRead);
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw mapNotificationDioException(exception);
    } on FormatException {
      throw const NotificationFailure.server();
    }
  }
}
