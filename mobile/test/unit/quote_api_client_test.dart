import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/quotes/data/quote_api_client.dart';
import 'package:repairquote/features/quotes/data/quote_repository_impl.dart';
import 'package:repairquote/features/quotes/domain/quote_failure.dart';
import 'package:repairquote/features/quotes/domain/quote_models.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';

import '../support/catalog_test_data.dart';
import '../support/quote_test_data.dart';
import '../support/shop_test_data.dart';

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

QuoteApiClient _client(_RecordingAdapter adapter) {
  return QuoteApiClient(dio: _dio(adapter));
}

QuoteRepositoryImpl _repository(_RecordingAdapter adapter) {
  return QuoteRepositoryImpl(client: _client(adapter));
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

Map<String, dynamic> _areaJson() {
  return {
    'id': quoteRequestArea.id,
    'district_id': quoteRequestArea.districtId,
    'district_name': quoteRequestArea.districtName,
    'name': quoteRequestArea.name,
  };
}

Map<String, dynamic> _customerQuoteJson({
  String id = customerQuoteId,
  String requestStatus = 'submitted',
  String status = 'submitted',
  int revisionNo = 1,
  Map<String, dynamic>? supersedesQuote,
  String? revisionReason,
  bool sharePhone = false,
  String? acceptedAt,
  String? contactShareConsentAt,
  String partQuality = 'original_service_pack',
  int labourCostNpr = 4500,
  int partsCostNpr = 11500,
  int totalCostNpr = 16000,
  String createdAt = '2026-02-03T11:00:00Z',
}) {
  return {
    'id': id,
    'repair_request_id': quoteRequestId,
    'request_status': requestStatus,
    'status': status,
    'revision_no': revisionNo,
    'supersedes_quote': supersedesQuote,
    'revision_reason': revisionReason,
    'business': {
      'id': quoteBusinessId,
      'name': 'Himalaya Phone Care',
      'phone': '+9779812345678',
      'primary_area': _areaJson(),
    },
    'labour_cost_npr': labourCostNpr,
    'parts_cost_npr': partsCostNpr,
    'total_cost_npr': totalCostNpr,
    'part_quality': partQuality,
    'estimated_days_min': 1,
    'estimated_days_max': 3,
    'expires_at': '2026-02-17T11:00:00Z',
    'warranty_days': 90,
    'warranty_text': '90-day warranty on parts.',
    'notes': 'Price assumes the frame is not bent.',
    'conditions': 'Extra parts are quoted separately.',
    'viewed_at': null,
    'accepted_at': acceptedAt,
    'declined_at': null,
    'withdrawn_at': null,
    'share_phone': sharePhone,
    'contact_share_consent_at': contactShareConsentAt,
    'created_at': createdAt,
    'updated_at': createdAt,
  };
}

Map<String, dynamic> _shopQuoteJson({
  String id = shopQuoteId,
  String status = 'submitted',
  int revisionNo = 1,
  Map<String, dynamic>? supersedesQuote,
  String? revisionReason,
  bool sharePhone = false,
  String? acceptedAt,
  String? contactShareConsentAt,
  Map<String, dynamic>? customerContact,
  String requestStatus = 'submitted',
  int labourCostNpr = 4500,
  int partsCostNpr = 11500,
  int totalCostNpr = 16000,
}) {
  return {
    'id': id,
    'repair_request_id': quoteRequestId,
    'request': {
      'id': quoteRequestId,
      'status': requestStatus,
      'device_model': {
        'id': galaxyA15.id,
        'brand_id': galaxyA15.brandId,
        'brand_name': galaxyA15.brandName,
        'name': galaxyA15.name,
        'release_year': galaxyA15.releaseYear,
      },
      'custom_device_label': null,
      'repair_category': {
        'id': screenRepair.id,
        'name': screenRepair.name,
        'slug': screenRepair.slug,
      },
      'area': _areaJson(),
      'submitted_at': '2026-02-03T10:00:00Z',
      'expires_at': '2026-02-17T10:00:00Z',
    },
    'status': status,
    'revision_no': revisionNo,
    'supersedes_quote': supersedesQuote,
    'revision_reason': revisionReason,
    'labour_cost_npr': labourCostNpr,
    'parts_cost_npr': partsCostNpr,
    'total_cost_npr': totalCostNpr,
    'part_quality': 'refurbished',
    'estimated_days_min': 2,
    'estimated_days_max': 5,
    'expires_at': '2026-02-17T11:00:00Z',
    'warranty_days': 90,
    'warranty_text': '90-day warranty on parts.',
    'notes': 'Price assumes the frame is not bent.',
    'conditions': 'Extra parts are quoted separately.',
    'viewed_at': null,
    'accepted_at': acceptedAt,
    'declined_at': null,
    'withdrawn_at': null,
    'share_phone': sharePhone,
    'contact_share_consent_at': contactShareConsentAt,
    'created_at': '2026-02-03T11:00:00Z',
    'updated_at': '2026-02-03T11:00:00Z',
    'customer_contact': customerContact,
  };
}

Map<String, dynamic> _historyJson({
  String? fromStatus,
  String toStatus = 'submitted',
  String actor = 'shop',
  String? reason,
}) {
  return {
    'items': [
      {
        'id': '00000000-0000-0000-0000-000000000c01',
        'from_status': fromStatus,
        'to_status': toStatus,
        'actor': actor,
        'reason': reason,
        'created_at': '2026-02-03T11:00:00Z',
      },
    ],
    'total': 1,
    'limit': 50,
    'offset': 0,
  };
}

void main() {
  test(
    'fetchRequestQuotes sends paging and parses the comparison list',
    () async {
      final adapter = _RecordingAdapter(
        (options) async => _json({
          'items': [
            _customerQuoteJson(
              status: 'submitted',
              requestStatus: 'accepted',
              revisionNo: 2,
              supersedesQuote: {
                'id': acceptedQuoteId,
                'revision_no': 1,
                'status': 'accepted',
                'total_cost_npr': 16000,
              },
              revisionReason: 'Screen connector damage found.',
              partQuality: 'refurbished',
              labourCostNpr: 5000,
              partsCostNpr: 12000,
              totalCostNpr: 17000,
            ),
          ],
          'total': 1,
          'limit': 20,
          'offset': 5,
        }),
      );
      final repository = _repository(adapter);

      final page = await repository.fetchRequestQuotes(
        quoteRequestId,
        limit: 20,
        offset: 5,
      );

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/repair-requests/$quoteRequestId/quotes');
      expect(request.queryParameters, {'limit': 20, 'offset': 5});
      expect(page.total, 1);
      expect(page.limit, 20);
      expect(page.offset, 5);
      final quote = page.items.single;
      expect(quote.id, customerQuoteId);
      expect(quote.requestStatus, RepairRequestStatus.accepted);
      expect(quote.status, QuoteStatus.submitted);
      expect(quote.revisionNo, 2);
      expect(quote.isPendingRevision, isTrue);
      expect(quote.canAccept, isTrue);
      expect(quote.business.name, 'Himalaya Phone Care');
      expect(quote.business.primaryArea?.label, 'Thamel, Kathmandu');
      expect(quote.supersedesQuote?.id, acceptedQuoteId);
      expect(quote.supersedesQuote?.status, QuoteStatus.accepted);
      expect(quote.supersedesQuote?.totalCostNpr, 16000);
      expect(quote.revisionReason, 'Screen connector damage found.');
      expect(quote.partQuality, PartQuality.refurbished);
      expect(quote.totalCostNpr, 17000);
      expect(quote.expiresAt, DateTime.utc(2026, 2, 17, 11));
      expect(quote.sharePhone, isFalse);
    },
  );

  test('fetchCustomerQuote parses acceptance and consent state', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(
        _customerQuoteJson(
          status: 'accepted',
          requestStatus: 'accepted',
          sharePhone: true,
          acceptedAt: '2026-02-04T12:00:00Z',
          contactShareConsentAt: '2026-02-04T12:00:00Z',
        ),
      ),
    );
    final repository = _repository(adapter);

    final quote = await repository.fetchCustomerQuote(customerQuoteId);

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/quotes/$customerQuoteId');
    expect(quote.status, QuoteStatus.accepted);
    expect(quote.isAccepted, isTrue);
    expect(quote.canAccept, isFalse);
    expect(quote.sharePhone, isTrue);
    expect(quote.acceptedAt, DateTime.utc(2026, 2, 4, 12));
    expect(quote.contactShareConsentAt, DateTime.utc(2026, 2, 4, 12));
  });

  test('acceptQuote posts the explicit contact-sharing choice', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(
        _customerQuoteJson(
          status: 'accepted',
          requestStatus: 'accepted',
          sharePhone: true,
          acceptedAt: '2026-02-04T12:00:00Z',
          contactShareConsentAt: '2026-02-04T12:00:00Z',
        ),
      ),
    );
    final repository = _repository(adapter);

    final quote = await repository.acceptQuote(
      customerQuoteId,
      sharePhone: true,
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/quotes/$customerQuoteId/accept');
    expect(request.data, {'share_phone': true});
    expect(quote.status, QuoteStatus.accepted);
  });

  test(
    'declineQuote trims a provided reason and omits a blank reason',
    () async {
      final adapter = _RecordingAdapter(
        (options) async => _json(
          _customerQuoteJson(status: 'declined', requestStatus: 'submitted'),
        ),
      );
      final repository = _repository(adapter);

      await repository.declineQuote(customerQuoteId, reason: '  Too costly  ');

      expect(adapter.requests.last.method, 'POST');
      expect(adapter.requests.last.path, '/quotes/$customerQuoteId/decline');
      expect(adapter.requests.last.data, {'reason': 'Too costly'});

      await repository.declineQuote(customerQuoteId, reason: '   ');

      expect(adapter.requests.last.data, <String, dynamic>{});
    },
  );

  test('fetchQuoteHistory parses the append-only status timeline', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(
        _historyJson(
          fromStatus: 'accepted',
          toStatus: 'superseded',
          actor: 'system',
          reason: 'A revision was approved.',
        ),
      ),
    );
    final repository = _repository(adapter);

    final page = await repository.fetchQuoteHistory(customerQuoteId);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/quotes/$customerQuoteId/history');
    expect(adapter.requests.single.queryParameters, {'limit': 50, 'offset': 0});
    final entry = page.items.single;
    expect(entry.fromStatus, QuoteStatus.accepted);
    expect(entry.toStatus, QuoteStatus.superseded);
    expect(entry.actor, QuoteHistoryActor.system);
    expect(entry.reason, 'A revision was approved.');
    expect(entry.createdAt, DateTime.utc(2026, 2, 3, 11));
  });

  test('fetchPublicBusiness parses only public-safe shop fields', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json({
        'id': quoteBusinessId,
        'name': 'Himalaya Phone Care',
        'description': 'Screen and battery repairs in New Baneshwor.',
        'phone': '+9779812345678',
        'primary_area': {
          'id': baneshworShopArea.id,
          'district_id': baneshworShopArea.districtId,
          'district_name': baneshworShopArea.districtName,
          'name': baneshworShopArea.name,
        },
        'service_areas': [
          {
            'id': baneshworShopArea.id,
            'district_id': baneshworShopArea.districtId,
            'district_name': baneshworShopArea.districtName,
            'name': baneshworShopArea.name,
          },
          {
            'id': thamelShopArea.id,
            'district_id': thamelShopArea.districtId,
            'district_name': thamelShopArea.districtName,
            'name': thamelShopArea.name,
          },
        ],
        'repair_categories': [
          {
            'id': screenShopCategory.id,
            'name': screenShopCategory.name,
            'slug': screenShopCategory.slug,
          },
        ],
        'created_at': '2026-02-01T09:00:00Z',
      }),
    );
    final repository = _repository(adapter);

    final profile = await repository.fetchPublicBusiness(quoteBusinessId);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/businesses/$quoteBusinessId');
    expect(profile.name, 'Himalaya Phone Care');
    expect(profile.primaryArea?.label, 'New Baneshwor, Kathmandu');
    expect(profile.serviceAreas.map((item) => item.name), [
      'New Baneshwor',
      'Thamel',
    ]);
    expect(profile.repairCategories.single.name, 'Screen replacement');
    expect(profile.createdAt, DateTime.utc(2026, 2, 1, 9));
  });

  test(
    'submitQuote posts validated terms and omits blank optional fields',
    () async {
      final adapter = _RecordingAdapter(
        (options) async => _json(_shopQuoteJson(), statusCode: 201),
      );
      final repository = _repository(adapter);

      final input = const QuoteCreateInput(
        labourCostNpr: 4500,
        partsCostNpr: 11500,
        partQuality: PartQuality.originalServicePack,
        estimatedDaysMin: 1,
        estimatedDaysMax: 3,
        expiresInDays: 14,
        warrantyDays: 90,
        warrantyText: ' 90-day parts warranty ',
        notes: '   ',
        conditions: ' Extra parts quoted separately ',
      );

      final quote = await repository.submitQuote(
        requestId: quoteRequestId,
        input: input,
      );

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/shop/repair-requests/$quoteRequestId/quotes');
      expect(request.data, {
        'labour_cost_npr': 4500,
        'parts_cost_npr': 11500,
        'part_quality': 'original_service_pack',
        'estimated_days_min': 1,
        'estimated_days_max': 3,
        'expires_in_days': 14,
        'warranty_days': 90,
        'warranty_text': '90-day parts warranty',
        'conditions': 'Extra parts quoted separately',
      });
      expect(quote.id, shopQuoteId);
      expect(quote.request.deviceLabel, 'Samsung Galaxy A15');
      expect(quote.request.problemLabel, 'Screen replacement');
      expect(quote.request.areaLabel, 'Thamel, Kathmandu');
      expect(quote.partQuality, PartQuality.refurbished);
      expect(quote.canWithdraw, isTrue);
      expect(quote.canRevise, isTrue);
      expect(quote.customerContact, isNull);
    },
  );

  test(
    'fetchShopQuotes parses embedded request summary and consents',
    () async {
      final adapter = _RecordingAdapter(
        (options) async => _json({
          'items': [
            _shopQuoteJson(
              id: acceptedQuoteId,
              status: 'accepted',
              requestStatus: 'accepted',
              sharePhone: true,
              acceptedAt: '2026-02-04T12:00:00Z',
              contactShareConsentAt: '2026-02-04T12:00:00Z',
              customerContact: {
                'full_name': 'Sita Sharma',
                'phone': '+9779812345678',
              },
            ),
          ],
          'total': 70,
          'limit': 50,
          'offset': 0,
        }),
      );
      final repository = _repository(adapter);

      final page = await repository.fetchShopQuotes(limit: 50);
      final quote = page.items.single;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/shop/quotes');
      expect(request.queryParameters, {'limit': 50, 'offset': 0});
      expect(page.total, 70);
      expect(quote.status, QuoteStatus.accepted);
      expect(quote.isAccepted, isTrue);
      expect(quote.canRevise, isTrue);
      expect(quote.canWithdraw, isFalse);
      expect(quote.sharePhone, isTrue);
      expect(quote.customerContact?.fullName, 'Sita Sharma');
      expect(quote.customerContact?.phone, '+9779812345678');
      expect(quote.request.status, RepairRequestStatus.accepted);
    },
  );

  test('fetchShopQuote reads one shop-owned estimate', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_shopQuoteJson()),
    );
    final repository = _repository(adapter);

    final quote = await repository.fetchShopQuote(shopQuoteId);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/shop/quotes/$shopQuoteId');
    expect(quote.id, shopQuoteId);
  });

  test('withdrawShopQuote posts to the withdraw endpoint', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_shopQuoteJson(status: 'withdrawn')),
    );
    final repository = _repository(adapter);

    final quote = await repository.withdrawShopQuote(shopQuoteId);

    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/shop/quotes/$shopQuoteId/withdraw');
    expect(quote.status, QuoteStatus.withdrawn);
    expect(quote.canWithdraw, isFalse);
    expect(quote.canRevise, isFalse);
  });

  test('reviseShopQuote posts terms plus a trimmed mandatory reason', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(
        _shopQuoteJson(
          id: revisionQuoteId,
          revisionNo: 2,
          supersedesQuote: {
            'id': shopQuoteId,
            'revision_no': 1,
            'status': 'submitted',
            'total_cost_npr': 16000,
          },
          revisionReason: 'Connector damage found during inspection.',
          labourCostNpr: 5200,
          partsCostNpr: 11500,
          totalCostNpr: 16700,
        ),
        statusCode: 201,
      ),
    );
    final repository = _repository(adapter);

    final quote = await repository.reviseShopQuote(
      shopQuoteId,
      input: const QuoteCreateInput(
        labourCostNpr: 5200,
        partsCostNpr: 11500,
        partQuality: PartQuality.refurbished,
        estimatedDaysMin: 2,
        estimatedDaysMax: 5,
        expiresInDays: 10,
      ),
      reason: ' Connector damage found during inspection. ',
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/shop/quotes/$shopQuoteId/revisions');
    expect(request.data, {
      'labour_cost_npr': 5200,
      'parts_cost_npr': 11500,
      'part_quality': 'refurbished',
      'estimated_days_min': 2,
      'estimated_days_max': 5,
      'expires_in_days': 10,
      'reason': 'Connector damage found during inspection.',
    });
    expect(quote.id, revisionQuoteId);
    expect(quote.revisionNo, 2);
    expect(quote.supersedesQuote?.id, shopQuoteId);
    expect(quote.revisionReason, 'Connector damage found during inspection.');
  });

  test('fetchShopQuoteHistory uses the shop-scoped history route', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_historyJson(actor: 'customer')),
    );
    final repository = _repository(adapter);

    final page = await repository.fetchShopQuoteHistory(shopQuoteId, offset: 5);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/shop/quotes/$shopQuoteId/history');
    expect(adapter.requests.single.queryParameters, {'limit': 50, 'offset': 5});
    expect(page.items.single.fromStatus, isNull);
    expect(page.items.single.actor, QuoteHistoryActor.customer);
  });

  test(
    'repository maps errors and malformed bodies to safe failures',
    () async {
      Future<QuoteFailure> capture(String path, ResponseBody body) async {
        final repository = _repository(
          _RecordingAdapter((options) async => body),
        );
        try {
          if (path == 'accept') {
            await repository.acceptQuote(customerQuoteId, sharePhone: false);
          } else {
            await repository.fetchCustomerQuote(customerQuoteId);
          }
          fail('Expected a QuoteFailure');
        } on QuoteFailure catch (failure) {
          return failure;
        }
      }

      expect(
        await capture(
          'accept',
          _json({
            'type': 'urn:repairquote:error:validation-error',
            'errors': [
              {
                'field': 'phone',
                'code': 'required_for_consent',
                'message': 'Add a phone number.',
              },
            ],
          }, statusCode: 422),
        ),
        const QuoteFailure.phoneRequiredForConsent(),
      );
      expect(
        await capture(
          'accept',
          _json({
            'type': 'urn:repairquote:error:quote-not-acceptable',
          }, statusCode: 409),
        ),
        const QuoteFailure.notAcceptable(),
      );
      expect(
        await capture('quote', _json({'title': 'Not found'}, statusCode: 404)),
        const QuoteFailure.notFound(),
      );
      expect(
        await capture('quote', _json({'title': 'Forbidden'}, statusCode: 403)),
        const QuoteFailure.forbidden(),
      );
      expect(
        await capture('quote', _json(['not-an-object'])),
        const QuoteFailure.server(),
      );
      expect(
        await capture(
          'quote',
          _json({'title': 'Unavailable'}, statusCode: 503),
        ),
        const QuoteFailure.server(),
      );
    },
  );

  test('repository maps transport failures to network', () async {
    final repository = _repository(
      _RecordingAdapter(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
    );

    await expectLater(
      repository.fetchCustomerQuote(customerQuoteId),
      throwsA(isA<QuoteNetworkFailure>()),
    );
  });
}
