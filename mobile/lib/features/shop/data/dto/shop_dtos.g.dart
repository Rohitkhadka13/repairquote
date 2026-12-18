// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShopAreaDto _$ShopAreaDtoFromJson(Map<String, dynamic> json) => _ShopAreaDto(
  id: json['id'] as String,
  districtId: json['district_id'] as String,
  districtName: json['district_name'] as String,
  name: json['name'] as String,
);

Map<String, dynamic> _$ShopAreaDtoToJson(_ShopAreaDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'district_id': instance.districtId,
      'district_name': instance.districtName,
      'name': instance.name,
    };

_ShopCategoryDto _$ShopCategoryDtoFromJson(Map<String, dynamic> json) =>
    _ShopCategoryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );

Map<String, dynamic> _$ShopCategoryDtoToJson(_ShopCategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
    };

_ShopLocationDto _$ShopLocationDtoFromJson(Map<String, dynamic> json) =>
    _ShopLocationDto(
      id: json['id'] as String,
      area: ShopAreaDto.fromJson(json['area'] as Map<String, dynamic>),
      addressLine: json['address_line'] as String?,
      landmark: json['landmark'] as String?,
      isPrimary: json['is_primary'] as bool,
    );

Map<String, dynamic> _$ShopLocationDtoToJson(_ShopLocationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'area': instance.area,
      'address_line': instance.addressLine,
      'landmark': instance.landmark,
      'is_primary': instance.isPrimary,
    };

_BusinessDto _$BusinessDtoFromJson(Map<String, dynamic> json) => _BusinessDto(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  phone: json['phone'] as String,
  status: json['status'] as String,
  location: json['location'] == null
      ? null
      : ShopLocationDto.fromJson(json['location'] as Map<String, dynamic>),
  serviceAreas:
      (json['service_areas'] as List<dynamic>?)
          ?.map((e) => ShopAreaDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ShopAreaDto>[],
  repairCategories:
      (json['repair_categories'] as List<dynamic>?)
          ?.map((e) => ShopCategoryDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ShopCategoryDto>[],
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  approvedAt: json['approved_at'] == null
      ? null
      : DateTime.parse(json['approved_at'] as String),
);

Map<String, dynamic> _$BusinessDtoToJson(_BusinessDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'phone': instance.phone,
      'status': instance.status,
      'location': instance.location,
      'service_areas': instance.serviceAreas,
      'repair_categories': instance.repairCategories,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'approved_at': instance.approvedAt?.toIso8601String(),
    };

_ShopRequestDto _$ShopRequestDtoFromJson(Map<String, dynamic> json) =>
    _ShopRequestDto(
      id: json['id'] as String,
      status: json['status'] as String,
      deviceModel: json['device_model'] == null
          ? null
          : RequestDeviceDto.fromJson(
              json['device_model'] as Map<String, dynamic>,
            ),
      customDeviceLabel: json['custom_device_label'] as String?,
      repairCategory: json['repair_category'] == null
          ? null
          : RequestCategoryDto.fromJson(
              json['repair_category'] as Map<String, dynamic>,
            ),
      description: json['description'] as String?,
      area: json['area'] == null
          ? null
          : RequestAreaDto.fromJson(json['area'] as Map<String, dynamic>),
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => RequestImageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RequestImageDto>[],
      imageCount: (json['image_count'] as num?)?.toInt() ?? 0,
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String),
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$ShopRequestDtoToJson(_ShopRequestDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'device_model': instance.deviceModel,
      'custom_device_label': instance.customDeviceLabel,
      'repair_category': instance.repairCategory,
      'description': instance.description,
      'area': instance.area,
      'images': instance.images,
      'image_count': instance.imageCount,
      'submitted_at': instance.submittedAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
    };

_ShopRequestListDto _$ShopRequestListDtoFromJson(Map<String, dynamic> json) =>
    _ShopRequestListDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => ShopRequestDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      offset: (json['offset'] as num).toInt(),
    );

Map<String, dynamic> _$ShopRequestListDtoToJson(_ShopRequestListDto instance) =>
    <String, dynamic>{
      'items': instance.items,
      'total': instance.total,
      'limit': instance.limit,
      'offset': instance.offset,
    };
