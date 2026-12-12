import '../../../core/storage/secure_storage.dart';

/// Keeps the access token in memory and the refresh token in secure storage.
class AuthTokenStore {
  AuthTokenStore({
    required SecureStorage storage,
    String refreshTokenKey = defaultRefreshTokenKey,
  }) : _storage = storage,
       _refreshTokenKey = refreshTokenKey;

  static const String defaultRefreshTokenKey = 'auth.refresh_token';

  final SecureStorage _storage;
  final String _refreshTokenKey;

  String? _accessToken;
  String? _refreshToken;

  String? get accessToken => _accessToken;

  String? get refreshToken => _refreshToken;

  bool get hasRefreshToken =>
      _refreshToken != null && _refreshToken!.isNotEmpty;

  /// Loads the persisted refresh token. The access token is never persisted.
  Future<String?> load() async {
    _refreshToken = await _storage.read(_refreshTokenKey);
    return _refreshToken;
  }

  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _storage.write(_refreshTokenKey, refreshToken);
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(_refreshTokenKey);
  }
}
