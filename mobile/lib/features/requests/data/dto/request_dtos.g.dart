// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestDeviceDto _$RequestDeviceDtoFromJson(Map<String, dynamic> json) =>
    _RequestDeviceDto(
      id: json['id'] as String,
      brandId: json['brand_id'] as String,
      brandName: json['brand_name'] as String,
      name: json['name'] as String,
      releaseYear: (json['release_year'] as num?)?.toInt(),
    );

Map<String, dynamic> _$RequestDeviceDtoToJson(_RequestDeviceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'brand_id': instance.brandId,
      'brand_name': instance.brandName,
      'name': instance.name,
      'release_year': instance.releaseYear,
    };

_RequestCategoryDto _$RequestCategoryDtoFromJson(Map<String, dynamic> json) =>
    _RequestCategoryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );

Map<String, dynamic> _$RequestCategoryDtoToJson(_RequestCategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
    };

_RequestAreaDto _$RequestAreaDtoFromJson(Map<String, dynamic> json) =>
    _RequestAreaDto(
      id: json['id'] as String,
      districtId: json['district_id'] as String,
      districtName: json['district_name'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$RequestAreaDtoToJson(_RequestAreaDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'district_id': instance.districtId,
      'district_name': instance.districtName,
      'name': instance.name,
    };

_RequestImageDto _$RequestImageDtoFromJson(Map<String, dynamic> json) =>
    _RequestImageDto(
      id: json['id'] as String,
      url: json['url'] as String,
      contentType: json['content_type'] as String,
      byteSize: (json['byte_size'] as num).toInt(),
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$RequestImageDtoToJson(_RequestImageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
      'content_type': instance.contentType,
      'byte_size': instance.byteSize,
      'width': instance.width,
      'height': instance.height,
      'created_at': instance.createdAt.toIso8601String(),
    };

_RepairRequestDto _$RepairRequestDtoFromJson(Map<String, dynamic> json) =>
    _RepairRequestDto(
      id: json['id'] as String,
      clientRequestId: json['client_request_id'] as String,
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
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String),
      cancelledAt: json['cancelled_at'] == null
          ? null
          : DateTime.parse(json['cancelled_at'] as String),
      expiredAt: json['expired_at'] == null
          ? null
          : DateTime.parse(json['expired_at'] as String),
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$RepairRequestDtoToJson(_RepairRequestDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'client_request_id': instance.clientRequestId,
      'status': instance.status,
      'device_model': instance.deviceModel,
      'custom_device_label': instance.customDeviceLabel,
      'repair_category': instance.repairCategory,
      'description': instance.description,
      'area': instance.area,
      'images': instance.images,
      'image_count': instance.imageCount,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'submitted_at': instance.submittedAt?.toIso8601String(),
      'cancelled_at': instance.cancelledAt?.toIso8601String(),
      'expired_at': instance.expiredAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
    };

_RepairRequestListDto _$RepairRequestListDtoFromJson(
  Map<String, dynamic> json,
) => _RepairRequestListDto(
  items: (json['items'] as List<dynamic>)
      .map((e) => RepairRequestDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
  limit: (json['limit'] as num).toInt(),
  offset: (json['offset'] as num).toInt(),
);

Map<String, dynamic> _$RepairRequestListDtoToJson(
  _RepairRequestListDto instance,
) => <String, dynamic>{
  'items': instance.items,
  'total': instance.total,
  'limit': instance.limit,
  'offset': instance.offset,
};
