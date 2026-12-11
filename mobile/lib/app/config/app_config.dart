import 'package:flutter/foundation.dart';

/// Named environments that can be supplied at build time.
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment parse(String value) {
    for (final environment in AppEnvironment.values) {
      if (environment.name == value) {
        return environment;
      }
    }
    throw ArgumentError.value(
      value,
      'environmentName',
      'Unknown app environment',
    );
  }
}

/// Runtime configuration supplied with `--dart-define`.
@immutable
class AppConfig {
  const AppConfig({required this.apiBaseUrl, required this.environment});

  /// Reads configuration from the compile-time environment.
  ///
  /// The default API URL points at the host machine from the Android emulator.
  factory AppConfig.fromEnvironment() {
    return AppConfig.parse(
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: _defaultApiBaseUrl,
      ),
      environmentName: const String.fromEnvironment(
        'APP_ENV',
        defaultValue: 'development',
      ),
      isRelease: kReleaseMode,
    );
  }

  /// Parses and validates configuration values.
  ///
  /// Release builds must use HTTPS; debug builds may use HTTP for the local
  /// emulator or a local development tunnel.
  factory AppConfig.parse({
    required String apiBaseUrl,
    String environmentName = 'development',
    bool isRelease = false,
  }) {
    final uri = Uri.tryParse(apiBaseUrl.trim());
    final hasSupportedScheme =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');

    if (uri == null ||
        !uri.hasScheme ||
        !hasSupportedScheme ||
        uri.host.isEmpty) {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'Must be an absolute HTTP or HTTPS URL',
      );
    }
    if (uri.hasQuery || uri.hasFragment) {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'Must not contain a query string or fragment',
      );
    }
    if (isRelease && uri.scheme != 'https') {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'Release builds require an HTTPS URL',
      );
    }

    final normalizedPath = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;

    return AppConfig(
      apiBaseUrl: uri.replace(path: normalizedPath),
      environment: AppEnvironment.parse(environmentName),
    );
  }

  static const String _defaultApiBaseUrl = 'http://10.0.2.2:8000/api/v1';

  final Uri apiBaseUrl;
  final AppEnvironment environment;
}
