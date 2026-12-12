import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

/// The signed-in user as exposed by the API.
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String fullName,
    required String email,
    String? phone,
    required String status,
    DateTime? emailVerifiedAt,
    required DateTime createdAt,
  }) = _AuthUser;
}
