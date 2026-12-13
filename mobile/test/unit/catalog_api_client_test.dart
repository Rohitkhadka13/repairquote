import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/auth/data/auth_request_options.dart';
import 'package:repairquote/features/catalog/data/catalog_api_client.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.body);

  final String body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

CatalogApiClient _client(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8000/api/v1'))
    ..httpClientAdapter = adapter;
  return CatalogApiClient(dio: dio);
}

void main() {
  test('brand reads are public and parse the page envelope', () async {
    final adapter = _RecordingAdapter(
      '{"items":[{"id":"b1","name":"Samsung","slug":"samsung"}],'
      '"total":1,"limit":50,"offset":0}',
    );

    final page = await _client(adapter).fetchBrands();

    expect(page.total, 1);
    expect(page.items.single.name, 'Samsung');
    final request = adapter.requests.single;
    expect(request.path, '/catalog/brands');
    expect(request.queryParameters['limit'], 50);
    expect(request.extra[skipAuthHeaderKey], isTrue);
    expect(request.extra[skipAuthRefreshKey], isTrue);
  });

  test('model search trims the query and includes filters', () async {
    final adapter = _RecordingAdapter(
      '{"items":[{"id":"m1","brand_id":"b1","brand_name":"Samsung",'
      '"name":"Galaxy A15","release_year":2023}],'
      '"total":1,"limit":50,"offset":0}',
    );

    final page = await _client(
      adapter,
    ).searchModels(brandId: 'b1', query: '  a15 ');

    expect(page.items.single.brandName, 'Samsung');
    expect(page.items.single.releaseYear, 2023);
    final request = adapter.requests.single;
    expect(request.path, '/catalog/models');
    expect(request.queryParameters['brand_id'], 'b1');
    expect(request.queryParameters['q'], 'a15');
    expect(request.extra[skipAuthHeaderKey], isTrue);
  });

  test('an empty model query omits the q parameter', () async {
    final adapter = _RecordingAdapter(
      '{"items":[],"total":0,"limit":50,"offset":0}',
    );

    await _client(adapter).searchModels(brandId: 'b1', query: '   ');

    expect(adapter.requests.single.queryParameters.containsKey('q'), isFalse);
  });

  test('area reads require and send the district id', () async {
    final adapter = _RecordingAdapter(
      '{"items":[{"id":"a1","district_id":"d1","name":"Thamel"}],'
      '"total":1,"limit":50,"offset":0}',
    );

    final page = await _client(adapter).fetchAreas(districtId: 'd1');

    expect(page.items.single.name, 'Thamel');
    final request = adapter.requests.single;
    expect(request.path, '/catalog/areas');
    expect(request.queryParameters['district_id'], 'd1');
  });

  test('a malformed page throws a format error', () async {
    final adapter = _RecordingAdapter(
      '{"items":[],"total":"many","limit":50,"offset":0}',
    );

    expect(
      () => _client(adapter).fetchBrands(),
      throwsA(isA<FormatException>()),
    );
  });
}
