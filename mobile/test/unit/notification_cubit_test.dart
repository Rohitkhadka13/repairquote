import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/notifications/domain/notification_failure.dart';
import 'package:repairquote/features/notifications/domain/notification_models.dart';
import 'package:repairquote/features/notifications/presentation/bloc/notifications_cubit.dart';
import 'package:repairquote/features/notifications/presentation/bloc/notifications_state.dart';

import '../support/notification_test_data.dart';
import '../support/quote_test_data.dart';

void main() {
  group('NotificationsCubit', () {
    late FakeNotificationRepository repository;
    late NotificationsCubit cubit;

    setUp(() {
      repository = FakeNotificationRepository(
        items: [
          buildNotification(id: notificationId),
          buildNotification(
            id: secondNotificationId,
            type: NotificationTypes.quoteAccepted,
            title: 'Estimate accepted',
            data: const {'request_id': quoteRequestId, 'quote_id': shopQuoteId},
          ),
          buildNotification(
            id: '00000000-0000-0000-0000-000000000f03',
            type: NotificationTypes.quoteRevised,
            title: 'Estimate revised',
            readAt: DateTime.utc(2026, 2, 4, 9),
          ),
        ],
      );
      cubit = NotificationsCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('load publishes items, total, and unread count', () async {
      await cubit.load();

      expect(cubit.state.status, NotificationsStatus.ready);
      expect(cubit.state.items, hasLength(3));
      expect(cubit.state.total, 3);
      expect(cubit.state.unreadCount, 2);
      expect(cubit.state.hasUnread, isTrue);
      expect(cubit.state.isLimited, isFalse);
      expect(repository.fetchCalls, 1);
      expect(repository.lastLimit, NotificationsCubit.pageSize);
    });

    test('load failure is typed and retry clears it', () async {
      repository.fetchFailure = const NotificationFailure.network();

      await cubit.load();

      expect(cubit.state.status, NotificationsStatus.failure);
      expect(cubit.state.failure, const NotificationFailure.network());
      expect(cubit.state.items, isEmpty);

      repository.fetchFailure = null;
      await cubit.load();

      expect(cubit.state.status, NotificationsStatus.ready);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.items, hasLength(3));
    });

    test('failed refresh keeps content and surfaces failure', () async {
      await cubit.load();
      repository.fetchFailure = const NotificationFailure.server();

      await cubit.refresh();

      expect(cubit.state.status, NotificationsStatus.ready);
      expect(cubit.state.items, hasLength(3));
      expect(cubit.state.failure, const NotificationFailure.server());

      repository.fetchFailure = null;
      await cubit.refresh();

      expect(cubit.state.failure, isNull);
      expect(repository.fetchCalls, 3);
    });

    test('markRead decrements unread count only for the target', () async {
      await cubit.load();

      final ok = await cubit.markRead(notificationId);

      expect(ok, isTrue);
      expect(repository.markReadCalls, 1);
      expect(repository.lastMarkedId, notificationId);
      expect(cubit.state.unreadCount, 1);
      expect(
        cubit.state.items
            .firstWhere((item) => item.id == notificationId)
            .isUnread,
        isFalse,
      );
      expect(
        cubit.state.items
            .firstWhere((item) => item.id == secondNotificationId)
            .isUnread,
        isTrue,
      );
      expect(cubit.state.actionFailure, isNull);
    });

    test('markRead on an already read item is a no-op', () async {
      await cubit.load();
      final readId = cubit.state.items.firstWhere((item) => !item.isUnread).id;

      final ok = await cubit.markRead(readId);

      expect(ok, isTrue);
      expect(repository.markReadCalls, 0);
      expect(cubit.state.unreadCount, 2);
    });

    test('markRead on an unknown item is a no-op', () async {
      await cubit.load();

      final ok = await cubit.markRead('missing');

      expect(ok, isTrue);
      expect(repository.markReadCalls, 0);
      expect(cubit.state.unreadCount, 2);
    });

    test(
      'markRead failure keeps the item unread and exposes actionFailure',
      () async {
        repository.markReadFailure = const NotificationFailure.notFound();
        await cubit.load();

        final ok = await cubit.markRead(notificationId);

        expect(ok, isFalse);
        expect(cubit.state.actionFailure, const NotificationFailure.notFound());
        expect(cubit.state.unreadCount, 2);
        expect(
          cubit.state.items
              .firstWhere((item) => item.id == notificationId)
              .isUnread,
          isTrue,
        );

        cubit.clearActionFailure();
        expect(cubit.state.actionFailure, isNull);
      },
    );

    test('markAllRead marks every item read and zeroes the badge', () async {
      await cubit.load();

      final ok = await cubit.markAllRead();

      expect(ok, isTrue);
      expect(repository.markAllReadCalls, 1);
      expect(cubit.state.unreadCount, 0);
      expect(cubit.state.hasUnread, isFalse);
      expect(cubit.state.items.every((item) => !item.isUnread), isTrue);
      expect(cubit.state.isMarkingAll, isFalse);
    });

    test('markAllRead with nothing unread is a no-op', () async {
      final empty = NotificationsCubit(
        repository: FakeNotificationRepository(),
      );
      addTearDown(empty.close);

      final ok = await empty.markAllRead();

      expect(ok, isFalse);
      expect(empty.state.unreadCount, 0);
    });

    test(
      'markAllRead failure keeps unread state and exposes actionFailure',
      () async {
        repository.markAllReadFailure = const NotificationFailure.server();
        await cubit.load();

        final ok = await cubit.markAllRead();

        expect(ok, isFalse);
        expect(cubit.state.actionFailure, const NotificationFailure.server());
        expect(cubit.state.unreadCount, 2);
        expect(cubit.state.isMarkingAll, isFalse);
        expect(cubit.state.items.where((item) => item.isUnread), hasLength(2));
      },
    );

    test('limited state is true when total exceeds loaded items', () async {
      repository = FakeNotificationRepository(items: [buildNotification()])
        ..items.add(buildNotification(id: secondNotificationId));
      final limited = NotificationsCubit(repository: repository);
      addTearDown(limited.close);

      await limited.load();

      expect(limited.state.isLimited, isFalse);
    });

    test('clear resets content, count, and failures after sign-out', () async {
      repository.markAllReadFailure = const NotificationFailure.server();
      await cubit.load();

      cubit.clear();

      expect(cubit.state.status, NotificationsStatus.initial);
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.unreadCount, 0);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.actionFailure, isNull);
      expect(cubit.state.isMarkingAll, isFalse);
    });
  });
}
