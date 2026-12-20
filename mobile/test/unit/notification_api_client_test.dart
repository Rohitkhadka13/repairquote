import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/notifications/data/notification_api_client.dart';
import 'package:repairquote/features/notifications/data/notification_repository_impl.dart';
import 'package:repairquote/features/notifications/domain/notification_failure.dart';
import 'package:repairquote/features/notifications/domain/notification_models.dart';

import '../support/notification_test_data.dart';
import '../support/quote_test_data.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_RecordingAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'http://localhost:8000/api/v1'))
    ..httpClientAdapter = adapter;
}

NotificationApiClient _client(_RecordingAdapter adapter) {
  return NotificationApiClient(dio: _dio(adapter));
}

NotificationRepositoryImpl _repository(_RecordingAdapter adapter) {
  return NotificationRepositoryImpl(client: _client(adapter));
}

ResponseBody _json(Object body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> _notificationJson({
  String id = notificationId,
  String type = NotificationTypes.quoteSubmitted,
  String? readAt,
}) {
  return {
    'id': id,
    'type': type,
    'title': 'New estimate received',
    'body': 'A shop submitted an estimate for your repair request.',
    'data': {
      'request_id': quoteRequestId,
      'quote_id': customerQuoteId,
      'total_cost_npr': 16000,
    },
    'read_at': readAt,
    'created_at': '2026-02-03T11:30:00Z',
  };
}

void main() {
  test('fetchNotifications sends paging and parses unread count', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json({
        'items': [_notificationJson()],
        'total': 70,
        'limit': 50,
        'offset': 0,
        'unread_count': 4,
      }),
    );
    final repository = _repository(adapter);

    final page = await repository.fetchNotifications(limit: 50, offset: 0);

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/notifications');
    expect(request.queryParameters, {'limit': 50, 'offset': 0});
    expect(page.total, 70);
    expect(page.unreadCount, 4);
    final item = page.items.single;
    expect(item.id, notificationId);
    expect(item.type, NotificationTypes.quoteSubmitted);
    expect(item.isUnread, isTrue);
    expect(item.requestId, quoteRequestId);
    expect(item.quoteId, customerQuoteId);
    expect(item.totalCostNpr, 16000);
    expect(item.isShopEvent, isFalse);
    expect(item.createdAt, DateTime.utc(2026, 2, 3, 11, 30));
  });

  test(
    'markRead posts to the owned notification and parses read state',
    () async {
      final adapter = _RecordingAdapter(
        (options) async =>
            _json(_notificationJson(readAt: '2026-02-04T08:00:00Z')),
      );
      final repository = _repository(adapter);

      final item = await repository.markRead(notificationId);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/notifications/$notificationId/read');
      expect(item.isUnread, isFalse);
      expect(item.readAt, DateTime.utc(2026, 2, 4, 8));
    },
  );

  test('markAllRead posts and returns the marked count', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json({'marked_read': 3}),
    );
    final repository = _repository(adapter);

    final marked = await repository.markAllRead();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/notifications/read-all');
    expect(marked, 3);
  });

  test('notification types classify customer and shop events', () {
    expect(
      buildNotification(type: NotificationTypes.quoteSubmitted).isShopEvent,
      isFalse,
    );
    expect(
      buildNotification(type: NotificationTypes.quoteRevised).isShopEvent,
      isFalse,
    );
    expect(
      buildNotification(type: NotificationTypes.quoteWithdrawn).isShopEvent,
      isFalse,
    );
    final customerExpiry = buildNotification(
      type: NotificationTypes.requestExpired,
      data: const {'request_id': quoteRequestId},
    );
    expect(customerExpiry.isShopEvent, isFalse);
    final shopExpiry = buildNotification(
      type: NotificationTypes.requestExpired,
      data: const {'request_id': quoteRequestId, 'quote_id': shopQuoteId},
    );
    expect(shopExpiry.isShopEvent, isTrue);
    expect(
      buildNotification(type: NotificationTypes.quoteAccepted).isShopEvent,
      isTrue,
    );
    expect(
      buildNotification(type: NotificationTypes.quoteDeclined).isShopEvent,
      isTrue,
    );
    expect(
      buildNotification(type: NotificationTypes.requestCancelled).isShopEvent,
      isTrue,
    );
  });

  test('missing notification ids and amounts parse as null', () {
    final item = buildNotification(
      data: const {'request_id': '', 'quote_id': 7, 'total_cost_npr': '16000'},
    );

    expect(item.requestId, isNull);
    expect(item.quoteId, isNull);
    expect(item.totalCostNpr, isNull);
  });

  test(
    'repository maps errors and malformed bodies to safe failures',
    () async {
      final notFound = _repository(
        _RecordingAdapter(
          (options) async => _json({'title': 'Not found'}, statusCode: 404),
        ),
      );
      await expectLater(
        notFound.markRead(notificationId),
        throwsA(isA<NotificationNotFoundFailure>()),
      );

      final rateLimited = _repository(
        _RecordingAdapter(
          (options) async =>
              _json({'title': 'Too many requests'}, statusCode: 429),
        ),
      );
      await expectLater(
        rateLimited.fetchNotifications(),
        throwsA(isA<NotificationRateLimitedFailure>()),
      );

      final malformed = _repository(
        _RecordingAdapter((options) async => _json(['not-an-object'])),
      );
      await expectLater(
        malformed.fetchNotifications(),
        throwsA(isA<NotificationServerFailure>()),
      );

      final malformedCount = _repository(
        _RecordingAdapter((options) async => _json({'marked_read': 'three'})),
      );
      await expectLater(
        malformedCount.markAllRead(),
        throwsA(isA<NotificationServerFailure>()),
      );

      final transport = _repository(
        _RecordingAdapter(
          (options) async => throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );
      await expectLater(
        transport.fetchNotifications(),
        throwsA(isA<NotificationNetworkFailure>()),
      );
    },
  );
}
