import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repairquote/core/storage/secure_storage.dart';
import 'package:repairquote/features/auth/data/auth_token_store.dart';

class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late MockSecureStorage storage;
  late AuthTokenStore tokens;

  setUp(() {
    storage = MockSecureStorage();
    tokens = AuthTokenStore(storage: storage);
  });

  test(
    'save keeps the access token in memory and persists only the refresh',
    () async {
      when(
        () => storage.write('auth.refresh_token', 'refresh-token'),
      ).thenAnswer((_) async {});

      await tokens.save(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      );

      expect(tokens.accessToken, 'access-token');
      expect(tokens.refreshToken, 'refresh-token');
      expect(tokens.hasRefreshToken, isTrue);
      verify(
        () => storage.write('auth.refresh_token', 'refresh-token'),
      ).called(1);
      verifyNever(() => storage.write('auth.access_token', any()));
    },
  );

  test('load restores only the refresh token', () async {
    when(
      () => storage.read('auth.refresh_token'),
    ).thenAnswer((_) async => 'stored-refresh-token');

    final loaded = await tokens.load();

    expect(loaded, 'stored-refresh-token');
    expect(tokens.refreshToken, 'stored-refresh-token');
    expect(tokens.accessToken, isNull);
  });

  test('clear removes both tokens', () async {
    when(
      () => storage.write('auth.refresh_token', 'refresh-token'),
    ).thenAnswer((_) async {});
    when(() => storage.delete('auth.refresh_token')).thenAnswer((_) async {});
    await tokens.save(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
    );

    await tokens.clear();

    expect(tokens.accessToken, isNull);
    expect(tokens.refreshToken, isNull);
    expect(tokens.hasRefreshToken, isFalse);
    verify(() => storage.delete('auth.refresh_token')).called(1);
  });
}
