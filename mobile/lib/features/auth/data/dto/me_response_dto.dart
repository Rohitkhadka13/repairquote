import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_dto.dart';

part 'me_response_dto.freezed.dart';
part 'me_response_dto.g.dart';

/// Response from `GET /auth/me`.
@freezed
abstract class MeResponseDto with _$MeResponseDto {
  const factory MeResponseDto({required UserDto user}) = _MeResponseDto;

  factory MeResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MeResponseDtoFromJson(json);
}
