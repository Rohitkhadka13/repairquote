import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notification_models.dart';

part 'notification_dtos.freezed.dart';
part 'notification_dtos.g.dart';

@freezed
abstract class NotificationDto with _$NotificationDto {
  const factory NotificationDto({
    required String id,
    required String type,
    required String title,
    required String body,
    @Default(<String, dynamic>{}) Map<String, dynamic> data,
    @JsonKey(name: 'read_at') DateTime? readAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _NotificationDto;

  factory NotificationDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationDtoFromJson(json);
}

extension NotificationDtoMapper on NotificationDto {
  AppNotification toEntity() => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    data: data,
    readAt: readAt,
    createdAt: createdAt,
  );
}

@freezed
abstract class NotificationListDto with _$NotificationListDto {
  const factory NotificationListDto({
    required List<NotificationDto> items,
    required int total,
    required int limit,
    required int offset,
    @JsonKey(name: 'unread_count') required int unreadCount,
  }) = _NotificationListDto;

  factory NotificationListDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationListDtoFromJson(json);
}
