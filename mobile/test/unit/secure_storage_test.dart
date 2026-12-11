import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repairquote/core/storage/secure_storage.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage storage;
  late FlutterSecureStorageAdapter adapter;

  setUp(() {
    storage = MockFlutterSecureStorage();
    adapter = FlutterSecureStorageAdapter(storage: storage);
  });

  test('read forwards the key', () async {
    when(
      () => storage.read(key: 'refresh_token'),
    ).thenAnswer((_) async => 'secret');

    expect(await adapter.read('refresh_token'), 'secret');
    verify(() => storage.read(key: 'refresh_token')).called(1);
  });

  test('write stores the value', () async {
    when(
      () => storage.write(key: 'refresh_token', value: 'secret'),
    ).thenAnswer((_) async {});

    await adapter.write('refresh_token', 'secret');

    verify(
      () => storage.write(key: 'refresh_token', value: 'secret'),
    ).called(1);
  });

  test('delete removes the key', () async {
    when(() => storage.delete(key: 'refresh_token')).thenAnswer((_) async {});

    await adapter.delete('refresh_token');

    verify(() => storage.delete(key: 'refresh_token')).called(1);
  });

  test('clear removes all stored values', () async {
    when(storage.deleteAll).thenAnswer((_) async {});

    await adapter.clear();

    verify(storage.deleteAll).called(1);
  });
}
