import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/app/router/app_router.dart';
import 'package:repairquote/features/quotes/domain/quote_models.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';
import '../support/notification_test_data.dart';
import '../support/quote_test_data.dart';
import '../support/request_test_data.dart';
import '../support/shop_test_data.dart';

/// Sets a compact phone viewport (360x640) at the Android 200% font scale.
void useSmallPhoneAtDoubleText(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

GoRouter routerOf(WidgetTester tester) {
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome renders at 200% text scale', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    await pumpAuthApp(tester);
    await tester.pumpAndSettle();
    expect(
      find.text('Know the repair estimate before you visit the shop.'),
      findsOneWidget,
    );
  });

  testWidgets('sign-in page renders at 200% text scale', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    await pumpAuthApp(tester);
    await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Sign in'));
    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('registration page renders at 200% text scale', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    await pumpAuthApp(tester);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    expect(find.text('Create account'), findsWidgets);
  });

  testWidgets('home with a submitted request renders at 200%', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    final request = buildRequest(
      id: quoteRequestId,
      status: RepairRequestStatus.submitted,
      repairCategory: screenRepair,
      description: 'Cracked screen on the top-right corner.',
      area: quoteRequestArea,
      submittedAt: DateTime.utc(2026, 2, 3, 10),
    );
    await pumpAuthApp(
      tester,
      session: buildSession(),
      requests: FakeRequestRepository(requests: [request]),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-request-summary')), findsOneWidget);
  });

  testWidgets('notifications render at 200% text scale', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    await pumpAuthApp(
      tester,
      session: buildSession(),
      notifications: FakeNotificationRepository(
        items: [
          buildNotification(),
          buildNotification(
            id: secondNotificationId,
            title: 'New message',
            readAt: DateTime.utc(2026, 2, 3, 12),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('notifications-bell')));
    expect(find.text('Notifications'), findsWidgets);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('notifications-mark-all')),
    );
    expect(find.byKey(const ValueKey('notifications-mark-all')), findsNothing);
  });

  testWidgets('request wizard renders at 200% text scale', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    await pumpAuthApp(tester, session: buildSession());
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(const ValueKey('home-start-request-cta')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('wizard-brand-tile')));
    await tapVisible(
      tester,
      find.byKey(ValueKey('catalog-brand-option-${samsungBrand.id}')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('wizard-model-tile')));
    await tapVisible(
      tester,
      find.byKey(ValueKey('catalog-model-option-${galaxyA15.id}')),
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey('wizard-device-continue')),
    );
    expect(find.text('Step 2 of 4'), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('wizard-category-battery-replacement')),
    );
    await tester.scrollUntilVisible(
      find.text('Photos (optional)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Photos (optional)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('customer estimates list and quote detail render at 200%', (
    tester,
  ) async {
    useSmallPhoneAtDoubleText(tester);
    final request = buildRequest(
      id: quoteRequestId,
      status: RepairRequestStatus.submitted,
      repairCategory: screenRepair,
      description: 'Cracked screen on the top-right corner.',
      area: quoteRequestArea,
      submittedAt: DateTime.utc(2026, 2, 3, 10),
    );
    final quotes = FakeQuoteRepository(
      customerQuotes: [
        buildCustomerQuote(status: QuoteStatus.accepted),
        buildCustomerQuote(
          id: acceptedQuoteId,
          status: QuoteStatus.submitted,
          business: buildQuoteBusinessSummary(name: 'Thamel Mobile Fix'),
        ),
      ],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    );
    await pumpAuthApp(
      tester,
      session: buildSession(),
      requests: FakeRequestRepository(requests: [request]),
      quotes: quotes,
    );
    await tester.pumpAndSettle();

    routerOf(
      tester,
    ).go(RoutePaths.requestDetail.replaceFirst(':id', quoteRequestId));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('request-quotes-open')));
    expect(find.text('Estimates'), findsWidgets);

    routerOf(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();
    expect(find.text('Himalaya Phone Care'), findsWidgets);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -800));
    await tester.pumpAndSettle();
  });

  testWidgets('shop onboarding form renders at 200% text scale', (
    tester,
  ) async {
    useSmallPhoneAtDoubleText(tester);
    await pumpAuthApp(tester, session: buildSession());
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('home-shop-tools')));
    expect(find.byKey(const ValueKey('shop-form-submit')), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
    await tester.pumpAndSettle();
  });

  testWidgets('active shop inbox and request detail render at 200%', (
    tester,
  ) async {
    useSmallPhoneAtDoubleText(tester);
    final request = buildShopRequest();
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [request],
    );
    final quotes = FakeQuoteRepository(
      shopQuotes: [
        buildShopQuote(
          status: QuoteStatus.accepted,
          request: buildShopQuoteRequestSummary(
            status: RepairRequestStatus.accepted,
          ),
          acceptedAt: DateTime.utc(2026, 2, 4, 12),
          sharePhone: true,
          customerContact: const CustomerContact(
            fullName: 'Sita Sharma',
            phone: '9812345678',
          ),
        ),
      ],
      requestSummaries: {shopRequestId: buildShopQuoteRequestSummary()},
      histories: {
        shopQuoteId: [buildQuoteHistoryEntry(id: 'shop-history-1')],
      },
    );
    await pumpAuthApp(
      tester,
      session: buildSession(),
      shop: shop,
      quotes: quotes,
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('home-shop-tools')));
    await tapVisible(tester, find.byKey(const ValueKey('shop-open-inbox')));
    await tapVisible(
      tester,
      find.byKey(ValueKey('shop-request-card-${request.id}')),
    );
    expect(find.text('Request details'), findsWidgets);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
    await tester.pumpAndSettle();
  });

  testWidgets('shop quote form renders at 200% text scale', (tester) async {
    useSmallPhoneAtDoubleText(tester);
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [buildShopRequest()],
    );
    final quotes = FakeQuoteRepository(
      requestSummaries: {
        shopRequestId: buildShopQuoteRequestSummary(id: shopRequestId),
      },
    );
    await pumpAuthApp(
      tester,
      session: buildSession(),
      shop: shop,
      quotes: quotes,
    );
    await tester.pumpAndSettle();
    routerOf(
      tester,
    ).go(RoutePaths.shopQuoteNew.replaceFirst(':id', shopRequestId));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('shop-quote-form-request-card')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('shop-quote-form-request-card')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('shop-quote-form-submit')),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('shop-quote-form-submit')),
      findsOneWidget,
    );
  });

  testWidgets('shop estimates list and quote detail render at 200%', (
    tester,
  ) async {
    useSmallPhoneAtDoubleText(tester);
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
    );
    final quotes = FakeQuoteRepository(
      shopQuotes: [
        buildShopQuote(
          status: QuoteStatus.accepted,
          acceptedAt: DateTime.utc(2026, 2, 4, 12),
          sharePhone: true,
          customerContact: const CustomerContact(
            fullName: 'Sita Sharma',
            phone: '9812345678',
          ),
        ),
      ],
      histories: {
        shopQuoteId: [buildQuoteHistoryEntry(id: 'shop-history-1')],
      },
    );
    await pumpAuthApp(
      tester,
      session: buildSession(),
      shop: shop,
      quotes: quotes,
    );
    await tester.pumpAndSettle();
    routerOf(tester).go(RoutePaths.shopQuotes);
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(ValueKey('shop-quote-card-$shopQuoteId')),
    );
    expect(
      find.byKey(const ValueKey('shop-quote-detail-request-card')),
      findsOneWidget,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
    await tester.pumpAndSettle();
  });
}
