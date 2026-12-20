import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/quotes/domain/quote_failure.dart';
import 'package:repairquote/features/quotes/domain/quote_models.dart';
import 'package:repairquote/features/quotes/presentation/bloc/quote_detail_cubit.dart';
import 'package:repairquote/features/quotes/presentation/bloc/quote_detail_state.dart';
import 'package:repairquote/features/quotes/presentation/bloc/request_quotes_cubit.dart';
import 'package:repairquote/features/quotes/presentation/bloc/request_quotes_state.dart';
import 'package:repairquote/features/quotes/presentation/bloc/shop_quote_detail_cubit.dart';
import 'package:repairquote/features/quotes/presentation/bloc/shop_quote_detail_state.dart';
import 'package:repairquote/features/quotes/presentation/bloc/shop_quote_form_cubit.dart';
import 'package:repairquote/features/quotes/presentation/bloc/shop_quotes_cubit.dart';
import 'package:repairquote/features/quotes/presentation/bloc/shop_quotes_state.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_request_detail_cubit.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_request_detail_state.dart';

import '../support/quote_test_data.dart';
import '../support/shop_test_data.dart';

void main() {
  group('RequestQuotesCubit', () {
    late FakeQuoteRepository repository;
    late RequestQuotesCubit cubit;

    CustomerQuote quote({
      required String id,
      required int total,
      required int daysMin,
      required int daysMax,
      required DateTime expiresAt,
      required DateTime createdAt,
      QuoteStatus status = QuoteStatus.submitted,
      RepairRequestStatus requestStatus = RepairRequestStatus.submitted,
      QuoteSupersedesSummary? supersedesQuote,
    }) {
      return buildCustomerQuote(
        id: id,
        totalCostNpr: total,
        labourCostNpr: total - 1000,
        partsCostNpr: 1000,
        estimatedDaysMin: daysMin,
        estimatedDaysMax: daysMax,
        expiresAt: expiresAt,
        createdAt: createdAt,
        status: status,
        requestStatus: requestStatus,
        supersedesQuote: supersedesQuote,
      );
    }

    setUp(() {
      repository = FakeQuoteRepository(
        customerQuotes: [
          quote(
            id: customerQuoteId,
            total: 16000,
            daysMin: 1,
            daysMax: 3,
            expiresAt: DateTime.utc(2026, 2, 17, 11),
            createdAt: DateTime.utc(2026, 2, 3, 11),
          ),
          quote(
            id: acceptedQuoteId,
            total: 12000,
            daysMin: 3,
            daysMax: 5,
            expiresAt: DateTime.utc(2026, 2, 20, 11),
            createdAt: DateTime.utc(2026, 2, 4, 11),
          ),
          quote(
            id: revisionQuoteId,
            total: 12000,
            daysMin: 2,
            daysMax: 4,
            expiresAt: DateTime.utc(2026, 2, 15, 11),
            createdAt: DateTime.utc(2026, 2, 2, 11),
          ),
        ],
      );
      cubit = RequestQuotesCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    List<String> sortedIds() =>
        cubit.state.sortedQuotes.map((item) => item.id).toList();

    test('load fetches the request page and sorts on demand', () async {
      await cubit.load(quoteRequestId);

      expect(cubit.state.status, RequestQuotesStatus.ready);
      expect(cubit.state.quotes, hasLength(3));
      expect(repository.requestQuotesCalls, 1);
      expect(repository.lastRequestId, quoteRequestId);
      expect(sortedIds(), [acceptedQuoteId, customerQuoteId, revisionQuoteId]);

      cubit.setSort(QuoteSort.lowestTotal);
      expect(sortedIds(), [acceptedQuoteId, revisionQuoteId, customerQuoteId]);

      cubit.setSort(QuoteSort.fastest);
      expect(sortedIds(), [customerQuoteId, revisionQuoteId, acceptedQuoteId]);

      cubit.setSort(QuoteSort.soonestExpiry);
      expect(sortedIds(), [revisionQuoteId, customerQuoteId, acceptedQuoteId]);
      expect(cubit.state.quotes.map((item) => item.id), [
        customerQuoteId,
        acceptedQuoteId,
        revisionQuoteId,
      ]);
    });

    test('exposes accepted and pending-revision summary flags', () async {
      final pendingRevision = buildCustomerQuote(
        id: revisionQuoteId,
        requestStatus: RepairRequestStatus.accepted,
        status: QuoteStatus.submitted,
        revisionNo: 2,
        supersedesQuote: buildSupersedesSummary(),
      );
      final accepted = buildCustomerQuote(
        id: acceptedQuoteId,
        requestStatus: RepairRequestStatus.accepted,
        status: QuoteStatus.accepted,
      );
      repository.customerQuotes
        ..clear()
        ..addAll([pendingRevision, accepted]);

      await cubit.load(quoteRequestId);

      expect(cubit.state.hasPendingRevision, isTrue);
      expect(cubit.state.acceptedQuote?.id, acceptedQuoteId);
    });

    test('load failure is typed and retry clears it', () async {
      repository.requestQuotesFailure = const QuoteFailure.network();

      await cubit.load(quoteRequestId);

      expect(cubit.state.status, RequestQuotesStatus.failure);
      expect(cubit.state.failure, const QuoteFailure.network());
      expect(cubit.state.quotes, isEmpty);

      repository.requestQuotesFailure = null;
      await cubit.load(quoteRequestId);

      expect(cubit.state.status, RequestQuotesStatus.ready);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.quotes, hasLength(3));
    });

    test(
      'failed refresh keeps comparison content and surfaces failure',
      () async {
        await cubit.load(quoteRequestId);
        repository.requestQuotesFailure = const QuoteFailure.server();

        await cubit.refresh();

        expect(cubit.state.status, RequestQuotesStatus.ready);
        expect(cubit.state.quotes, hasLength(3));
        expect(cubit.state.failure, const QuoteFailure.server());

        repository.requestQuotesFailure = null;
        await cubit.refresh();

        expect(cubit.state.failure, isNull);
        expect(repository.requestQuotesCalls, 3);
      },
    );

    test('empty result is ready and empty', () async {
      final empty = RequestQuotesCubit(repository: FakeQuoteRepository());
      addTearDown(empty.close);

      await empty.load(quoteRequestId);

      expect(empty.state.status, RequestQuotesStatus.ready);
      expect(empty.state.isEmpty, isTrue);
    });
  });

  group('QuoteDetailCubit', () {
    late FakeQuoteRepository repository;
    late QuoteDetailCubit cubit;

    setUp(() {
      final accepted = buildCustomerQuote(
        id: acceptedQuoteId,
        status: QuoteStatus.accepted,
        requestStatus: RepairRequestStatus.accepted,
        acceptedAt: DateTime.utc(2026, 2, 4, 12),
        sharePhone: true,
        contactShareConsentAt: DateTime.utc(2026, 2, 4, 12),
        createdAt: DateTime.utc(2026, 2, 3, 11),
      );
      final revision = buildCustomerQuote(
        id: revisionQuoteId,
        status: QuoteStatus.submitted,
        requestStatus: RepairRequestStatus.accepted,
        revisionNo: 2,
        revisionReason: 'Connector damage found.',
        supersedesQuote: buildSupersedesSummary(
          id: acceptedQuoteId,
          status: QuoteStatus.accepted,
        ),
        createdAt: DateTime.utc(2026, 2, 5, 11),
      );
      repository = FakeQuoteRepository(
        customerQuotes: [
          accepted,
          revision,
          buildCustomerQuote(id: customerQuoteId),
        ],
        businesses: {quoteBusinessId: buildPublicBusinessProfile()},
        histories: {
          customerQuoteId: [
            buildQuoteHistoryEntry(
              id: 'history-1',
              toStatus: QuoteStatus.submitted,
            ),
          ],
          revisionQuoteId: [
            buildQuoteHistoryEntry(
              id: 'history-1',
              toStatus: QuoteStatus.submitted,
              reason: 'Connector damage found.',
            ),
          ],
        },
      );
      cubit = QuoteDetailCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test(
      'load fetches quote, history, and public shop profile together',
      () async {
        await cubit.load(customerQuoteId);

        expect(cubit.state.status, QuoteDetailStatus.ready);
        expect(cubit.state.quote?.id, customerQuoteId);
        expect(cubit.state.history, hasLength(1));
        expect(cubit.state.history.single.id, 'history-1');
        expect(cubit.state.business?.name, 'Himalaya Phone Care');
        expect(cubit.state.business?.serviceAreas, hasLength(2));
        expect(repository.customerQuoteCalls, 1);
        expect(repository.quoteHistoryCalls, 1);
        expect(repository.publicBusinessCalls, 1);
        expect(repository.lastPublicBusinessId, quoteBusinessId);
      },
    );

    test('load failure exposes the typed failure', () async {
      repository.customerQuoteFailures[customerQuoteId] =
          const QuoteFailure.notFound();

      await cubit.load(customerQuoteId);

      expect(cubit.state.status, QuoteDetailStatus.failure);
      expect(cubit.state.failure, const QuoteFailure.notFound());
      expect(repository.quoteHistoryCalls, 0);
      expect(repository.publicBusinessCalls, 0);
    });

    test('load tolerates supplementary history and profile failures', () async {
      repository
        ..quoteHistoryFailure = const QuoteFailure.network()
        ..publicBusinessFailure = const QuoteFailure.server();

      await cubit.load(customerQuoteId);

      expect(cubit.state.status, QuoteDetailStatus.ready);
      expect(cubit.state.quote?.id, customerQuoteId);
      expect(cubit.state.history, isEmpty);
      expect(cubit.state.business, isNull);
      expect(cubit.state.failure, isNull);
    });

    test('accept succeeds, records consent, and reloads history', () async {
      await cubit.load(customerQuoteId);
      final before = DateTime.now().toUtc();

      final ok = await cubit.accept(customerQuoteId, sharePhone: true);

      expect(ok, isTrue);
      final quote = cubit.state.quote!;
      expect(quote.status, QuoteStatus.accepted);
      expect(quote.requestStatus, RepairRequestStatus.accepted);
      expect(quote.sharePhone, isTrue);
      expect(quote.acceptedAt, isNotNull);
      expect(quote.acceptedAt!.isBefore(before), isFalse);
      expect(quote.contactShareConsentAt, isNotNull);
      expect(repository.lastSharePhone, isTrue);
      expect(repository.acceptCalls, 1);
      expect(repository.quoteHistoryCalls, 2);
      expect(cubit.state.isAccepting, isFalse);
      expect(cubit.state.actionFailure, isNull);
    });

    test(
      'accept failure keeps the quote open and returns the failure',
      () async {
        repository.acceptFailure = const QuoteFailure.phoneRequiredForConsent();
        await cubit.load(customerQuoteId);

        final ok = await cubit.accept(customerQuoteId, sharePhone: true);

        expect(ok, isFalse);
        expect(
          cubit.state.actionFailure,
          isA<QuotePhoneRequiredForConsentFailure>(),
        );
        expect(cubit.state.quote?.status, QuoteStatus.submitted);
        expect(cubit.state.isAccepting, isFalse);
        expect(repository.quoteHistoryCalls, 1);
      },
    );

    test(
      'accepting a revision replaces the old accepted quote and keeps consent',
      () async {
        await cubit.load(revisionQuoteId);

        final ok = await cubit.accept(revisionQuoteId, sharePhone: false);

        expect(ok, isTrue);
        expect(repository.lastSharePhone, isFalse);
        final revised = cubit.state.quote!;
        expect(revised.status, QuoteStatus.accepted);
        expect(revised.revisionNo, 2);
        expect(revised.sharePhone, isTrue);
        expect(revised.contactShareConsentAt, DateTime.utc(2026, 2, 4, 12));

        final oldAccepted = repository.customerQuotes
            .where((item) => item.id == acceptedQuoteId)
            .single;
        expect(oldAccepted.status, QuoteStatus.superseded);
      },
    );

    test('decline sends an optional reason and updates history', () async {
      await cubit.load(customerQuoteId);

      final ok = await cubit.decline(customerQuoteId, reason: 'Too costly');

      expect(ok, isTrue);
      expect(repository.lastDeclineQuoteId, customerQuoteId);
      expect(repository.lastDeclineReason, 'Too costly');
      expect(cubit.state.quote?.status, QuoteStatus.declined);
      expect(cubit.state.quote?.declinedAt, isNotNull);
      expect(repository.quoteHistoryCalls, 2);
      expect(cubit.state.isDeclining, isFalse);
    });

    test(
      'decline failure exposes actionFailure without changing status',
      () async {
        repository.declineFailure = const QuoteFailure.notAcceptable();
        await cubit.load(customerQuoteId);

        final ok = await cubit.decline(customerQuoteId);

        expect(ok, isFalse);
        expect(repository.lastDeclineReason, isNull);
        expect(cubit.state.actionFailure, const QuoteFailure.notAcceptable());
        expect(cubit.state.quote?.status, QuoteStatus.submitted);
        expect(cubit.state.isDeclining, isFalse);
      },
    );

    test('actions before a quote is loaded are ignored safely', () async {
      final ok = await cubit.accept(customerQuoteId, sharePhone: false);

      expect(ok, isFalse);
      expect(repository.acceptCalls, 0);
      expect(repository.declineCalls, 0);
    });

    test('clearActionFailure removes a previous action failure', () async {
      repository.declineFailure = const QuoteFailure.notAcceptable();
      await cubit.load(customerQuoteId);
      await cubit.decline(customerQuoteId);
      expect(cubit.state.actionFailure, isNotNull);

      cubit.clearActionFailure();

      expect(cubit.state.actionFailure, isNull);
      expect(cubit.state.quote?.status, QuoteStatus.submitted);
      expect(cubit.state.status, QuoteDetailStatus.ready);
    });
  });

  group('ShopQuotesCubit', () {
    late FakeQuoteRepository repository;
    late ShopQuotesCubit cubit;

    setUp(() {
      repository = FakeQuoteRepository(
        shopQuotes: [
          buildShopQuote(id: shopQuoteId),
          buildShopQuote(id: shopRevisionQuoteId, status: QuoteStatus.accepted),
        ],
      );
      cubit = ShopQuotesCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test(
      'load fetches the shop history page and exposes limited state',
      () async {
        await cubit.load();

        expect(cubit.state.status, ShopQuotesStatus.ready);
        expect(cubit.state.quotes, hasLength(2));
        expect(cubit.state.total, 2);
        expect(cubit.state.isLimited, isFalse);
        expect(repository.shopQuotesCalls, 1);
      },
    );

    test('reports limited when total exceeds loaded quotes', () async {
      final limited = ShopQuotesCubit(
        repository: FakeQuoteRepository(shopQuotes: [buildShopQuote()])
          ..shopQuotesCalls = 0,
      );
      addTearDown(limited.close);
      await limited.load();

      expect(limited.state.total, 1);
      expect(limited.state.isLimited, isFalse);

      final empty = ShopQuotesCubit(
        repository: FakeQuoteRepository(shopQuotes: []),
      );
      addTearDown(empty.close);
      await empty.load();

      expect(empty.state.isEmpty, isTrue);
    });

    test('load failure is typed and failed refresh keeps content', () async {
      repository.shopQuotesFailure = const QuoteFailure.forbidden();
      await cubit.load();

      expect(cubit.state.status, ShopQuotesStatus.failure);
      expect(cubit.state.failure, const QuoteFailure.forbidden());

      repository.shopQuotesFailure = null;
      await cubit.load();
      expect(cubit.state.status, ShopQuotesStatus.ready);

      repository.shopQuotesFailure = const QuoteFailure.network();
      await cubit.refresh();

      expect(cubit.state.status, ShopQuotesStatus.ready);
      expect(cubit.state.quotes, hasLength(2));
      expect(cubit.state.failure, const QuoteFailure.network());
    });
  });

  group('ShopQuoteDetailCubit', () {
    late FakeQuoteRepository repository;
    late ShopQuoteDetailCubit cubit;

    setUp(() {
      repository = FakeQuoteRepository(
        shopQuotes: [buildShopQuote(id: shopQuoteId)],
        histories: {
          shopQuoteId: [
            buildQuoteHistoryEntry(
              id: 'shop-history-1',
              toStatus: QuoteStatus.submitted,
            ),
          ],
        },
      );
      cubit = ShopQuoteDetailCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('load fetches quote and history together', () async {
      await cubit.load(shopQuoteId);

      expect(cubit.state.status, ShopQuoteDetailStatus.ready);
      expect(cubit.state.quote?.id, shopQuoteId);
      expect(cubit.state.history.single.id, 'shop-history-1');
      expect(repository.shopQuoteCalls, 1);
      expect(repository.shopQuoteHistoryCalls, 1);
      expect(repository.lastShopQuoteHistoryId, shopQuoteId);
    });

    test('load failure exposes the typed failure', () async {
      await cubit.load('missing');

      expect(cubit.state.status, ShopQuoteDetailStatus.failure);
      expect(cubit.state.failure, const QuoteFailure.notFound());
    });

    test(
      'load tolerates a history failure and keeps the quote visible',
      () async {
        repository.shopQuoteHistoryFailure = const QuoteFailure.network();

        await cubit.load(shopQuoteId);

        expect(cubit.state.status, ShopQuoteDetailStatus.ready);
        expect(cubit.state.quote?.id, shopQuoteId);
        expect(cubit.state.history, isEmpty);
        expect(cubit.state.failure, isNull);
      },
    );

    test('refresh failure keeps existing quote and history content', () async {
      await cubit.load(shopQuoteId);
      repository.shopQuoteFailure = const QuoteFailure.network();

      await cubit.refresh(shopQuoteId);

      expect(cubit.state.status, ShopQuoteDetailStatus.ready);
      expect(cubit.state.quote?.id, shopQuoteId);
      expect(cubit.state.history, hasLength(1));
      expect(cubit.state.failure, const QuoteFailure.network());
    });

    test('withdraw succeeds and refreshes history', () async {
      await cubit.load(shopQuoteId);

      final ok = await cubit.withdraw(shopQuoteId);

      expect(ok, isTrue);
      expect(repository.lastWithdrawQuoteId, shopQuoteId);
      expect(cubit.state.quote?.status, QuoteStatus.withdrawn);
      expect(cubit.state.quote?.canWithdraw, isFalse);
      expect(cubit.state.quote?.canRevise, isFalse);
      expect(cubit.state.isWithdrawing, isFalse);
      expect(repository.shopQuoteHistoryCalls, 2);
    });

    test(
      'withdraw failure keeps the quote and exposes actionFailure',
      () async {
        repository.withdrawFailure = const QuoteFailure.conflict();
        await cubit.load(shopQuoteId);

        final ok = await cubit.withdraw(shopQuoteId);

        expect(ok, isFalse);
        expect(cubit.state.quote?.status, QuoteStatus.submitted);
        expect(cubit.state.actionFailure, const QuoteFailure.conflict());
        expect(cubit.state.isWithdrawing, isFalse);
      },
    );

    test('accepted quotes cannot be withdrawn', () async {
      repository.shopQuotes
        ..clear()
        ..add(buildShopQuote(id: shopQuoteId, status: QuoteStatus.accepted));
      await cubit.load(shopQuoteId);

      final ok = await cubit.withdraw(shopQuoteId);

      expect(ok, isFalse);
      expect(repository.withdrawCalls, 0);
      expect(cubit.state.quote?.status, QuoteStatus.accepted);
    });
  });

  group('ShopQuoteFormCubit', () {
    const input = QuoteCreateInput(
      labourCostNpr: 5000,
      partsCostNpr: 11000,
      partQuality: PartQuality.refurbished,
      estimatedDaysMin: 2,
      estimatedDaysMax: 4,
      expiresInDays: 10,
      warrantyDays: 90,
      warrantyText: 'Parts warranty',
      notes: 'Bring charger.',
      conditions: 'Water damage excluded.',
    );

    late FakeQuoteRepository repository;
    late ShopQuoteFormCubit cubit;

    setUp(() {
      repository = FakeQuoteRepository(
        requestSummaries: {
          quoteRequestId: buildShopQuoteRequestSummary(
            id: quoteRequestId,
            customDeviceLabel: 'OnePlus 12R',
          ),
        },
        shopQuotes: [buildShopQuote(id: shopQuoteId)],
      );
      cubit = ShopQuoteFormCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('submit returns the created quote and forwards the input', () async {
      final saved = await cubit.submit(requestId: quoteRequestId, input: input);

      expect(saved, isNotNull);
      expect(saved!.status, QuoteStatus.submitted);
      expect(saved.totalCostNpr, 16000);
      expect(saved.request.deviceLabel, 'OnePlus 12R');
      expect(repository.submitCalls, 1);
      expect(repository.lastSubmitRequestId, quoteRequestId);
      expect(repository.lastSubmitInput, same(input));
      expect(cubit.state.isSaving, isFalse);
      expect(cubit.state.failure, isNull);
    });

    test(
      'submit failure is typed, clears saving, and can be dismissed',
      () async {
        repository.submitFailure = const QuoteFailure.rateLimited(
          retryAfter: Duration(seconds: 20),
        );

        final saved = await cubit.submit(
          requestId: quoteRequestId,
          input: input,
        );

        expect(saved, isNull);
        expect(cubit.state.failure, isA<QuoteRateLimitedFailure>());
        expect(cubit.state.isSaving, isFalse);

        cubit.clearFailure();
        expect(cubit.state.failure, isNull);
      },
    );

    test('revise forwards the reason and returns the successor', () async {
      final saved = await cubit.revise(
        quoteId: shopQuoteId,
        input: input,
        reason: 'Updated after inspection',
      );

      expect(saved, isNotNull);
      expect(saved!.revisionNo, 2);
      expect(saved.supersedesQuote?.id, shopQuoteId);
      expect(saved.revisionReason, 'Updated after inspection');
      expect(saved.totalCostNpr, 16000);
      expect(repository.reviseCalls, 1);
      expect(repository.lastReviseQuoteId, shopQuoteId);
      expect(repository.lastReviseReason, 'Updated after inspection');
      expect(repository.lastReviseInput, same(input));
      expect(cubit.state.isSaving, isFalse);
      expect(cubit.state.failure, isNull);
    });

    test('revise failure is typed and keeps the form available', () async {
      repository.reviseFailure = const QuoteFailure.notAcceptable();

      final saved = await cubit.revise(
        quoteId: shopQuoteId,
        input: input,
        reason: 'Updated after inspection',
      );

      expect(saved, isNull);
      expect(cubit.state.failure, const QuoteFailure.notAcceptable());
      expect(cubit.state.isSaving, isFalse);
    });
  });

  group('ShopRequestDetailCubit with quotes', () {
    test(
      'loads only this request quotes and prefers a submitted revision',
      () async {
        final quotes = FakeQuoteRepository(
          shopQuotes: [
            buildShopQuote(
              id: shopQuoteId,
              status: QuoteStatus.accepted,
              repairRequestId: shopRequestId,
            ),
            buildShopQuote(
              id: shopRevisionQuoteId,
              status: QuoteStatus.submitted,
              repairRequestId: shopRequestId,
              revisionNo: 2,
              supersedesQuote: buildSupersedesSummary(
                id: shopQuoteId,
                status: QuoteStatus.accepted,
              ),
              request: buildShopQuoteRequestSummary(
                id: shopRequestId,
                status: RepairRequestStatus.accepted,
              ),
            ),
            buildShopQuote(
              id: 'other-quote',
              status: QuoteStatus.submitted,
              repairRequestId: 'other-request',
            ),
          ],
        );
        final shop = FakeShopRepository(requests: [buildShopRequest()]);
        final cubit = ShopRequestDetailCubit(
          repository: shop,
          quoteRepository: quotes,
        );
        addTearDown(cubit.close);

        await cubit.load(shopRequestId);

        expect(cubit.state.status, ShopRequestDetailStatus.ready);
        expect(cubit.state.requestQuotes.map((item) => item.id), [
          shopQuoteId,
          shopRevisionQuoteId,
        ]);
        expect(cubit.state.currentQuote?.id, shopRevisionQuoteId);
        expect(cubit.state.currentQuote?.status, QuoteStatus.submitted);
      },
    );

    test(
      'falls back to an accepted quote when no revision is pending',
      () async {
        final quotes = FakeQuoteRepository(
          shopQuotes: [
            buildShopQuote(
              id: shopQuoteId,
              status: QuoteStatus.accepted,
              repairRequestId: shopRequestId,
            ),
            buildShopQuote(
              id: shopRevisionQuoteId,
              status: QuoteStatus.superseded,
              repairRequestId: shopRequestId,
            ),
          ],
        );
        final cubit = ShopRequestDetailCubit(
          repository: FakeShopRepository(requests: [buildShopRequest()]),
          quoteRepository: quotes,
        );
        addTearDown(cubit.close);

        await cubit.load(shopRequestId);

        expect(cubit.state.currentQuote?.id, shopQuoteId);
        expect(cubit.state.currentQuote?.status, QuoteStatus.accepted);
      },
    );

    test('quote failure does not block the privacy-safe request', () async {
      final quotes = FakeQuoteRepository()
        ..shopQuotesFailure = const QuoteFailure.network();
      final cubit = ShopRequestDetailCubit(
        repository: FakeShopRepository(requests: [buildShopRequest()]),
        quoteRepository: quotes,
      );
      addTearDown(cubit.close);

      await cubit.load(shopRequestId);

      expect(cubit.state.status, ShopRequestDetailStatus.ready);
      expect(cubit.state.request?.id, shopRequestId);
      expect(cubit.state.requestQuotes, isEmpty);
      expect(cubit.state.currentQuote, isNull);
    });

    test('request failure remains a typed shop failure', () async {
      final cubit = ShopRequestDetailCubit(
        repository: FakeShopRepository(),
        quoteRepository: FakeQuoteRepository(shopQuotes: [buildShopQuote()]),
      );
      addTearDown(cubit.close);

      await cubit.load(shopRequestId);

      expect(cubit.state.status, ShopRequestDetailStatus.failure);
      expect(cubit.state.failure, isA<ShopNotFoundFailure>());
    });
  });
}
