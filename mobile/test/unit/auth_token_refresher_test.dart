import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repairquote/features/auth/data/auth_api_client.dart';
import 'package:repairquote/features/auth/data/auth_token_refresher.dart';
import 'package:repairquote/features/auth/data/auth_token_store.dart';
import 'package:repairquote/features/auth/data/dto/auth_response_dto.dart';
import 'package:repairquote/features/auth/data/dto/user_dto.dart';
import 'package:repairquote/features/auth/domain/auth_session_events.dart';

class MockAuthApiClient extends Mock implements AuthApiClient {}

class MockAuthTokenStore extends Mock implements AuthTokenStore {}

AuthResponseDto _response({
  String accessToken = 'new-access',
  String refreshToken = 'new-refresh',
}) {
  return AuthResponseDto(
    accessToken: accessToken,
    tokenType: 'bearer',
    expiresIn: 900,
    refreshToken: refreshToken,
    refreshExpiresIn: 2_592_000,
    user: UserDto(
      id: '00000000-0000-0000-0000-000000000001',
      fullName: 'Sita Sharma',
      email: 'sita@example.com',
      phone: '+9779812345678',
      status: 'active',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );
}

DioException _unauthorizedRefresh() {
  final options = RequestOptions(path: '/auth/refresh');
  return DioException(
    requestOptions: options,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: 401,
      data: {'detail': 'Your session has expired. Sign in again.'},
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  late MockAuthApiClient client;
  late MockAuthTokenStore tokens;
  late AuthSessionEvents events;
  late AuthTokenRefresher refresher;

  setUp(() {
    client = MockAuthApiClient();
    tokens = MockAuthTokenStore();
    events = AuthSessionEvents();
    refresher = AuthTokenRefresher(
      client: client,
      tokens: tokens,
      events: events,
    );
    when(() => tokens.refreshToken).thenReturn('stored-refresh');
  });

  tearDown(() => events.dispose());

  test('concurrent 401 responses share one refresh request', () async {
    final completer = Completer<AuthResponseDto>();
    when(
      () => client.refresh('stored-refresh'),
    ).thenAnswer((_) => completer.future);
    when(
      () => tokens.save(accessToken: 'new-access', refreshToken: 'new-refresh'),
    ).thenAnswer((_) async {});

    final first = refresher.refresh();
    final second = refresher.refresh();

    completer.complete(_response());
    final results = await Future.wait([first, second]);

    expect(results, [true, true]);
    expect(refresher.lastError, isNull);
    verify(() => client.refresh('stored-refresh')).called(1);
    verify(
      () => tokens.save(accessToken: 'new-access', refreshToken: 'new-refresh'),
    ).called(1);
  });

  test('a rejected refresh clears tokens and publishes expiry', () async {
    when(
      () => client.refresh('stored-refresh'),
    ).thenThrow(_unauthorizedRefresh());
    when(() => tokens.clear()).thenAnswer((_) async {});

    final expired = <void>[];
    final subscription = events.expired.listen(expired.add);
    addTearDown(subscription.cancel);

    final result = await refresher.refresh();
    await Future<void>.delayed(Duration.zero);

    expect(result, isFalse);
    expect(refresher.lastError, isNotNull);
    verify(() => tokens.clear()).called(1);
    expect(expired, hasLength(1));
  });

  test('a network failure keeps the session for a later retry', () async {
    when(() => client.refresh('stored-refresh')).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/auth/refresh'),
        type: DioExceptionType.connectionError,
      ),
    );

    final expired = <void>[];
    final subscription = events.expired.listen(expired.add);
    addTearDown(subscription.cancel);

    final result = await refresher.refresh();
    await Future<void>.delayed(Duration.zero);

    expect(result, isFalse);
    expect(refresher.lastError?.type, DioExceptionType.connectionError);
    verifyNever(() => tokens.clear());
    expect(expired, isEmpty);
  });

  test('refresh without a stored token does nothing', () async {
    when(() => tokens.refreshToken).thenReturn(null);

    expect(await refresher.refresh(), isFalse);
    verifyNever(() => client.refresh(any()));
  });
}
