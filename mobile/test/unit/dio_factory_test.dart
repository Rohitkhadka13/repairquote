import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/app/config/app_config.dart';
import 'package:repairquote/core/network/dio_factory.dart';

void main() {
  test('Dio uses the configured API base URL and bounded timeouts', () {
    final config = AppConfig.parse(
      apiBaseUrl: 'https://api.example.com/api/v1',
      environmentName: 'staging',
    );

    final dio = createDio(config);
    addTearDown(() => dio.close(force: true));

    expect(dio.options.baseUrl, 'https://api.example.com/api/v1');
    expect(dio.options.connectTimeout, const Duration(seconds: 10));
    expect(dio.options.receiveTimeout, const Duration(seconds: 20));
    expect(dio.options.sendTimeout, const Duration(seconds: 20));
    expect(dio.options.headers['Accept'], 'application/json');
  });
}
