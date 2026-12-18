import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../requests/data/dto/request_dtos.dart';
import '../../../requests/domain/request_models.dart';
import '../../domain/shop_models.dart';

part 'shop_dtos.freezed.dart';
part 'shop_dtos.g.dart';

@freezed
abstract class ShopAreaDto with _$ShopAreaDto {
  const factory ShopAreaDto({
    required String id,
    @JsonKey(name: 'district_id') required String districtId,
    @JsonKey(name: 'district_name') required String districtName,
    required String name,
  }) = _ShopAreaDto;

  factory ShopAreaDto.fromJson(Map<String, dynamic> json) =>
      _$ShopAreaDtoFromJson(json);
}

extension ShopAreaDtoMapper on ShopAreaDto {
  ShopArea toEntity() => ShopArea(
    id: id,
    districtId: districtId,
    districtName: districtName,
    name: name,
  );
}

@freezed
abstract class ShopCategoryDto with _$ShopCategoryDto {
  const factory ShopCategoryDto({
    required String id,
    required String name,
    required String slug,
  }) = _ShopCategoryDto;

  factory ShopCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$ShopCategoryDtoFromJson(json);
}

extension ShopCategoryDtoMapper on ShopCategoryDto {
  ShopCategory toEntity() => ShopCategory(id: id, name: name, slug: slug);
}

@freezed
abstract class ShopLocationDto with _$ShopLocationDto {
  const factory ShopLocationDto({
    required String id,
    required ShopAreaDto area,
    @JsonKey(name: 'address_line') String? addressLine,
    String? landmark,
    @JsonKey(name: 'is_primary') required bool isPrimary,
  }) = _ShopLocationDto;

  factory ShopLocationDto.fromJson(Map<String, dynamic> json) =>
      _$ShopLocationDtoFromJson(json);
}

extension ShopLocationDtoMapper on ShopLocationDto {
  ShopLocation toEntity() => ShopLocation(
    id: id,
    area: area.toEntity(),
    addressLine: addressLine,
    landmark: landmark,
    isPrimary: isPrimary,
  );
}

@freezed
abstract class BusinessDto with _$BusinessDto {
  const factory BusinessDto({
    required String id,
    required String name,
    String? description,
    required String phone,
    required String status,
    ShopLocationDto? location,
    @JsonKey(name: 'service_areas')
    @Default(<ShopAreaDto>[])
    List<ShopAreaDto> serviceAreas,
    @JsonKey(name: 'repair_categories')
    @Default(<ShopCategoryDto>[])
    List<ShopCategoryDto> repairCategories,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'approved_at') DateTime? approvedAt,
  }) = _BusinessDto;

  factory BusinessDto.fromJson(Map<String, dynamic> json) =>
      _$BusinessDtoFromJson(json);
}

extension BusinessDtoMapper on BusinessDto {
  BusinessProfile toEntity() => BusinessProfile(
    id: id,
    name: name,
    description: description,
    phone: phone,
    status: BusinessStatus.fromApi(status),
    location: location?.toEntity(),
    serviceAreas: serviceAreas
        .map((item) => item.toEntity())
        .toList(growable: false),
    repairCategories: repairCategories
        .map((item) => item.toEntity())
        .toList(growable: false),
    createdAt: createdAt,
    updatedAt: updatedAt,
    approvedAt: approvedAt,
  );
}

@freezed
abstract class ShopRequestDto with _$ShopRequestDto {
  const factory ShopRequestDto({
    required String id,
    required String status,
    @JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,
    @JsonKey(name: 'custom_device_label') String? customDeviceLabel,
    @JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory,
    String? description,
    RequestAreaDto? area,
    @Default(<RequestImageDto>[]) List<RequestImageDto> images,
    @JsonKey(name: 'image_count') @Default(0) int imageCount,
    @JsonKey(name: 'submitted_at') DateTime? submittedAt,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
  }) = _ShopRequestDto;

  factory ShopRequestDto.fromJson(Map<String, dynamic> json) =>
      _$ShopRequestDtoFromJson(json);
}

extension ShopRequestDtoMapper on ShopRequestDto {
  ShopRequest toEntity() => ShopRequest(
    id: id,
    status: RepairRequestStatus.fromApi(status),
    deviceModel: deviceModel?.toEntity(),
    customDeviceLabel: customDeviceLabel,
    repairCategory: repairCategory?.toEntity(),
    description: description,
    area: area?.toEntity(),
    images: images.map((item) => item.toEntity()).toList(growable: false),
    submittedAt: submittedAt,
    expiresAt: expiresAt,
  );
}

@freezed
abstract class ShopRequestListDto with _$ShopRequestListDto {
  const factory ShopRequestListDto({
    required List<ShopRequestDto> items,
    required int total,
    required int limit,
    required int offset,
  }) = _ShopRequestListDto;

  factory ShopRequestListDto.fromJson(Map<String, dynamic> json) =>
      _$ShopRequestListDtoFromJson(json);
}
