import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/app/config/app_config.dart';

void main() {
  group('AppConfig.parse', () {
    test('accepts an absolute development URL and normalizes the path', () {
      final config = AppConfig.parse(
        apiBaseUrl: 'http://10.0.2.2:8000/api/v1/',
      );

      expect(config.apiBaseUrl.toString(), 'http://10.0.2.2:8000/api/v1');
      expect(config.environment, AppEnvironment.development);
    });

    test('accepts a named staging environment', () {
      final config = AppConfig.parse(
        apiBaseUrl: 'https://staging.example.com/api/v1',
        environmentName: 'staging',
      );

      expect(config.environment, AppEnvironment.staging);
    });

    test('rejects a relative URL', () {
      expect(() => AppConfig.parse(apiBaseUrl: '/api/v1'), throwsArgumentError);
    });

    test('rejects an unsupported scheme', () {
      expect(
        () => AppConfig.parse(apiBaseUrl: 'ftp://example.com/api/v1'),
        throwsArgumentError,
      );
    });

    test('rejects query strings and fragments', () {
      expect(
        () => AppConfig.parse(apiBaseUrl: 'https://example.com/api?x=1'),
        throwsArgumentError,
      );
      expect(
        () => AppConfig.parse(apiBaseUrl: 'https://example.com/api#section'),
        throwsArgumentError,
      );
    });

    test('rejects HTTP for release builds', () {
      expect(
        () => AppConfig.parse(
          apiBaseUrl: 'http://example.com/api/v1',
          isRelease: true,
        ),
        throwsArgumentError,
      );
    });

    test('rejects an unknown environment', () {
      expect(
        () => AppConfig.parse(
          apiBaseUrl: 'https://example.com/api/v1',
          environmentName: 'qa',
        ),
        throwsArgumentError,
      );
    });
  });
}
