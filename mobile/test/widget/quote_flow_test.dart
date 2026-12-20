import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/app/router/app_router.dart';
import 'package:repairquote/features/auth/domain/auth_session.dart';
import 'package:repairquote/features/quotes/domain/quote_failure.dart';
import 'package:repairquote/features/quotes/domain/quote_models.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';
import '../support/quote_test_data.dart';
import '../support/request_test_data.dart';
import '../support/shop_test_data.dart';

void useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<AuthAppHarness> pumpHome(
  WidgetTester tester, {
  AuthSession? session,
  FakeRequestRepository? requests,
  FakeShopRepository? shop,
  FakeQuoteRepository? quotes,
}) {
  return pumpAuthApp(
    tester,
    session: session ?? buildSession(),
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

Future<void> enterKey(WidgetTester tester, String key, String value) async {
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
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

Future<void> scrollToKey(WidgetTester tester, String key) async {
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
}

Future<void> jumpToTop(WidgetTester tester) async {
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) {
    return;
  }
  final state = tester.state<ScrollableState>(scrollables.first);
  state.position.jumpTo(state.position.minScrollExtent);
  await tester.pumpAndSettle();
}

GoRouter _router(WidgetTester tester) {
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Future<void> openShop(WidgetTester tester) async {
  await tapKey(tester, 'home-shop-tools');
}

Future<AuthAppHarness> openShopRequest(
  WidgetTester tester, {
  FakeShopRepository? shop,
  FakeQuoteRepository? quotes,
}) async {
  final harness = await pumpHome(tester, shop: shop, quotes: quotes);
  await openShop(tester);
  await tapKey(tester, 'shop-open-inbox');
  await tapKey(tester, 'shop-request-card-$shopRequestId');
  return harness;
}

RepairRequest customerRequest({
  String id = quoteRequestId,
  RepairRequestStatus status = RepairRequestStatus.submitted,
}) {
  return buildRequest(
    id: id,
    status: status,
    repairCategory: screenRepair,
    description: 'Cracked screen on the top-right corner.',
    area: quoteRequestArea,
    submittedAt: DateTime.utc(2026, 2, 3, 10),
  );
}

CustomerQuote customerQuote({
  String id = customerQuoteId,
  String businessName = 'Himalaya Phone Care',
  RepairRequestStatus requestStatus = RepairRequestStatus.submitted,
  QuoteStatus status = QuoteStatus.submitted,
  int revisionNo = 1,
  QuoteSupersedesSummary? supersedesQuote,
  String? revisionReason,
  int labourCostNpr = 4500,
  int partsCostNpr = 11500,
  PartQuality partQuality = PartQuality.originalServicePack,
  int estimatedDaysMin = 1,
  int estimatedDaysMax = 3,
  DateTime? expiresAt,
  DateTime? createdAt,
  DateTime? acceptedAt,
  bool sharePhone = false,
  DateTime? contactShareConsentAt,
}) {
  return buildCustomerQuote(
    id: id,
    requestStatus: requestStatus,
    status: status,
    revisionNo: revisionNo,
    supersedesQuote: supersedesQuote,
    revisionReason: revisionReason,
    business: buildQuoteBusinessSummary(name: businessName),
    labourCostNpr: labourCostNpr,
    partsCostNpr: partsCostNpr,
    partQuality: partQuality,
    estimatedDaysMin: estimatedDaysMin,
    estimatedDaysMax: estimatedDaysMax,
    expiresAt: expiresAt,
    createdAt: createdAt,
    acceptedAt: acceptedAt,
    sharePhone: sharePhone,
    contactShareConsentAt: contactShareConsentAt,
  );
}

List<String> customerCardIds(WidgetTester tester) {
  final finder = find.byWidgetPredicate((widget) {
    final key = widget.key;
    return widget is Card &&
        key is ValueKey<String> &&
        key.value.startsWith('customer-quote-card-');
  });
  return tester
      .widgetList<Card>(finder)
      .map(
        (card) => (card.key! as ValueKey<String>).value.replaceFirst(
          'customer-quote-card-',
          '',
        ),
      )
      .toList();
}

void main() {
  testWidgets('customer request entry sorts estimates and opens shop detail', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      customerQuotes: [
        customerQuote(
          id: customerQuoteId,
          businessName: 'Himalaya Phone Care',
          labourCostNpr: 4500,
          partsCostNpr: 11500,
          estimatedDaysMin: 1,
          estimatedDaysMax: 2,
          expiresAt: DateTime.utc(2026, 2, 18, 11),
          createdAt: DateTime.utc(2026, 2, 4, 11),
        ),
        customerQuote(
          id: acceptedQuoteId,
          businessName: 'Thamel Mobile Fix',
          labourCostNpr: 4000,
          partsCostNpr: 9000,
          estimatedDaysMin: 3,
          estimatedDaysMax: 6,
          expiresAt: DateTime.utc(2026, 2, 20, 11),
          createdAt: DateTime.utc(2026, 2, 5, 11),
        ),
        customerQuote(
          id: revisionQuoteId,
          businessName: 'Patan Screen Lab',
          labourCostNpr: 3000,
          partsCostNpr: 6000,
          estimatedDaysMin: 4,
          estimatedDaysMax: 7,
          expiresAt: DateTime.utc(2026, 2, 14, 11),
          createdAt: DateTime.utc(2026, 2, 3, 11),
        ),
      ],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [
          buildQuoteHistoryEntry(
            id: 'history-1',
            toStatus: QuoteStatus.submitted,
            actor: QuoteHistoryActor.shop,
          ),
        ],
      },
    );
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.requestDetail.replaceFirst(':id', quoteRequestId));
    await tester.pumpAndSettle();

    await scrollToKey(tester, 'request-quotes-entry');
    expect(
      find.byKey(const ValueKey('request-quotes-entry-count')),
      findsOneWidget,
    );
    expect(find.text('3 estimates'), findsOneWidget);
    expect(find.text('Compare estimates'), findsOneWidget);
    expect(harness.quotes.requestQuotesCalls, 1);

    await tapKey(tester, 'request-quotes-open');

    expect(harness.quotes.requestQuotesCalls, 2);
    expect(harness.quotes.lastRequestId, quoteRequestId);
    expect(
      find.byKey(const ValueKey('request-quotes-private-note')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('request-quotes-sort-newest')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('request-quotes-sort-lowestTotal')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('request-quotes-sort-fastest')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('request-quotes-sort-soonestExpiry')),
      findsOneWidget,
    );

    // Newest: Thamel (Feb 5), Himalaya (Feb 4), Patan (Feb 3).
    expect(customerCardIds(tester), [
      acceptedQuoteId,
      customerQuoteId,
      revisionQuoteId,
    ]);
    expect(find.text('NPR 16,000'), findsOneWidget);
    expect(find.text('NPR 13,000'), findsOneWidget);
    expect(find.text('NPR 9,000'), findsOneWidget);

    await tapKey(tester, 'request-quotes-sort-lowestTotal');
    expect(customerCardIds(tester), [
      revisionQuoteId,
      acceptedQuoteId,
      customerQuoteId,
    ]);

    await tapKey(tester, 'request-quotes-sort-fastest');
    expect(customerCardIds(tester), [
      customerQuoteId,
      acceptedQuoteId,
      revisionQuoteId,
    ]);

    await tapKey(tester, 'request-quotes-sort-soonestExpiry');
    expect(customerCardIds(tester), [
      revisionQuoteId,
      customerQuoteId,
      acceptedQuoteId,
    ]);

    await tapKey(tester, 'request-quotes-sort-newest');
    await tapKey(tester, 'customer-quote-card-$customerQuoteId');

    expect(harness.quotes.customerQuoteCalls, 1);
    expect(harness.quotes.lastCustomerQuoteId, customerQuoteId);
    expect(harness.quotes.quoteHistoryCalls, 1);
    expect(harness.quotes.publicBusinessCalls, 1);
    expect(harness.quotes.lastPublicBusinessId, quoteBusinessId);

    expect(
      find.byKey(const ValueKey('quote-detail-business-name')),
      findsOneWidget,
    );
    expect(find.text('Himalaya Phone Care'), findsWidgets);
    expect(find.text('NPR 16,000'), findsOneWidget);
    expect(find.text('Original service pack'), findsOneWidget);
    expect(find.text('1–2 days'), findsOneWidget);
    expect(find.text('90-day warranty on parts. · 90 days'), findsNothing);
    expect(find.textContaining('90-day warranty on parts.'), findsWidgets);

    await scrollToKey(tester, 'quote-history-history-1');
    expect(
      find.byKey(const ValueKey('quote-history-history-1')),
      findsOneWidget,
    );
    expect(find.textContaining('Shop'), findsWidgets);

    await scrollToKey(tester, 'quote-detail-business-card');
    expect(
      find.text('Screen and battery repairs in New Baneshwor.'),
      findsOneWidget,
    );
    expect(
      find.text('New Baneshwor, Kathmandu, Thamel, Kathmandu'),
      findsOneWidget,
    );
    expect(
      find.text('Screen replacement, Battery replacement'),
      findsOneWidget,
    );
  });

  testWidgets('request quote entry retries failures', (tester) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(customerQuotes: [customerQuote()])
      ..requestQuotesFailure = const QuoteFailure.network();
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.requestDetail.replaceFirst(':id', quoteRequestId));
    await tester.pumpAndSettle();

    await scrollToKey(tester, 'request-quotes-entry');
    expect(
      find.text('Could not load your estimates right now.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('request-quotes-entry-retry')),
      findsOneWidget,
    );
    expect(harness.quotes.requestQuotesCalls, 1);

    quotes.requestQuotesFailure = null;
    await tapKey(tester, 'request-quotes-entry-retry');

    expect(harness.quotes.requestQuotesCalls, 2);
    expect(find.text('1 estimate'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('request-quotes-entry-count')),
      findsOneWidget,
    );
  });

  testWidgets('draft request hides the quotes entry and skips loading', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(customerQuotes: [customerQuote()]);
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(
        requests: [customerRequest(status: RepairRequestStatus.draft)],
      ),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.requestDetail.replaceFirst(':id', quoteRequestId));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('request-quotes-entry')), findsNothing);
    expect(find.byKey(const ValueKey('request-detail-edit')), findsOneWidget);
    expect(harness.quotes.requestQuotesCalls, 0);
  });

  testWidgets('comparison list handles failure retry and an empty result', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository()
      ..requestQuotesFailure = const QuoteFailure.network();
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.requestQuotes.replaceFirst(':id', quoteRequestId));
    await tester.pumpAndSettle();

    expect(find.text('Estimates unavailable'), findsOneWidget);
    expect(
      find.text(
        'Could not reach RepairQuote. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(harness.quotes.requestQuotesCalls, 1);

    quotes.requestQuotesFailure = null;
    await tapKey(tester, 'request-quotes-retry');

    expect(harness.quotes.requestQuotesCalls, 2);
    expect(find.text('No estimates yet'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('customer-quote-card-$customerQuoteId')),
      findsNothing,
    );
  });

  testWidgets('customer accepts an estimate with explicit phone consent', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      customerQuotes: [customerQuote()],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    );
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quote-detail-accept')), findsOneWidget);
    expect(find.byKey(const ValueKey('quote-detail-decline')), findsOneWidget);

    await tapKey(tester, 'quote-detail-accept');

    expect(find.text('Accept this estimate?'), findsOneWidget);
    expect(
      find.text(
        'The shop will be selected for this request. Other open estimates will close.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quote-accept-share-phone')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quote-accept-no-phone-note')),
      findsNothing,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const ValueKey('quote-accept-share-phone')),
          )
          .value,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('quote-accept-share-phone')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const ValueKey('quote-accept-share-phone')),
          )
          .value,
      isTrue,
    );

    await tapKey(tester, 'quote-accept-confirm');

    expect(harness.quotes.acceptCalls, 1);
    expect(harness.quotes.lastAcceptQuoteId, customerQuoteId);
    expect(harness.quotes.lastSharePhone, isTrue);
    expect(harness.quotes.quoteHistoryCalls, 2);
    expect(find.text('Estimate accepted'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('quote-accept-share-phone')),
      findsNothing,
    );

    await jumpToTop(tester);
    expect(
      find.byKey(const ValueKey('quote-detail-accepted-note')),
      findsOneWidget,
    );
    expect(
      find.textContaining('You shared your phone number with this shop.'),
      findsOneWidget,
    );
    expect(find.textContaining('Phone sharing consented'), findsOneWidget);
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsNothing);
    expect(find.byKey(const ValueKey('quote-detail-decline')), findsNothing);
    final accepted = harness.quotes.customerQuotes.single;
    expect(accepted.status, QuoteStatus.accepted);
    expect(accepted.requestStatus, RepairRequestStatus.accepted);
    expect(accepted.sharePhone, isTrue);
    expect(accepted.contactShareConsentAt, isNotNull);
  });

  testWidgets('accept without account phone disables sharing and still accepts', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      customerQuotes: [customerQuote()],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    );
    final harness = await pumpHome(
      tester,
      session: buildSession(user: buildUser(phone: null)),
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();

    await tapKey(tester, 'quote-detail-accept');

    expect(
      find.byKey(const ValueKey('quote-accept-no-phone-note')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Add a phone number to your account to share it with the shop. You can still accept without sharing.',
      ),
      findsOneWidget,
    );
    final checkbox = tester.widget<CheckboxListTile>(
      find.byKey(const ValueKey('quote-accept-share-phone')),
    );
    expect(checkbox.value, isFalse);
    expect(checkbox.onChanged, isNull);

    await tapKey(tester, 'quote-accept-confirm');

    expect(harness.quotes.acceptCalls, 1);
    expect(harness.quotes.lastSharePhone, isFalse);
    await jumpToTop(tester);
    expect(
      find.textContaining(
        'You chose not to share your phone number with this shop.',
      ),
      findsOneWidget,
    );
    final accepted = harness.quotes.customerQuotes.single;
    expect(accepted.status, QuoteStatus.accepted);
    expect(accepted.sharePhone, isFalse);
    expect(accepted.contactShareConsentAt, isNull);
  });

  testWidgets('server consent failure stays inside the accept sheet', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      customerQuotes: [customerQuote()],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    )..acceptFailure = const QuoteFailure.phoneRequiredForConsent();
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();

    await tapKey(tester, 'quote-detail-accept');
    await tapKey(tester, 'quote-accept-confirm');

    expect(harness.quotes.acceptCalls, 1);
    expect(find.byKey(const ValueKey('quote-accept-confirm')), findsOneWidget);
    expect(find.byKey(const ValueKey('quote-accept-error')), findsOneWidget);
    expect(
      find.text(
        'Add a phone number to your account before sharing it, or accept without sharing.',
      ),
      findsOneWidget,
    );
    expect(harness.quotes.customerQuotes.single.status, QuoteStatus.submitted);

    await tapKey(tester, 'quote-accept-cancel');
    expect(find.byKey(const ValueKey('quote-accept-confirm')), findsNothing);
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsOneWidget);
  });

  testWidgets('customer declines an estimate with an optional reason', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      customerQuotes: [customerQuote()],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    );
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();

    await tapKey(tester, 'quote-detail-decline');

    expect(find.text('Decline this estimate?'), findsOneWidget);
    expect(
      find.text(
        'The shop will be notified that you declined. Your request stays open for other estimates.',
      ),
      findsOneWidget,
    );
    await enterKey(tester, 'quote-decline-reason', '  Too expensive  ');
    await tapKey(tester, 'quote-decline-confirm');

    expect(harness.quotes.declineCalls, 1);
    expect(harness.quotes.lastDeclineQuoteId, customerQuoteId);
    expect(harness.quotes.lastDeclineReason, 'Too expensive');
    expect(harness.quotes.quoteHistoryCalls, 2);
    expect(find.text('Estimate declined'), findsOneWidget);

    await jumpToTop(tester);
    expect(
      find.byKey(const ValueKey('quote-detail-declined-note')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsNothing);
    expect(find.byKey(const ValueKey('quote-detail-decline')), findsNothing);
    expect(harness.quotes.customerQuotes.single.status, QuoteStatus.declined);
  });

  testWidgets('decline failure shows a field-safe error and keeps the quote', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      customerQuotes: [customerQuote()],
      businesses: {quoteBusinessId: buildPublicBusinessProfile()},
      histories: {
        customerQuoteId: [buildQuoteHistoryEntry(id: 'history-1')],
      },
    )..declineFailure = const QuoteFailure.notAcceptable();
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [customerRequest()]),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId));
    await tester.pumpAndSettle();

    await tapKey(tester, 'quote-detail-decline');
    await tapKey(tester, 'quote-decline-confirm');

    expect(harness.quotes.declineCalls, 1);
    expect(find.byKey(const ValueKey('quote-decline-error')), findsOneWidget);
    expect(
      find.text(
        'This estimate can no longer be changed. Refresh to see the current state.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('quote-decline-confirm')), findsOneWidget);
    expect(harness.quotes.customerQuotes.single.status, QuoteStatus.submitted);

    await tapKey(tester, 'quote-decline-cancel');
    expect(find.byKey(const ValueKey('quote-decline-confirm')), findsNothing);
    expect(find.byKey(const ValueKey('quote-detail-decline')), findsOneWidget);
  });

  FakeQuoteRepository acceptedRevisionRepository() {
    return FakeQuoteRepository(
      customerQuotes: [
        customerQuote(
          id: acceptedQuoteId,
          requestStatus: RepairRequestStatus.accepted,
          status: QuoteStatus.accepted,
          acceptedAt: DateTime.utc(2026, 2, 4, 12),
          createdAt: DateTime.utc(2026, 2, 3, 9),
          sharePhone: true,
          contactShareConsentAt: DateTime.utc(2026, 2, 4, 12),
        ),
        customerQuote(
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
        acceptedQuoteId: [
          buildQuoteHistoryEntry(id: 'history-1'),
          buildQuoteHistoryEntry(
            id: 'history-2',
            fromStatus: QuoteStatus.submitted,
            toStatus: QuoteStatus.accepted,
            actor: QuoteHistoryActor.customer,
          ),
        ],
        revisionQuoteId: [
          buildQuoteHistoryEntry(
            id: 'history-3',
            actor: QuoteHistoryActor.shop,
            reason: 'Screen connector damage found during inspection.',
          ),
        ],
      },
    );
  }

  testWidgets('pending revision is badged, requires approval, and keeps consent', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = acceptedRevisionRepository();
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(
        requests: [customerRequest(status: RepairRequestStatus.accepted)],
      ),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.requestDetail.replaceFirst(':id', quoteRequestId));
    await tester.pumpAndSettle();

    await scrollToKey(tester, 'request-quotes-entry');
    expect(find.text('2 estimates'), findsOneWidget);
    expect(
      find.text('A revised estimate is awaiting your approval.'),
      findsOneWidget,
    );
    expect(find.text('View accepted estimate'), findsOneWidget);

    await tapKey(tester, 'request-quotes-open');

    expect(
      find.byKey(const ValueKey('customer-quote-pending-$revisionQuoteId')),
      findsOneWidget,
    );
    expect(find.text('Revision 2 awaiting your approval'), findsOneWidget);
    expect(find.text('Revision of estimate #1 (NPR 16,000)'), findsOneWidget);

    await tapKey(tester, 'customer-quote-card-$revisionQuoteId');

    expect(
      find.byKey(const ValueKey('quote-detail-pending-revision-note')),
      findsOneWidget,
    );
    expect(find.text('Approve revision'), findsOneWidget);
    expect(find.text('Decline revision'), findsOneWidget);
    expect(
      find.text('Screen connector damage found during inspection.'),
      findsWidgets,
    );
    expect(find.text('NPR 17,000'), findsOneWidget);
    expect(find.text('Refurbished'), findsOneWidget);
    expect(find.text('2–4 days'), findsOneWidget);

    await tapKey(tester, 'quote-detail-accept');

    expect(find.text('Approve this revision?'), findsOneWidget);
    expect(
      find.text(
        'The revised estimate replaces your current accepted estimate. Contact sharing consent carries over.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quote-accept-revision-consent')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Your contact sharing choice from the accepted estimate carries over to this revision.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quote-accept-share-phone')),
      findsNothing,
    );
    expect(find.text('Approve'), findsOneWidget);

    await tapKey(tester, 'quote-accept-confirm');

    expect(harness.quotes.acceptCalls, 1);
    expect(harness.quotes.lastAcceptQuoteId, revisionQuoteId);
    expect(harness.quotes.lastSharePhone, isFalse);
    expect(harness.quotes.quoteHistoryCalls, 2);
    expect(find.text('Revision approved'), findsOneWidget);

    await jumpToTop(tester);
    expect(
      find.byKey(const ValueKey('quote-detail-pending-revision-note')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('quote-detail-accepted-note')),
      findsOneWidget,
    );
    expect(
      find.textContaining('You shared your phone number with this shop.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsNothing);
    expect(find.byKey(const ValueKey('quote-detail-decline')), findsNothing);

    final oldAccepted = quotes.customerQuotes.firstWhere(
      (item) => item.id == acceptedQuoteId,
    );
    final revised = quotes.customerQuotes.firstWhere(
      (item) => item.id == revisionQuoteId,
    );
    expect(oldAccepted.status, QuoteStatus.superseded);
    expect(revised.status, QuoteStatus.accepted);
    expect(revised.sharePhone, isTrue);
    expect(revised.contactShareConsentAt, DateTime.utc(2026, 2, 4, 12));
  });

  testWidgets('declining a revision keeps the accepted estimate active', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = acceptedRevisionRepository();
    final harness = await pumpHome(
      tester,
      requests: FakeRequestRepository(
        requests: [customerRequest(status: RepairRequestStatus.accepted)],
      ),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.quoteDetail.replaceFirst(':id', revisionQuoteId));
    await tester.pumpAndSettle();

    await tapKey(tester, 'quote-detail-decline');

    expect(find.text('Decline this revision?'), findsOneWidget);
    expect(
      find.text(
        'Your current accepted estimate stays active. The shop will be notified.',
      ),
      findsOneWidget,
    );
    await tapKey(tester, 'quote-decline-confirm');

    expect(harness.quotes.declineCalls, 1);
    expect(harness.quotes.lastDeclineQuoteId, revisionQuoteId);
    expect(harness.quotes.lastDeclineReason, isNull);
    expect(find.text('Revision declined'), findsOneWidget);

    await jumpToTop(tester);
    expect(
      find.byKey(const ValueKey('quote-detail-declined-note')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('quote-detail-accept')), findsNothing);
    expect(find.byKey(const ValueKey('quote-detail-decline')), findsNothing);

    final oldAccepted = quotes.customerQuotes.firstWhere(
      (item) => item.id == acceptedQuoteId,
    );
    final revised = quotes.customerQuotes.firstWhere(
      (item) => item.id == revisionQuoteId,
    );
    expect(oldAccepted.status, QuoteStatus.accepted);
    expect(revised.status, QuoteStatus.declined);
  });

  testWidgets('unauthenticated users are redirected from quote routes', (
    tester,
  ) async {
    await pumpAuthApp(tester);

    for (final path in [
      RoutePaths.requestQuotes.replaceFirst(':id', quoteRequestId),
      RoutePaths.quoteDetail.replaceFirst(':id', customerQuoteId),
      RoutePaths.notifications,
      RoutePaths.shopQuotes,
      RoutePaths.shopQuoteDetail.replaceFirst(':id', shopQuoteId),
      RoutePaths.shopQuoteRevise.replaceFirst(':id', shopQuoteId),
      RoutePaths.shopQuoteNew.replaceFirst(':id', quoteRequestId),
    ]) {
      _router(tester).go(path);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    }
  });

  testWidgets('active shop submits a validated estimate with a live total', (
    tester,
  ) async {
    useTallViewport(tester);
    final request = buildShopRequest(
      deviceModel: null,
      customDeviceLabel: 'OnePlus 12R',
    );
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [request],
    );
    final quotes = FakeQuoteRepository(
      requestSummaries: {
        shopRequestId: buildShopQuoteRequestSummary(
          id: shopRequestId,
          customDeviceLabel: 'OnePlus 12R',
        ),
      },
    );
    final harness = await openShopRequest(tester, shop: shop, quotes: quotes);

    expect(harness.quotes.shopQuotesCalls, 1);
    expect(
      find.byKey(const ValueKey('shop-request-no-quotes-note')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Submit one current estimate for this request. Customer identity and contact stay hidden until the customer accepts and consents to share.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-request-submit-quote')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-request-view-quotes')),
      findsOneWidget,
    );

    await tapKey(tester, 'shop-request-submit-quote');

    expect(shop.requestCalls, 2);
    expect(
      find.byKey(const ValueKey('shop-quote-form-request-card')),
      findsOneWidget,
    );
    expect(find.text('OnePlus 12R'), findsWidgets);
    expect(find.byKey(const ValueKey('shop-quote-reason-field')), findsNothing);

    await tapKey(tester, 'shop-quote-form-submit');

    expect(quotes.submitCalls, 0);
    await jumpToTop(tester);
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-labour-field')),
          )
          .decoration
          ?.errorText,
      'Enter a whole number of rupees.',
    );
    expect(find.text('Choose the part quality.'), findsOneWidget);

    await enterKey(tester, 'shop-quote-labour-field', '1000000000');
    await enterKey(tester, 'shop-quote-parts-field', '1147483648');
    await tapKey(tester, 'shop-quote-form-submit');

    expect(quotes.submitCalls, 0);
    await jumpToTop(tester);
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-parts-field')),
          )
          .decoration
          ?.errorText,
      'Enter a whole number between 0 and 1,000,000,000.',
    );
    expect(
      find.byKey(const ValueKey('shop-quote-total-preview')),
      findsNothing,
    );

    await jumpToTop(tester);
    await enterKey(tester, 'shop-quote-labour-field', '4500');
    await enterKey(tester, 'shop-quote-parts-field', '11500');
    await scrollToKey(tester, 'shop-quote-total-preview');
    expect(find.text('Total estimate: NPR 16,000'), findsOneWidget);

    await tapKey(tester, 'shop-quote-quality-original_service_pack');
    await enterKey(tester, 'shop-quote-days-min-field', '5');
    await enterKey(tester, 'shop-quote-days-max-field', '2');
    await enterKey(tester, 'shop-quote-expiry-field', '14');
    await tapKey(tester, 'shop-quote-form-submit');

    expect(quotes.submitCalls, 0);
    await scrollToKey(tester, 'shop-quote-days-range-error');
    expect(
      find.text('Maximum days must be greater than or equal to minimum days.'),
      findsOneWidget,
    );

    await enterKey(tester, 'shop-quote-days-min-field', '1');
    await enterKey(tester, 'shop-quote-days-max-field', '3');
    await enterKey(tester, 'shop-quote-warranty-days-field', '90');
    await enterKey(
      tester,
      'shop-quote-warranty-text-field',
      ' 90-day warranty on parts. ',
    );
    await enterKey(
      tester,
      'shop-quote-notes-field',
      ' Price assumes the frame is not bent. ',
    );
    await enterKey(
      tester,
      'shop-quote-conditions-field',
      ' Extra parts are quoted separately. ',
    );

    await tapKey(tester, 'shop-quote-form-submit');

    expect(quotes.submitCalls, 1);
    expect(quotes.lastSubmitRequestId, shopRequestId);
    final input = quotes.lastSubmitInput!;
    expect(input.labourCostNpr, 4500);
    expect(input.partsCostNpr, 11500);
    expect(input.totalCostNpr, 16000);
    expect(input.partQuality, PartQuality.originalServicePack);
    expect(input.estimatedDaysMin, 1);
    expect(input.estimatedDaysMax, 3);
    expect(input.expiresInDays, 14);
    expect(input.warrantyDays, 90);
    expect(input.warrantyText, '90-day warranty on parts.');
    expect(input.notes, 'Price assumes the frame is not bent.');
    expect(input.conditions, 'Extra parts are quoted separately.');

    expect(find.text('Estimate submitted'), findsOneWidget);
    await scrollToKey(tester, 'shop-request-current-quote');
    expect(
      find.byKey(const ValueKey('shop-request-current-quote')),
      findsOneWidget,
    );
    expect(find.text('NPR 16,000'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('shop-request-open-quote')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-request-submit-quote')),
      findsNothing,
    );
    expect(shop.requestCalls, 3);
    expect(quotes.shopQuotesCalls, 2);
  });

  testWidgets('shop quote form shows server errors and saves after retry', (
    tester,
  ) async {
    useTallViewport(tester);
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [buildShopRequest()],
    );
    final quotes = FakeQuoteRepository()
      ..submitFailure = const QuoteFailure.validation(
        fieldErrors: {
          'labour_cost_npr': 'Estimate is outside the allowed range.',
        },
      );
    final harness = await pumpHome(tester, shop: shop, quotes: quotes);

    _router(
      tester,
    ).go(RoutePaths.shopQuoteNew.replaceFirst(':id', shopRequestId));
    await tester.pumpAndSettle();

    await enterKey(tester, 'shop-quote-labour-field', '4500');
    await enterKey(tester, 'shop-quote-parts-field', '11500');
    await tapKey(tester, 'shop-quote-quality-original_service_pack');
    await enterKey(tester, 'shop-quote-days-min-field', '1');
    await enterKey(tester, 'shop-quote-days-max-field', '3');
    await enterKey(tester, 'shop-quote-expiry-field', '10');
    await tapKey(tester, 'shop-quote-form-submit');

    expect(quotes.submitCalls, 1);
    expect(harness.quotes.submitCalls, 1);
    expect(
      find.byKey(const ValueKey('shop-quote-form-submit')),
      findsOneWidget,
    );
    await jumpToTop(tester);
    expect(find.byKey(const ValueKey('shop-quote-form-error')), findsOneWidget);
    expect(
      find.text('Check the estimate details and try again.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-quote-detail-request-card')),
      findsNothing,
    );

    quotes.submitFailure = null;
    await tapKey(tester, 'shop-quote-form-submit');

    expect(quotes.submitCalls, 2);
    expect(quotes.shopQuotes, hasLength(1));
    expect(
      find.byKey(const ValueKey('shop-quote-detail-request-card')),
      findsOneWidget,
    );
    expect(find.text('NPR 16,000'), findsOneWidget);
    expect(find.text('Submitted'), findsWidgets);
  });

  testWidgets('shop quote form prefetch failure can be retried', (
    tester,
  ) async {
    useTallViewport(tester);
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [buildShopRequest()],
    )..requestFailure = const ShopFailure.network();
    final harness = await pumpHome(tester, shop: shop);

    _router(
      tester,
    ).go(RoutePaths.shopQuoteNew.replaceFirst(':id', shopRequestId));
    await tester.pumpAndSettle();

    expect(find.text('Estimate form unavailable'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-quote-form-retry')), findsOneWidget);
    expect(harness.shop.requestCalls, 1);

    shop.requestFailure = null;
    await tapKey(tester, 'shop-quote-form-retry');

    expect(harness.shop.requestCalls, 2);
    expect(
      find.byKey(const ValueKey('shop-quote-form-request-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-quote-labour-field')),
      findsOneWidget,
    );
  });

  testWidgets('active shop revises an accepted estimate with a mandatory reason', (
    tester,
  ) async {
    useTallViewport(tester);
    final accepted = buildShopQuote(
      id: shopQuoteId,
      status: QuoteStatus.accepted,
      request: buildShopQuoteRequestSummary(
        id: shopRequestId,
        status: RepairRequestStatus.accepted,
      ),
      sharePhone: true,
      contactShareConsentAt: DateTime.utc(2026, 2, 4, 12),
      acceptedAt: DateTime.utc(2026, 2, 4, 12),
      customerContact: const CustomerContact(
        fullName: 'Sita Sharma',
        phone: '+9779812345678',
      ),
      expiresAt: DateTime.utc(2026, 2, 17, 11),
    );
    final quotes = FakeQuoteRepository(
      shopQuotes: [accepted],
      histories: {
        shopQuoteId: [
          buildQuoteHistoryEntry(id: 'shop-history-1'),
          buildQuoteHistoryEntry(
            id: 'shop-history-2',
            fromStatus: QuoteStatus.submitted,
            toStatus: QuoteStatus.accepted,
            actor: QuoteHistoryActor.customer,
          ),
        ],
      },
    );
    final harness = await pumpHome(
      tester,
      shop: FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      ),
      quotes: quotes,
    );

    await openShop(tester);
    expect(find.text('Your estimates'), findsOneWidget);
    await tapKey(tester, 'shop-open-quotes');

    expect(harness.quotes.shopQuotesCalls, 1);
    expect(find.text('Your estimates'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('shop-quote-card-$shopQuoteId')),
      findsOneWidget,
    );
    expect(find.text('NPR 16,000'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);

    await tapKey(tester, 'shop-quote-card-$shopQuoteId');

    expect(harness.quotes.shopQuoteCalls, 1);
    expect(harness.quotes.shopQuoteHistoryCalls, 1);
    expect(
      find.byKey(const ValueKey('shop-quote-detail-request-card')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('shop-quote-revise')), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-quote-withdraw')), findsNothing);
    await scrollToKey(tester, 'shop-quote-customer-contact');
    expect(find.text('Sita Sharma'), findsOneWidget);
    expect(find.text('+9779812345678'), findsOneWidget);
    await scrollToKey(tester, 'quote-history-shop-history-1');
    expect(
      find.byKey(const ValueKey('quote-history-shop-history-2')),
      findsOneWidget,
    );

    await jumpToTop(tester);
    await tapKey(tester, 'shop-quote-revise');

    expect(harness.quotes.shopQuoteCalls, 2);
    expect(
      find.byKey(const ValueKey('shop-quote-form-revision-note')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-quote-reason-field')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-labour-field')),
          )
          .controller
          ?.text,
      '4500',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-parts-field')),
          )
          .controller
          ?.text,
      '11500',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-days-min-field')),
          )
          .controller
          ?.text,
      '1',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-days-max-field')),
          )
          .controller
          ?.text,
      '3',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-expiry-field')),
          )
          .controller
          ?.text,
      '1',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-warranty-days-field')),
          )
          .controller
          ?.text,
      '90',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-warranty-text-field')),
          )
          .controller
          ?.text,
      '90-day warranty on parts.',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-notes-field')),
          )
          .controller
          ?.text,
      'Price assumes the frame is not bent.',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('shop-quote-conditions-field')),
          )
          .controller
          ?.text,
      'Extra parts are quoted separately.',
    );
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(
              const ValueKey('shop-quote-quality-original_service_pack'),
            ),
          )
          .selected,
      isTrue,
    );

    await tapKey(tester, 'shop-quote-form-submit');

    expect(harness.quotes.reviseCalls, 0);
    await scrollToKey(tester, 'shop-quote-reason-field');
    expect(find.text('Explain what changed in this revision.'), findsOneWidget);

    await enterKey(
      tester,
      'shop-quote-reason-field',
      '  Connector damage found during inspection.  ',
    );
    await enterKey(tester, 'shop-quote-labour-field', '5200');
    await scrollToKey(tester, 'shop-quote-total-preview');
    expect(find.text('Total estimate: NPR 16,700'), findsOneWidget);

    await tapKey(tester, 'shop-quote-form-submit');

    expect(harness.quotes.reviseCalls, 1);
    expect(harness.quotes.lastReviseQuoteId, shopQuoteId);
    expect(
      harness.quotes.lastReviseReason,
      'Connector damage found during inspection.',
    );
    final revisedInput = harness.quotes.lastReviseInput!;
    expect(revisedInput.labourCostNpr, 5200);
    expect(revisedInput.partsCostNpr, 11500);
    expect(revisedInput.totalCostNpr, 16700);
    expect(revisedInput.partQuality, PartQuality.originalServicePack);
    expect(revisedInput.estimatedDaysMin, 1);
    expect(revisedInput.estimatedDaysMax, 3);
    expect(revisedInput.expiresInDays, 1);
    expect(revisedInput.warrantyDays, 90);
    expect(revisedInput.warrantyText, '90-day warranty on parts.');
    expect(revisedInput.notes, 'Price assumes the frame is not bent.');
    expect(revisedInput.conditions, 'Extra parts are quoted separately.');

    final revision = harness.quotes.shopQuotes.first;
    expect(revision.revisionNo, 2);
    expect(revision.status, QuoteStatus.submitted);
    expect(revision.supersedesQuote?.id, shopQuoteId);
    expect(harness.quotes.shopQuoteCalls, 3);

    expect(find.text('Revision submitted'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('shop-quote-detail-request-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-quote-detail-pending-note')),
      findsOneWidget,
    );
    expect(
      find.text(
        'The customer accepted your estimate. This revision is waiting for their approval.',
      ),
      findsOneWidget,
    );
    expect(find.text('Revision 2'), findsOneWidget);
    expect(find.text('Replaces estimate #1 (NPR 16,000)'), findsOneWidget);
    expect(find.text('Revision reason'), findsWidgets);
    expect(
      find.text('Connector damage found during inspection.'),
      findsWidgets,
    );

    await scrollToKey(tester, 'shop-quote-contact-hidden');
    expect(
      find.text(
        'Customer name and phone stay hidden until the customer accepts your estimate and consents to share.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-quote-customer-contact')),
      findsNothing,
    );
  });

  testWidgets('shop withdraws an estimate after confirmation and failure is safe', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository(
      shopQuotes: [buildShopQuote()],
      histories: {
        shopQuoteId: [buildQuoteHistoryEntry(id: 'shop-history-1')],
      },
    );
    final harness = await pumpHome(
      tester,
      shop: FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      ),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.shopQuoteDetail.replaceFirst(':id', shopQuoteId));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('shop-quote-revise')), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-quote-withdraw')), findsOneWidget);
    await scrollToKey(tester, 'shop-quote-contact-hidden');
    expect(
      find.text(
        'Customer name and phone stay hidden until the customer accepts your estimate and consents to share.',
      ),
      findsOneWidget,
    );

    await jumpToTop(tester);
    await tapKey(tester, 'shop-quote-withdraw');

    expect(find.text('Withdraw this estimate?'), findsOneWidget);
    expect(
      find.text(
        'The shop will stop offering this estimate. The customer will be notified. You can submit a fresh estimate while the request is still open.',
      ),
      findsOneWidget,
    );
    await tapKey(tester, 'shop-quote-withdraw-cancel');

    expect(harness.quotes.withdrawCalls, 0);
    expect(find.byKey(const ValueKey('shop-quote-withdraw')), findsOneWidget);

    await tapKey(tester, 'shop-quote-withdraw');
    await tapKey(tester, 'shop-quote-withdraw-confirm');

    expect(harness.quotes.withdrawCalls, 1);
    expect(harness.quotes.lastWithdrawQuoteId, shopQuoteId);
    expect(harness.quotes.shopQuoteHistoryCalls, 2);
    expect(find.text('Estimate withdrawn'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-quote-withdraw')), findsNothing);
    expect(find.byKey(const ValueKey('shop-quote-revise')), findsNothing);
    expect(find.text('Withdrawn'), findsWidgets);
    expect(harness.quotes.shopQuotes.single.status, QuoteStatus.withdrawn);
  });

  testWidgets(
    'shop withdraw failure surfaces an error and keeps the estimate',
    (tester) async {
      useTallViewport(tester);
      final quotes = FakeQuoteRepository(
        shopQuotes: [buildShopQuote()],
        histories: {
          shopQuoteId: [buildQuoteHistoryEntry(id: 'shop-history-1')],
        },
      )..withdrawFailure = const QuoteFailure.conflict();
      final harness = await pumpHome(
        tester,
        shop: FakeShopRepository(
          business: buildBusinessProfile(status: BusinessStatus.active),
        ),
        quotes: quotes,
      );

      _router(
        tester,
      ).go(RoutePaths.shopQuoteDetail.replaceFirst(':id', shopQuoteId));
      await tester.pumpAndSettle();

      await tapKey(tester, 'shop-quote-withdraw');
      await tapKey(tester, 'shop-quote-withdraw-confirm');

      expect(harness.quotes.withdrawCalls, 1);
      await jumpToTop(tester);
      expect(
        find.byKey(const ValueKey('shop-quote-detail-action-error')),
        findsOneWidget,
      );
      expect(
        find.text(
          'This estimate can no longer be changed. Refresh and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('shop-quote-withdraw')), findsOneWidget);
      expect(harness.quotes.shopQuotes.single.status, QuoteStatus.submitted);
    },
  );

  testWidgets(
    'accepted shop request opens the quote and hides unconsented contact',
    (tester) async {
      useTallViewport(tester);
      final quotes = FakeQuoteRepository(
        shopQuotes: [
          buildShopQuote(
            id: shopQuoteId,
            status: QuoteStatus.accepted,
            request: buildShopQuoteRequestSummary(
              id: shopRequestId,
              status: RepairRequestStatus.accepted,
            ),
            acceptedAt: DateTime.utc(2026, 2, 4, 12),
            sharePhone: false,
          ),
        ],
      );
      final harness = await pumpHome(
        tester,
        shop: FakeShopRepository(
          business: buildBusinessProfile(status: BusinessStatus.active),
          requests: [buildShopRequest(status: RepairRequestStatus.accepted)],
        ),
        quotes: quotes,
      );

      _router(
        tester,
      ).go(RoutePaths.shopRequestDetail.replaceFirst(':id', shopRequestId));
      await tester.pumpAndSettle();

      await scrollToKey(tester, 'shop-request-accepted-note');
      expect(
        find.text(
          'This request was accepted. Customer name and phone appear only if they accepted your estimate and agreed to share contact details.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('shop-request-current-quote')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('shop-request-submit-quote')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('shop-request-view-quotes')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('shop-request-open-quote')),
        findsOneWidget,
      );

      await tapKey(tester, 'shop-request-open-quote');

      expect(harness.quotes.shopQuoteCalls, 1);
      expect(harness.quotes.shopQuoteHistoryCalls, 1);
      await scrollToKey(tester, 'shop-quote-contact-hidden');
      expect(
        find.text(
          'The customer accepted your estimate but did not share contact details.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('shop-quote-customer-contact')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('shop-quote-revise')), findsOneWidget);
      expect(find.byKey(const ValueKey('shop-quote-withdraw')), findsNothing);
    },
  );

  testWidgets('shop estimates list retries failures and empty CTA returns', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository()
      ..shopQuotesFailure = const QuoteFailure.network();
    final harness = await pumpHome(
      tester,
      shop: FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      ),
      quotes: quotes,
    );

    await openShop(tester);
    await tapKey(tester, 'shop-open-quotes');

    expect(harness.quotes.shopQuotesCalls, 1);
    expect(find.text('Estimates unavailable'), findsOneWidget);
    expect(
      find.text(
        'Could not reach RepairQuote. Check your connection and try again.',
      ),
      findsOneWidget,
    );

    quotes.shopQuotesFailure = null;
    await tapKey(tester, 'shop-quotes-retry');

    expect(harness.quotes.shopQuotesCalls, 2);
    expect(find.byKey(const ValueKey('shop-quotes-empty-cta')), findsOneWidget);
    expect(find.text('No estimates yet'), findsOneWidget);
    expect(find.byType(Card), findsNothing);

    await tapKey(tester, 'shop-quotes-empty-cta');

    expect(find.byKey(const ValueKey('shop-open-inbox')), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-open-quotes')), findsOneWidget);
  });

  testWidgets('shop quote detail shows locked state and returns to estimates', (
    tester,
  ) async {
    useTallViewport(tester);
    final quotes = FakeQuoteRepository();
    quotes.shopQuoteFailures[shopQuoteId] = const QuoteFailure.forbidden();
    await pumpHome(
      tester,
      shop: FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
      ),
      quotes: quotes,
    );

    _router(
      tester,
    ).go(RoutePaths.shopQuoteDetail.replaceFirst(':id', shopQuoteId));
    await tester.pumpAndSettle();

    expect(find.text('Shop tools locked'), findsOneWidget);
    expect(
      find.text(
        'Your shop must be active to view estimates. Contact support if you think this is a mistake.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('shop-quote-detail-back')),
      findsOneWidget,
    );

    await tapKey(tester, 'shop-quote-detail-back');

    expect(find.text('Your estimates'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-quotes-empty-cta')), findsOneWidget);
  });
}
