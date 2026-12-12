import 'package:dio/dio.dart';

import 'auth_request_options.dart';
import 'dto/auth_response_dto.dart';
import 'dto/me_response_dto.dart';

/// Thin HTTP client for the authentication endpoints.
///
/// Login, registration, and refresh use a public request profile: no access
/// token is attached and a 401 must never trigger another refresh.
class AuthApiClient {
  AuthApiClient({
    required Dio dio,
    required Dio refreshDio,
    String clientPlatform = 'android',
  }) : _dio = dio,
       _refreshDio = refreshDio,
       _clientPlatform = clientPlatform;

  final Dio _dio;
  final Dio _refreshDio;
  final String _clientPlatform;

  Options get _publicOptions => Options(
    headers: {'X-Client-Platform': _clientPlatform},
    extra: const {skipAuthHeaderKey: true, skipAuthRefreshKey: true},
  );

  Options get _authenticatedOptions =>
      Options(headers: {'X-Client-Platform': _clientPlatform});

  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<dynamic>(
      '/auth/login',
      data: {'email': email, 'password': password},
      options: _publicOptions,
    );
    return _authResponse(response);
  }

  Future<AuthResponseDto> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await _dio.post<dynamic>(
      '/auth/register',
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      },
      options: _publicOptions,
    );
    return _authResponse(response);
  }

  /// Refreshes over a Dio instance without the auth interceptor.
  Future<AuthResponseDto> refresh(String refreshToken) async {
    final response = await _refreshDio.post<dynamic>(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
      options: _publicOptions,
    );
    return _authResponse(response);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post<void>(
      '/auth/logout',
      data: {'refresh_token': refreshToken},
      options: _publicOptions,
    );
  }

  Future<void> logoutAll() async {
    await _dio.post<void>('/auth/logout-all', options: _authenticatedOptions);
  }

  Future<MeResponseDto> me() async {
    final response = await _dio.get<dynamic>('/auth/me');
    final data = response.data;
    if (data is! Map) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
    return MeResponseDto.fromJson(Map<String, dynamic>.from(data));
  }

  AuthResponseDto _authResponse(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
    return AuthResponseDto.fromJson(Map<String, dynamic>.from(data));
  }
}
