import 'package:freezed_annotation/freezed_annotation.dart';

import 'auth_user.dart';

part 'auth_session.freezed.dart';

/// A token pair plus the user it belongs to.
///
/// The refresh token is persisted by the repository. The access token lives
/// only in memory.
@freezed
abstract class AuthSession with _$AuthSession {
  const factory AuthSession({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
    required int refreshExpiresIn,
    required AuthUser user,
  }) = _AuthSession;
}
