import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/catalog_models.dart';

part 'catalog_dtos.freezed.dart';
part 'catalog_dtos.g.dart';

@freezed
abstract class BrandDto with _$BrandDto {
  const factory BrandDto({
    required String id,
    required String name,
    required String slug,
  }) = _BrandDto;

  factory BrandDto.fromJson(Map<String, dynamic> json) =>
      _$BrandDtoFromJson(json);
}

extension BrandDtoMapper on BrandDto {
  DeviceBrand toEntity() => DeviceBrand(id: id, name: name, slug: slug);
}

@freezed
abstract class DeviceModelDto with _$DeviceModelDto {
  const factory DeviceModelDto({
    required String id,
    @JsonKey(name: 'brand_id') required String brandId,
    @JsonKey(name: 'brand_name') required String brandName,
    required String name,
    @JsonKey(name: 'release_year') int? releaseYear,
  }) = _DeviceModelDto;

  factory DeviceModelDto.fromJson(Map<String, dynamic> json) =>
      _$DeviceModelDtoFromJson(json);
}

extension DeviceModelDtoMapper on DeviceModelDto {
  DeviceModel toEntity() => DeviceModel(
    id: id,
    brandId: brandId,
    brandName: brandName,
    name: name,
    releaseYear: releaseYear,
  );
}

@freezed
abstract class RepairCategoryDto with _$RepairCategoryDto {
  const factory RepairCategoryDto({
    required String id,
    required String name,
    required String slug,
    String? description,
  }) = _RepairCategoryDto;

  factory RepairCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$RepairCategoryDtoFromJson(json);
}

extension RepairCategoryDtoMapper on RepairCategoryDto {
  RepairCategory toEntity() =>
      RepairCategory(id: id, name: name, slug: slug, description: description);
}

@freezed
abstract class DistrictDto with _$DistrictDto {
  const factory DistrictDto({required String id, required String name}) =
      _DistrictDto;

  factory DistrictDto.fromJson(Map<String, dynamic> json) =>
      _$DistrictDtoFromJson(json);
}

extension DistrictDtoMapper on DistrictDto {
  District toEntity() => District(id: id, name: name);
}

@freezed
abstract class AreaDto with _$AreaDto {
  const factory AreaDto({
    required String id,
    @JsonKey(name: 'district_id') required String districtId,
    required String name,
  }) = _AreaDto;

  factory AreaDto.fromJson(Map<String, dynamic> json) =>
      _$AreaDtoFromJson(json);
}

extension AreaDtoMapper on AreaDto {
  Area toEntity() => Area(id: id, districtId: districtId, name: name);
}
