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

Future<void> expectAccessibleGuidelines(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  try {
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  } finally {
    handle.dispose();
  }
}

Future<void> scrollAndExpectAccessibleGuidelines(
  WidgetTester tester, {
  int pages = 2,
}) async {
  for (var page = 0; page < pages; page++) {
    final scrollable = find.byType(Scrollable);
    if (scrollable.evaluate().isEmpty) {
      return;
    }
    await tester.drag(scrollable.first, const Offset(0, -450));
    await tester.pumpAndSettle();
    await expectAccessibleGuidelines(tester);
  }
}

void main() {
  testWidgets('welcome meets accessibility guidelines', (tester) async {
    await pumpAuthApp(tester);
    await tester.pumpAndSettle();
    await expectAccessibleGuidelines(tester);
  });

  testWidgets('sign-in page meets accessibility guidelines', (tester) async {
    await pumpAuthApp(tester);
    await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Sign in'));
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('registration page meets accessibility guidelines', (
    tester,
  ) async {
    await pumpAuthApp(tester);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('home with a submitted request meets accessibility guidelines', (
    tester,
  ) async {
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
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('notifications meet accessibility guidelines', (tester) async {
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
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('request wizard meets accessibility guidelines', (tester) async {
    await pumpAuthApp(tester, session: buildSession());
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(const ValueKey('home-start-request-cta')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('wizard-brand-tile')));
    await expectAccessibleGuidelines(tester);
    await tapVisible(
      tester,
      find.byKey(ValueKey('catalog-brand-option-${samsungBrand.id}')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('wizard-model-tile')));
    await expectAccessibleGuidelines(tester);
    await tapVisible(
      tester,
      find.byKey(ValueKey('catalog-model-option-${galaxyA15.id}')),
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey('wizard-device-continue')),
    );
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('customer estimates and quote detail meet guidelines', (
    tester,
  ) async {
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
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);

    routerOf(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('shop onboarding form meets accessibility guidelines', (
    tester,
  ) async {
    await pumpAuthApp(tester, session: buildSession());
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('home-shop-tools')));
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('active shop inbox and request detail meet guidelines', (
    tester,
  ) async {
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
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(ValueKey('shop-request-card-${request.id}')),
    );
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets('shop quote form meets accessibility guidelines', (tester) async {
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
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester, pages: 3);
  });

  testWidgets('shop estimates and quote detail meet accessibility guidelines', (
    tester,
  ) async {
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
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(ValueKey('shop-quote-card-$shopQuoteId')),
    );
    await expectAccessibleGuidelines(tester);
    await scrollAndExpectAccessibleGuidelines(tester);
  });

  testWidgets(
    'customer accept and decline sheets meet accessibility guidelines',
    (tester) async {
      final request = buildRequest(
        id: quoteRequestId,
        status: RepairRequestStatus.submitted,
        repairCategory: screenRepair,
        description: 'Cracked screen on the top-right corner.',
        area: quoteRequestArea,
        submittedAt: DateTime.utc(2026, 2, 3, 10),
      );
      final quotes = FakeQuoteRepository(
        customerQuotes: [buildCustomerQuote()],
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
      ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
      await tester.pumpAndSettle();
      await expectAccessibleGuidelines(tester);

      await tapVisible(
        tester,
        find.byKey(const ValueKey('quote-detail-accept')),
      );
      await expectAccessibleGuidelines(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('quote-accept-cancel')),
      );

      await tapVisible(
        tester,
        find.byKey(const ValueKey('quote-detail-decline')),
      );
      await expectAccessibleGuidelines(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('quote-decline-cancel')),
      );
    },
  );

  testWidgets('pending revision approve sheet meets accessibility guidelines', (
    tester,
  ) async {
    final quotes = FakeQuoteRepository(
      customerQuotes: [
        buildCustomerQuote(
          id: acceptedQuoteId,
          requestStatus: RepairRequestStatus.accepted,
          status: QuoteStatus.accepted,
          acceptedAt: DateTime.utc(2026, 2, 4, 12),
          sharePhone: true,
          contactShareConsentAt: DateTime.utc(2026, 2, 4, 12),
        ),
        buildCustomerQuote(
          id: revisionQuoteId,
          requestStatus: RepairRequestStatus.accepted,
          status: QuoteStatus.submitted,
          revisionNo: 2,
          supersedesQuote: buildSupersedesSummary(id: acceptedQuoteId),
          revisionReason: 'Screen connector damage found during inspection.',
          labourCostNpr: 5000,
          partsCostNpr: 12000,
          partQuality: PartQuality.refurbished,
          estimatedDaysMin: 2,
          estimatedDaysMax: 4,
          createdAt: DateTime.utc(2026, 2, 5, 9),
        ),
      ],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        revisionQuoteId: [
          buildQuoteHistoryEntry(
            id: 'history-3',
            actor: QuoteHistoryActor.shop,
            reason: 'Screen connector damage found during inspection.',
          ),
        ],
      },
    );
    final request = buildRequest(
      id: quoteRequestId,
      status: RepairRequestStatus.accepted,
      repairCategory: screenRepair,
      description: 'Cracked screen on the top-right corner.',
      area: quoteRequestArea,
      submittedAt: DateTime.utc(2026, 2, 3, 10),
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
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', revisionQuoteId));
    await tester.pumpAndSettle();
    await expectAccessibleGuidelines(tester);

    await tapVisible(tester, find.byKey(const ValueKey('quote-detail-accept')));
    expect(
      find.byKey(const ValueKey('quote-accept-revision-consent')),
      findsOneWidget,
    );
    await expectAccessibleGuidelines(tester);
    await tapVisible(tester, find.byKey(const ValueKey('quote-accept-cancel')));

    await tapVisible(
      tester,
      find.byKey(const ValueKey('quote-detail-decline')),
    );
    await expectAccessibleGuidelines(tester);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('quote-decline-cancel')),
    );
  });

  testWidgets(
    'shop withdraw confirmation dialog meets accessibility guidelines',
    (tester) async {
      final shop = FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      );
      final quotes = FakeQuoteRepository(
        shopQuotes: [buildShopQuote()],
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
      routerOf(
        tester,
      ).go(RoutePaths.shopQuoteDetail.replaceFirst(':id', shopQuoteId));
      await tester.pumpAndSettle();
      await expectAccessibleGuidelines(tester);

      await tapVisible(
        tester,
        find.byKey(const ValueKey('shop-quote-withdraw')),
      );
      await expectAccessibleGuidelines(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('shop-quote-withdraw-cancel')),
      );
    },
  );
}
