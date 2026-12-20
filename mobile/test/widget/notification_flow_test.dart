import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/features/home/presentation/pages/home_page.dart';
import 'package:repairquote/features/notifications/domain/notification_failure.dart';
import 'package:repairquote/features/notifications/domain/notification_models.dart';
import 'package:repairquote/features/notifications/presentation/bloc/notifications_cubit.dart';
import 'package:repairquote/features/notifications/presentation/bloc/notifications_state.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';
import '../support/notification_test_data.dart';
import '../support/quote_test_data.dart';
import '../support/request_test_data.dart';
import '../support/shop_test_data.dart';

const String thirdNotificationId = '00000000-0000-0000-0000-000000000f03';

void useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<AuthAppHarness> pumpHome(
  WidgetTester tester, {
  FakeNotificationRepository? notifications,
  FakeRequestRepository? requests,
  FakeShopRepository? shop,
  FakeQuoteRepository? quotes,
}) {
  return pumpAuthApp(
    tester,
    session: buildSession(),
    notifications: notifications,
    requests: requests,
    shop: shop,
    quotes: quotes,
  );
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder badgeText(String text) {
  return find.descendant(
    of: find.byKey(const ValueKey('notifications-bell-badge')),
    matching: find.text(text),
  );
}

void expectSummary(WidgetTester tester, String text) {
  expect(
    tester
        .widget<Text>(find.byKey(const ValueKey('notifications-summary')))
        .data,
    text,
  );
}

void main() {
  testWidgets('bell badge opens the inbox and mark-all clears unread state', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          type: NotificationTypes.quoteSubmitted,
          title: 'New estimate received',
          body: 'A shop submitted an estimate for your repair request.',
          data: const {
            'request_id': quoteRequestId,
            'quote_id': customerQuoteId,
          },
        ),
        buildNotification(
          id: secondNotificationId,
          type: NotificationTypes.requestExpired,
          title: 'Request expired',
          body: 'Your repair request expired.',
          data: const {'request_id': quoteRequestId},
          readAt: DateTime.utc(2026, 2, 4, 9),
        ),
        buildNotification(
          id: thirdNotificationId,
          type: NotificationTypes.quoteRevised,
          title: 'Estimate revised',
          body: 'A shop revised its estimate for your repair request.',
          data: const {
            'request_id': quoteRequestId,
            'quote_id': customerQuoteId,
          },
        ),
      ],
    );
    final harness = await pumpHome(tester, notifications: notifications);

    expect(harness.notifications.fetchCalls, 1);
    expect(
      find.byKey(const ValueKey('notifications-bell-badge')),
      findsOneWidget,
    );
    expect(badgeText('2'), findsOneWidget);

    await tapKey(tester, 'notifications-bell');

    expect(harness.notifications.fetchCalls, 2);
    expect(
      find.byKey(const ValueKey('notification-card-$notificationId')),
      findsOneWidget,
    );
    expect(find.text('New estimate received'), findsOneWidget);
    expect(find.text('Request expired'), findsOneWidget);
    expect(find.text('Estimate revised'), findsOneWidget);
    expectSummary(tester, '2 unread');
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('notification-unread-$secondNotificationId')),
      findsNothing,
    );
    expect(
      find.byKey(ValueKey('notification-unread-$thirdNotificationId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('notifications-mark-all')),
      findsOneWidget,
    );

    await tapKey(tester, 'notifications-mark-all');

    expect(harness.notifications.markAllReadCalls, 1);
    expect(harness.notifications.markReadCalls, 0);
    expect(harness.notifications.unreadCount, 0);
    expect(find.byKey(const ValueKey('notifications-mark-all')), findsNothing);
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsNothing,
    );
    expect(
      find.byKey(ValueKey('notification-unread-$thirdNotificationId')),
      findsNothing,
    );
    expectSummary(tester, "You're all caught up");

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('notifications-bell-badge')),
      findsNothing,
    );
  });

  testWidgets('tapping an unread quote notice marks it read and opens detail', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          title: 'New estimate received',
          body: 'A shop submitted an estimate for your repair request.',
          data: const {
            'request_id': quoteRequestId,
            'quote_id': customerQuoteId,
          },
        ),
        buildNotification(
          id: secondNotificationId,
          type: NotificationTypes.requestExpired,
          title: 'Request expired',
          body: 'Your repair request expired.',
          data: const {'request_id': quoteRequestId},
          readAt: DateTime.utc(2026, 2, 4, 9),
        ),
      ],
    );
    final quotes = FakeQuoteRepository(
      customerQuotes: [buildCustomerQuote(id: customerQuoteId)],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    );
    final harness = await pumpHome(
      tester,
      notifications: notifications,
      quotes: quotes,
    );

    await tapKey(tester, 'notifications-bell');
    expect(harness.notifications.fetchCalls, 2);

    await tapKey(tester, 'notification-card-$notificationId');

    expect(harness.notifications.markReadCalls, 1);
    expect(harness.notifications.lastMarkedId, notificationId);
    expect(harness.quotes.customerQuoteCalls, 1);
    expect(harness.quotes.lastCustomerQuoteId, customerQuoteId);
    expect(harness.quotes.quoteHistoryCalls, 1);
    expect(harness.quotes.publicBusinessCalls, 1);
    expect(
      find.byKey(const ValueKey('quote-detail-business-name')),
      findsOneWidget,
    );
    expect(find.text('Himalaya Phone Care'), findsWidgets);
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsOneWidget);
    expect(notifications.items[0].isUnread, isFalse);
    expect(notifications.items[1].isUnread, isFalse);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(harness.notifications.fetchCalls, 3);
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('notifications-mark-all')), findsNothing);
    expectSummary(tester, "You're all caught up");
  });

  testWidgets('mark-read failure keeps unread state and shows a snackbar', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          type: NotificationTypes.requestExpired,
          title: 'Request expired',
          body: 'Your repair request expired.',
          data: const {},
        ),
      ],
    )..markReadFailure = const NotificationFailure.network();
    final harness = await pumpHome(tester, notifications: notifications);

    await tapKey(tester, 'notifications-bell');
    await tapKey(tester, 'notification-card-$notificationId');

    expect(harness.notifications.markReadCalls, 1);
    expect(
      find.text(
        'Could not reach RepairQuote. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('notification-card-$notificationId')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsOneWidget,
    );
    expectSummary(tester, '1 unread');
    expect(
      find.byKey(const ValueKey('notifications-mark-all')),
      findsOneWidget,
    );
    expect(notifications.items.single.isUnread, isTrue);

    notifications.markReadFailure = null;
    await tapKey(tester, 'notification-card-$notificationId');

    expect(harness.notifications.markReadCalls, 2);
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsNothing,
    );
    expectSummary(tester, "You're all caught up");
  });

  testWidgets('notifications load failure can be retried', (tester) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          data: const {
            'request_id': quoteRequestId,
            'quote_id': customerQuoteId,
          },
        ),
      ],
    )..fetchFailure = const NotificationFailure.network();
    final harness = await pumpHome(tester, notifications: notifications);

    expect(harness.notifications.fetchCalls, 1);
    expect(
      find.byKey(const ValueKey('notifications-bell-badge')),
      findsNothing,
    );

    await tapKey(tester, 'notifications-bell');

    expect(harness.notifications.fetchCalls, 1);
    expect(find.text('Notifications unavailable'), findsOneWidget);
    expect(
      find.text(
        'Could not reach RepairQuote. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('notifications-retry')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-card-$notificationId')),
      findsNothing,
    );

    notifications.fetchFailure = null;
    await tapKey(tester, 'notifications-retry');

    expect(harness.notifications.fetchCalls, 2);
    expect(
      find.byKey(const ValueKey('notification-card-$notificationId')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsOneWidget,
    );
    expect(find.text('New estimate received'), findsOneWidget);
  });

  testWidgets('refresh failure keeps notifications visible with retry banner', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [buildNotification(id: notificationId)],
    );
    final harness = await pumpHome(tester, notifications: notifications);

    expect(harness.notifications.fetchCalls, 1);
    notifications.fetchFailure = const NotificationFailure.server();

    await tapKey(tester, 'notifications-bell');

    expect(harness.notifications.fetchCalls, 2);
    expect(
      find.byKey(const ValueKey('notifications-error-banner')),
      findsOneWidget,
    );
    expect(
      find.text('RepairQuote is temporarily unavailable. Try again shortly.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('notification-card-$notificationId')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('notification-unread-$notificationId')),
      findsOneWidget,
    );
    expectSummary(tester, '1 unread');

    notifications.fetchFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(harness.notifications.fetchCalls, 3);
    expect(
      find.byKey(const ValueKey('notifications-error-banner')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('notification-card-$notificationId')),
      findsOneWidget,
    );
  });

  testWidgets('empty inbox shows the all-caught-up state', (tester) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository();
    final harness = await pumpHome(tester, notifications: notifications);

    expect(harness.notifications.fetchCalls, 1);
    expect(
      find.byKey(const ValueKey('notifications-bell-badge')),
      findsNothing,
    );

    await tapKey(tester, 'notifications-bell');

    expect(harness.notifications.fetchCalls, 2);
    expect(find.byKey(const ValueKey('notifications-empty')), findsOneWidget);
    expect(find.text("You're all caught up"), findsOneWidget);
    expect(
      find.text('Estimate updates and request notices will appear here.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('notifications-mark-all')), findsNothing);
  });

  testWidgets('shop quote notice marks read and opens the shop estimate', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          type: NotificationTypes.quoteAccepted,
          title: 'Estimate accepted',
          body: 'The customer accepted your estimate.',
          data: const {
            'quote_id': shopQuoteId,
            'request_id': shopRequestId,
            'total_cost_npr': 16000,
          },
        ),
      ],
    );
    final quotes = FakeQuoteRepository(
      shopQuotes: [buildShopQuote(id: shopQuoteId)],
      histories: {
        shopQuoteId: [buildQuoteHistoryEntry(id: 'shop-history-1')],
      },
    );
    final harness = await pumpHome(
      tester,
      notifications: notifications,
      quotes: quotes,
      shop: FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      ),
    );

    await tapKey(tester, 'notifications-bell');
    await tapKey(tester, 'notification-card-$notificationId');

    expect(harness.notifications.markReadCalls, 1);
    expect(harness.quotes.shopQuoteCalls, 1);
    expect(harness.quotes.shopQuoteHistoryCalls, 1);
    expect(harness.quotes.lastShopQuoteHistoryId, shopQuoteId);
    expect(
      find.byKey(const ValueKey('shop-quote-detail-request-card')),
      findsOneWidget,
    );
    expect(find.text('NPR 16,000'), findsOneWidget);
    expect(notifications.items.single.isUnread, isFalse);
  });

  testWidgets('shop request notice opens the privacy-safe request detail', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          type: NotificationTypes.requestCancelled,
          title: 'Request cancelled',
          body: 'The customer cancelled this repair request.',
          data: const {'request_id': shopRequestId},
        ),
      ],
    );
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [buildShopRequest(status: RepairRequestStatus.cancelled)],
    );
    final harness = await pumpHome(
      tester,
      notifications: notifications,
      shop: shop,
    );

    await tapKey(tester, 'notifications-bell');
    await tapKey(tester, 'notification-card-$notificationId');

    expect(harness.notifications.markReadCalls, 1);
    expect(harness.shop.requestCalls, 1);
    expect(
      find.byKey(const ValueKey('shop-request-privacy-note')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-request-description')),
      findsOneWidget,
    );
    expect(shop.requests.single.status, RepairRequestStatus.cancelled);
  });

  testWidgets('customer request notice opens the customer request detail', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(
          id: notificationId,
          type: NotificationTypes.requestExpired,
          title: 'Request expired',
          body: 'Your repair request expired.',
          data: const {'request_id': quoteRequestId},
        ),
      ],
    );
    final requests = FakeRequestRepository(
      requests: [
        buildRequest(
          id: quoteRequestId,
          status: RepairRequestStatus.expired,
          repairCategory: screenRepair,
          description: 'Cracked screen on the top-right corner.',
          area: quoteRequestArea,
          submittedAt: DateTime.utc(2026, 2, 3, 10),
        ),
      ],
    );
    final harness = await pumpHome(
      tester,
      notifications: notifications,
      requests: requests,
      quotes: FakeQuoteRepository(),
    );

    await tapKey(tester, 'notifications-bell');
    await tapKey(tester, 'notification-card-$notificationId');

    expect(harness.notifications.markReadCalls, 1);
    expect(harness.requests.fetchCalls, 1);
    expect(find.text('Request'), findsOneWidget);
    expect(
      find.text('Cracked screen on the top-right corner.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsNothing);
  });

  testWidgets('unread badge follows notifications across app bars', (
    tester,
  ) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [
        buildNotification(id: notificationId),
        buildNotification(
          id: secondNotificationId,
          type: NotificationTypes.quoteRevised,
          title: 'Estimate revised',
          body: 'A shop revised its estimate for your repair request.',
        ),
      ],
    );
    final requests = FakeRequestRepository(
      requests: [
        buildRequest(
          id: quoteRequestId,
          status: RepairRequestStatus.submitted,
          repairCategory: screenRepair,
          description: 'Cracked screen on the top-right corner.',
          area: quoteRequestArea,
          submittedAt: DateTime.utc(2026, 2, 3, 10),
        ),
      ],
    );
    final harness = await pumpHome(
      tester,
      notifications: notifications,
      requests: requests,
      shop: FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      ),
    );

    expect(harness.notifications.fetchCalls, 1);
    expect(badgeText('2'), findsOneWidget);

    await tapKey(tester, 'home-see-all-requests');

    expect(find.byKey(const ValueKey('requests-new')), findsOneWidget);
    expect(badgeText('2'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapKey(tester, 'home-shop-tools');

    expect(find.byKey(const ValueKey('shop-open-inbox')), findsOneWidget);
    expect(badgeText('2'), findsOneWidget);
    expect(harness.notifications.fetchCalls, 1);
  });

  testWidgets('signing out clears unread notification state', (tester) async {
    useTallViewport(tester);
    final notifications = FakeNotificationRepository(
      items: [buildNotification(id: notificationId)],
    );
    final harness = await pumpHome(tester, notifications: notifications);

    expect(badgeText('1'), findsOneWidget);
    final cubit = tester
        .element(find.byType(HomePage))
        .read<NotificationsCubit>();
    expect(cubit.state.unreadCount, 1);

    final signOut = find.widgetWithText(FilledButton, 'Sign out');
    await tester.ensureVisible(signOut);
    await tester.pumpAndSettle();
    await tester.tap(signOut);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(harness.repository.logoutCalls, 1);
    expect(cubit.state.status, NotificationsStatus.initial);
    expect(cubit.state.items, isEmpty);
    expect(cubit.state.unreadCount, 0);
    expect(
      find.byKey(const ValueKey('notifications-bell-badge')),
      findsNothing,
    );
  });
}
