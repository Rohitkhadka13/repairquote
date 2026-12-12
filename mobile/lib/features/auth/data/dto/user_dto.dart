import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/auth_user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

/// Wire representation of a user. Field names mirror the API.
@freezed
abstract class UserDto with _$UserDto {
  const factory UserDto({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
    required String email,
    String? phone,
    required String status,
    @JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);
}

extension UserDtoMapper on UserDto {
  AuthUser toEntity() {
    return AuthUser(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      status: status,
      emailVerifiedAt: emailVerifiedAt,
      createdAt: createdAt,
    );
  }
}
