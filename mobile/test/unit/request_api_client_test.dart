import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/requests/data/request_api_client.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';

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

RequestApiClient _client(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8000/api/v1'))
    ..httpClientAdapter = adapter;
  return RequestApiClient(dio: dio);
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

Map<String, dynamic> _requestJson({
  String id = 'r1',
  String status = 'draft',
  String clientRequestId = 'client-1',
}) {
  return {
    'id': id,
    'client_request_id': clientRequestId,
    'status': status,
    'device_model': {
      'id': 'model-1',
      'brand_id': 'brand-1',
      'brand_name': 'Samsung',
      'name': 'Galaxy A15',
      'release_year': 2023,
    },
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
        'url': '/api/v1/repair-requests/r1/images/image-1',
      },
    ],
    'image_count': 1,
    'created_at': '2026-02-01T09:00:00Z',
    'updated_at': '2026-02-01T09:00:00Z',
    'submitted_at': status == 'submitted' ? '2026-02-01T10:00:00Z' : null,
    'cancelled_at': null,
    'expired_at': null,
    'expires_at': status == 'draft' ? null : '2026-02-15T10:00:00Z',
  };
}

void main() {
  test('draft creation sends only the known device choice', () async {
    late RequestOptions captured;
    final adapter = _RecordingAdapter((options) async {
      captured = options;
      return _json(_requestJson(), statusCode: 201);
    });
    final client = _client(adapter);

    final request = await client.createDraft(
      clientRequestId: 'client-1',
      deviceModelId: 'model-1',
    );

    expect(captured.method, 'POST');
    expect(captured.path, '/repair-requests');
    expect(captured.data, {
      'client_request_id': 'client-1',
      'device_model_id': 'model-1',
    });
    expect(request.deviceModel?.brandName, 'Samsung');
    expect(request.imageCount, 1);
  });

  test('request pages parse the owner-scoped envelope', () async {
    final adapter = _RecordingAdapter(
      (options) async => _json({
        'items': [_requestJson(status: 'submitted')],
        'total': 1,
        'limit': 50,
        'offset': 0,
      }),
    );
    final client = _client(adapter);

    final page = await client.fetchRequests(
      status: RepairRequestStatus.submitted,
    );

    expect(adapter.requests.single.queryParameters['status'], 'submitted');
    expect(page.items.single.status, RepairRequestStatus.submitted);
    expect(page.items.single.area?.label, 'Thamel, Kathmandu');
    expect(page.total, 1);
  });

  test('image reads strip the API base path from response URLs', () async {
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
      '/api/v1/repair-requests/r1/images/image-1',
    );

    expect(bytes, const [1, 2, 3]);
    expect(adapter.requests.single.path, '/repair-requests/r1/images/image-1');
    expect(adapter.requests.single.headers['Accept'], 'image/jpeg');
  });

  test('image deletion uses the owner-scoped image path', () async {
    final adapter = _RecordingAdapter(
      (options) async => ResponseBody.fromString('', 204),
    );
    final client = _client(adapter);

    await client.deleteImage('r1', 'image-1');

    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, '/repair-requests/r1/images/image-1');
  });
}
