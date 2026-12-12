import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repairquote/features/auth/data/auth_interceptor.dart';
import 'package:repairquote/features/auth/data/auth_request_options.dart';
import 'package:repairquote/features/auth/data/auth_token_refresher.dart';
import 'package:repairquote/features/auth/data/auth_token_store.dart';

class MockAuthTokenRefresher extends Mock implements AuthTokenRefresher {}

class MockAuthTokenStore extends Mock implements AuthTokenStore {}

class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options, int call) handler;
  final List<RequestOptions> requests = [];
  final List<String?> authorizations = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    authorizations.add(options.headers['Authorization'] as String?);
    return handler(options, requests.length);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(String body, int statusCode) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Dio _dioWith(RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  late MockAuthTokenStore tokens;
  late MockAuthTokenRefresher refresher;

  setUp(() {
    tokens = MockAuthTokenStore();
    refresher = MockAuthTokenRefresher();
    when(() => tokens.hasRefreshToken).thenReturn(true);
  });

  test('a 401 is refreshed once and the request is retried', () async {
    var accessToken = 'old-access';
    when(() => tokens.accessToken).thenAnswer((_) => accessToken);
    when(() => refresher.refresh()).thenAnswer((_) async {
      accessToken = 'new-access';
      return true;
    });

    final adapter = RecordingAdapter((options, call) async {
      if (call == 1) {
        return _json('{"detail":"expired"}', 401);
      }
      return _json('{"user":{"id":"1"}}', 200);
    });
    final dio = _dioWith(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        tokens: tokens,
        refresher: refresher,
        retryRequest: (options) => dio.fetch<dynamic>(options),
      ),
    );

    final response = await dio.get<dynamic>('/auth/me');

    expect(response.statusCode, 200);
    expect(adapter.requests, hasLength(2));
    expect(
      adapter.requests.first.uri.toString(),
      'https://api.example.test/api/v1/auth/me',
    );
    expect(adapter.authorizations, ['Bearer old-access', 'Bearer new-access']);
    verify(() => refresher.refresh()).called(1);
  });

  test('public requests never attach a token or attempt a refresh', () async {
    when(() => tokens.accessToken).thenReturn('access-token');
    final adapter = RecordingAdapter(
      (options, call) async => _json('{"detail":"bad login"}', 401),
    );
    final dio = _dioWith(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        tokens: tokens,
        refresher: refresher,
        retryRequest: (options) => dio.fetch<dynamic>(options),
      ),
    );

    await expectLater(
      dio.post<dynamic>(
        '/auth/login',
        data: {'email': 'a@example.com'},
        options: Options(
          extra: const {skipAuthHeaderKey: true, skipAuthRefreshKey: true},
        ),
      ),
      throwsA(isA<DioException>()),
    );

    expect(adapter.requests, hasLength(1));
    expect(
      adapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
    verifyNever(() => refresher.refresh());
  });

  test(
    'a transient refresh failure is surfaced instead of a stale 401',
    () async {
      when(() => refresher.refresh()).thenAnswer((_) async => false);
      when(() => refresher.lastError).thenReturn(
        DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          type: DioExceptionType.connectionError,
        ),
      );

      final adapter = RecordingAdapter(
        (options, call) async => _json('{"detail":"expired"}', 401),
      );
      final dio = _dioWith(adapter);
      dio.interceptors.add(
        AuthInterceptor(
          tokens: tokens,
          refresher: refresher,
          retryRequest: (options) => dio.fetch<dynamic>(options),
        ),
      );

      await expectLater(
        dio.get<dynamic>('/auth/me'),
        throwsA(
          isA<DioException>()
              .having(
                (error) => error.type,
                'type',
                DioExceptionType.connectionError,
              )
              .having((error) => error.requestOptions.path, 'path', '/auth/me'),
        ),
      );

      expect(adapter.requests, hasLength(1));
      verify(() => refresher.refresh()).called(1);
    },
  );

  test('a 401 without a stored refresh token is not retried', () async {
    when(() => tokens.hasRefreshToken).thenReturn(false);
    final adapter = RecordingAdapter(
      (options, call) async => _json('{"detail":"expired"}', 401),
    );
    final dio = _dioWith(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        tokens: tokens,
        refresher: refresher,
        retryRequest: (options) => dio.fetch<dynamic>(options),
      ),
    );

    await expectLater(
      dio.get<dynamic>('/auth/me'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.requests, hasLength(1));
    verifyNever(() => refresher.refresh());
  });
}
