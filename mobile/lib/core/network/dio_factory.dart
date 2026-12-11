import 'package:dio/dio.dart';

import '../../app/config/app_config.dart';

/// Builds the shared API client. Authentication and refresh interceptors are
/// added with the auth feature in Stage 2.
Dio createDio(AppConfig config) {
  return Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl.toString(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
      responseType: ResponseType.json,
    ),
  );
}
