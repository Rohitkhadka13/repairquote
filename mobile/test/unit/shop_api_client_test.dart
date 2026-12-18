import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/data/shop_api_client.dart';
import 'package:repairquote/features/shop/data/shop_repository_impl.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';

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

ShopApiClient _client(_RecordingAdapter adapter) {
  return ShopApiClient(dio: _dio(adapter));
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

Map<String, dynamic> _businessJson({
  String status = 'pending',
  String? approvedAt,
}) {
  return {
    'id': businessId,
    'name': 'Himalaya Phone Care',
    'description': 'Screen and battery repairs.',
    'phone': '+9779812345678',
    'status': status,
    'location': {
      'id': shopLocationId,
      'area': {
        'id': baneshworShopArea.id,
        'district_id': baneshworShopArea.districtId,
        'district_name': baneshworShopArea.districtName,
        'name': baneshworShopArea.name,
      },
      'address_line': 'Near Baneshwor Chowk',
      'landmark': 'Opposite the bank',
      'is_primary': true,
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
    'updated_at': '2026-02-01T09:00:00Z',
    'approved_at': approvedAt,
  };
}

Map<String, dynamic> _shopRequestJson({
  String id = shopRequestId,
  String status = 'submitted',
}) {
  return {
    'id': id,
    'status': status,
    'device_model': {
      'id': 'model-1',
      'brand_id': 'brand-1',
      'brand_name': 'Samsung',
      'name': 'Galaxy A15',
      'release_year': 2023,
    },
    'custom_device_label': null,
    'repair_category': {
      'id': 'category-1',
      'name': 'Screen replacement',
      'slug': 'screen-replacement',
    },
    'description': 'Cracked screen.',
    'area': {
      'id': 'area-1',
      'district_id': 'district-1',
      'district_name': 'Kathmandu',
      'name': 'Thamel',
    },
    'images': [
      {
        'id': 'image-1',
        'content_type': 'image/jpeg',
        'byte_size': 1234,
        'width': 1600,
        'height': 1200,
        'created_at': '2026-02-01T09:00:00Z',
        'url': '/api/v1/shop/repair-requests/$id/images/image-1',
      },
    ],
    'image_count': 1,
    'submitted_at': '2026-02-01T10:00:00Z',
    'expires_at': '2026-02-15T10:00:00Z',
  };
}

void main() {
  test('fetchBusiness reads the owner-scoped shop profile', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(
        _businessJson(status: 'active', approvedAt: '2026-02-02T09:00:00Z'),
      ),
    );
    final client = _client(adapter);

    final business = await client.fetchBusiness();

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/shop/business');
    expect(business.id, businessId);
    expect(business.status, BusinessStatus.active);
    expect(business.approvedAt, isNotNull);
    expect(business.primaryAreaLabel, 'New Baneshwor, Kathmandu');
    expect(business.serviceAreas, hasLength(2));
    expect(business.repairCategories.single.name, 'Screen replacement');
  });

  test('createBusiness posts all onboarding fields together', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_businessJson(), statusCode: 201),
    );
    final client = _client(adapter);

    final business = await client.createBusiness(
      input: ShopBusinessInput(
        name: 'Himalaya Phone Care',
        description: 'Screen and battery repairs.',
        phone: '9812345678',
        areaId: baneshworShopArea.id,
        addressLine: 'Near Baneshwor Chowk',
        landmark: 'Opposite the bank',
      ),
      serviceAreaIds: [baneshworShopArea.id, thamelShopArea.id],
      repairCategoryIds: [screenShopCategory.id],
    );

    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/businesses');
    expect(adapter.requests.single.data, {
      'name': 'Himalaya Phone Care',
      'description': 'Screen and battery repairs.',
      'phone': '9812345678',
      'area_id': baneshworShopArea.id,
      'address_line': 'Near Baneshwor Chowk',
      'landmark': 'Opposite the bank',
      'service_area_ids': [baneshworShopArea.id, thamelShopArea.id],
      'repair_category_ids': [screenShopCategory.id],
    });
    expect(business.status, BusinessStatus.pending);
  });

  test('createBusiness omits blank optional fields', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_businessJson(), statusCode: 201),
    );
    final client = _client(adapter);

    await client.createBusiness(
      input: ShopBusinessInput(
        name: 'Himalaya Phone Care',
        phone: '9812345678',
        areaId: baneshworShopArea.id,
      ),
      serviceAreaIds: [baneshworShopArea.id],
      repairCategoryIds: [screenShopCategory.id],
    );

    final data = adapter.requests.single.data as Map<String, dynamic>;
    expect(data.containsKey('description'), isFalse);
    expect(data.containsKey('address_line'), isFalse);
    expect(data.containsKey('landmark'), isFalse);
  });

  test('updateBusiness patches editable profile fields', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_businessJson()),
    );
    final client = _client(adapter);

    await client.updateBusiness(
      ShopBusinessInput(
        name: 'Updated Shop',
        phone: '9812345678',
        areaId: baneshworShopArea.id,
      ),
    );

    expect(adapter.requests.single.method, 'PATCH');
    expect(adapter.requests.single.path, '/shop/business');
    expect(adapter.requests.single.data, {
      'name': 'Updated Shop',
      'description': null,
      'phone': '9812345678',
      'area_id': baneshworShopArea.id,
      'address_line': null,
      'landmark': null,
    });
  });

  test('replaceRepairCategories puts the selected category ids', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_businessJson()),
    );
    final client = _client(adapter);

    await client.replaceRepairCategories([screenShopCategory.id]);

    expect(adapter.requests.single.method, 'PUT');
    expect(adapter.requests.single.path, '/shop/business/categories');
    expect(adapter.requests.single.data, {
      'repair_category_ids': [screenShopCategory.id],
    });
  });

  test('replaceServiceAreas puts the selected area ids', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_businessJson()),
    );
    final client = _client(adapter);

    await client.replaceServiceAreas([baneshworShopArea.id, thamelShopArea.id]);

    expect(adapter.requests.single.method, 'PUT');
    expect(adapter.requests.single.path, '/shop/business/service-areas');
    expect(adapter.requests.single.data, {
      'service_area_ids': [baneshworShopArea.id, thamelShopArea.id],
    });
  });

  test('fetchInbox reads the eligible request page', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json({
        'items': [_shopRequestJson()],
        'total': 3,
        'limit': 50,
        'offset': 0,
      }),
    );
    final client = _client(adapter);

    final page = await client.fetchInbox(limit: 50, offset: 0);
    final request = page.items.single;

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/shop/repair-requests');
    expect(adapter.requests.single.queryParameters, {'limit': 50, 'offset': 0});
    expect(page.total, 3);
    expect(request.status, RepairRequestStatus.submitted);
    expect(request.deviceLabel, 'Samsung Galaxy A15');
    expect(request.problemLabel, 'Screen replacement');
    expect(request.areaLabel, 'Thamel, Kathmandu');
    expect(request.images.single.url, contains('/shop/repair-requests/'));
  });

  test('fetchRequest reads one eligible request', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json(_shopRequestJson()),
    );
    final client = _client(adapter);

    final request = await client.fetchRequest(shopRequestId);

    expect(adapter.requests.single.method, 'GET');
    expect(
      adapter.requests.single.path,
      '/shop/repair-requests/$shopRequestId',
    );
    expect(request.id, shopRequestId);
    expect(request.description, 'Cracked screen.');
  });

  test('shop images load through the authenticated API path', () async {
    final adapter = _RecordingAdapter(
      (options) async => ResponseBody.fromBytes(
        const [1, 2, 3],
        200,
        headers: {
          Headers.contentTypeHeader: ['image/jpeg'],
        },
      ),
    );
    final client = _client(adapter);

    final bytes = await client.loadImage(
      '/api/v1/shop/repair-requests/$shopRequestId/images/image-1',
    );

    expect(bytes, const [1, 2, 3]);
    expect(
      adapter.requests.single.path,
      '/shop/repair-requests/$shopRequestId/images/image-1',
    );
    expect(adapter.requests.single.headers['Accept'], 'image/jpeg');
  });

  test('repository returns null for an expected 404 shop profile', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json({'title': 'Not found'}, statusCode: 404),
    );
    final repository = ShopRepositoryImpl(
      client: ShopApiClient(dio: _dio(adapter)),
    );

    expect(await repository.fetchBusiness(), isNull);
  });

  test(
    'repository maps errors and malformed bodies to safe failures',
    () async {
      final notFound = ShopRepositoryImpl(
        client: ShopApiClient(
          dio: _dio(
            _RecordingAdapter(
              (options) async => _json({
                'items': <Object>[],
                'total': 0,
                'limit': 50,
                'offset': 0,
              }),
            ),
          ),
        ),
      );
      expect(notFound.fetchInbox(), completes);

      final forbidden = ShopRepositoryImpl(
        client: ShopApiClient(
          dio: _dio(
            _RecordingAdapter(
              (options) async => _json({'title': 'Forbidden'}, statusCode: 403),
            ),
          ),
        ),
      );
      await expectLater(
        forbidden.fetchInbox(),
        throwsA(isA<ShopForbiddenFailure>()),
      );

      final malformed = ShopRepositoryImpl(
        client: ShopApiClient(
          dio: _dio(
            _RecordingAdapter((options) async => _json(['not-an-object'])),
          ),
        ),
      );
      await expectLater(
        malformed.fetchInbox(),
        throwsA(isA<ShopServerFailure>()),
      );
    },
  );
}
