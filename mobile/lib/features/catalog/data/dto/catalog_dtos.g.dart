// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BrandDto _$BrandDtoFromJson(Map<String, dynamic> json) => _BrandDto(
  id: json['id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String,
);

Map<String, dynamic> _$BrandDtoToJson(_BrandDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'slug': instance.slug,
};

_DeviceModelDto _$DeviceModelDtoFromJson(Map<String, dynamic> json) =>
    _DeviceModelDto(
      id: json['id'] as String,
      brandId: json['brand_id'] as String,
      brandName: json['brand_name'] as String,
      name: json['name'] as String,
      releaseYear: (json['release_year'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DeviceModelDtoToJson(_DeviceModelDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'brand_id': instance.brandId,
      'brand_name': instance.brandName,
      'name': instance.name,
      'release_year': instance.releaseYear,
    };

_RepairCategoryDto _$RepairCategoryDtoFromJson(Map<String, dynamic> json) =>
    _RepairCategoryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$RepairCategoryDtoToJson(_RepairCategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'description': instance.description,
    };

_DistrictDto _$DistrictDtoFromJson(Map<String, dynamic> json) =>
    _DistrictDto(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$DistrictDtoToJson(_DistrictDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_AreaDto _$AreaDtoFromJson(Map<String, dynamic> json) => _AreaDto(
  id: json['id'] as String,
  districtId: json['district_id'] as String,
  name: json['name'] as String,
);

Map<String, dynamic> _$AreaDtoToJson(_AreaDto instance) => <String, dynamic>{
  'id': instance.id,
  'district_id': instance.districtId,
  'name': instance.name,
};
