import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../catalog/domain/catalog_models.dart';
import '../../domain/request_models.dart';

part 'request_dtos.freezed.dart';
part 'request_dtos.g.dart';

@freezed
abstract class RequestDeviceDto with _$RequestDeviceDto {
  const factory RequestDeviceDto({
    required String id,
    @JsonKey(name: 'brand_id') required String brandId,
    @JsonKey(name: 'brand_name') required String brandName,
    required String name,
    @JsonKey(name: 'release_year') int? releaseYear,
  }) = _RequestDeviceDto;

  factory RequestDeviceDto.fromJson(Map<String, dynamic> json) =>
      _$RequestDeviceDtoFromJson(json);
}

extension RequestDeviceDtoMapper on RequestDeviceDto {
  DeviceModel toEntity() => DeviceModel(
    id: id,
    brandId: brandId,
    brandName: brandName,
    name: name,
    releaseYear: releaseYear,
  );
}

@freezed
abstract class RequestCategoryDto with _$RequestCategoryDto {
  const factory RequestCategoryDto({
    required String id,
    required String name,
    required String slug,
  }) = _RequestCategoryDto;

  factory RequestCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$RequestCategoryDtoFromJson(json);
}

extension RequestCategoryDtoMapper on RequestCategoryDto {
  RepairCategory toEntity() => RepairCategory(id: id, name: name, slug: slug);
}

@freezed
abstract class RequestAreaDto with _$RequestAreaDto {
  const factory RequestAreaDto({
    required String id,
    @JsonKey(name: 'district_id') required String districtId,
    @JsonKey(name: 'district_name') required String districtName,
    required String name,
  }) = _RequestAreaDto;

  factory RequestAreaDto.fromJson(Map<String, dynamic> json) =>
      _$RequestAreaDtoFromJson(json);
}

extension RequestAreaDtoMapper on RequestAreaDto {
  RequestArea toEntity() => RequestArea(
    id: id,
    districtId: districtId,
    districtName: districtName,
    name: name,
  );
}

@freezed
abstract class RequestImageDto with _$RequestImageDto {
  const factory RequestImageDto({
    required String id,
    required String url,
    @JsonKey(name: 'content_type') required String contentType,
    @JsonKey(name: 'byte_size') required int byteSize,
    required int width,
    required int height,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _RequestImageDto;

  factory RequestImageDto.fromJson(Map<String, dynamic> json) =>
      _$RequestImageDtoFromJson(json);
}

extension RequestImageDtoMapper on RequestImageDto {
  RepairRequestImage toEntity() => RepairRequestImage(
    id: id,
    contentType: contentType,
    byteSize: byteSize,
    width: width,
    height: height,
    createdAt: createdAt,
    url: url,
  );
}

@freezed
abstract class RepairRequestDto with _$RepairRequestDto {
  const factory RepairRequestDto({
    required String id,
    @JsonKey(name: 'client_request_id') required String clientRequestId,
    required String status,
    @JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,
    @JsonKey(name: 'custom_device_label') String? customDeviceLabel,
    @JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory,
    String? description,
    RequestAreaDto? area,
    @Default(<RequestImageDto>[]) List<RequestImageDto> images,
    @JsonKey(name: 'image_count') @Default(0) int imageCount,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'submitted_at') DateTime? submittedAt,
    @JsonKey(name: 'cancelled_at') DateTime? cancelledAt,
    @JsonKey(name: 'expired_at') DateTime? expiredAt,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
  }) = _RepairRequestDto;

  factory RepairRequestDto.fromJson(Map<String, dynamic> json) =>
      _$RepairRequestDtoFromJson(json);
}

extension RepairRequestDtoMapper on RepairRequestDto {
  RepairRequest toEntity() => RepairRequest(
    id: id,
    clientRequestId: clientRequestId,
    status: RepairRequestStatus.fromApi(status),
    deviceModel: deviceModel?.toEntity(),
    customDeviceLabel: customDeviceLabel,
    repairCategory: repairCategory?.toEntity(),
    description: description,
    area: area?.toEntity(),
    images: images.map((item) => item.toEntity()).toList(growable: false),
    createdAt: createdAt,
    updatedAt: updatedAt,
    submittedAt: submittedAt,
    cancelledAt: cancelledAt,
    expiredAt: expiredAt,
    expiresAt: expiresAt,
  );
}

@freezed
abstract class RepairRequestListDto with _$RepairRequestListDto {
  const factory RepairRequestListDto({
    required List<RepairRequestDto> items,
    required int total,
    required int limit,
    required int offset,
  }) = _RepairRequestListDto;

  factory RepairRequestListDto.fromJson(Map<String, dynamic> json) =>
      _$RepairRequestListDtoFromJson(json);
}
