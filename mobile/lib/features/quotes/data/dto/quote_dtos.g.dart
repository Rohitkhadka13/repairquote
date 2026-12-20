// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuoteBusinessSummaryDto _$QuoteBusinessSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _QuoteBusinessSummaryDto(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  primaryArea: json['primary_area'] == null
      ? null
      : RequestAreaDto.fromJson(json['primary_area'] as Map<String, dynamic>),
);

Map<String, dynamic> _$QuoteBusinessSummaryDtoToJson(
  _QuoteBusinessSummaryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'primary_area': instance.primaryArea,
};

_QuoteSupersedesDto _$QuoteSupersedesDtoFromJson(Map<String, dynamic> json) =>
    _QuoteSupersedesDto(
      id: json['id'] as String,
      revisionNo: (json['revision_no'] as num).toInt(),
      status: json['status'] as String,
      totalCostNpr: (json['total_cost_npr'] as num).toInt(),
    );

Map<String, dynamic> _$QuoteSupersedesDtoToJson(_QuoteSupersedesDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'revision_no': instance.revisionNo,
      'status': instance.status,
      'total_cost_npr': instance.totalCostNpr,
    };

_CustomerQuoteDto _$CustomerQuoteDtoFromJson(Map<String, dynamic> json) =>
    _CustomerQuoteDto(
      id: json['id'] as String,
      repairRequestId: json['repair_request_id'] as String,
      requestStatus: json['request_status'] as String,
      status: json['status'] as String,
      revisionNo: (json['revision_no'] as num).toInt(),
      supersedesQuote: json['supersedes_quote'] == null
          ? null
          : QuoteSupersedesDto.fromJson(
              json['supersedes_quote'] as Map<String, dynamic>,
            ),
      revisionReason: json['revision_reason'] as String?,
      business: QuoteBusinessSummaryDto.fromJson(
        json['business'] as Map<String, dynamic>,
      ),
      labourCostNpr: (json['labour_cost_npr'] as num).toInt(),
      partsCostNpr: (json['parts_cost_npr'] as num).toInt(),
      totalCostNpr: (json['total_cost_npr'] as num).toInt(),
      partQuality: json['part_quality'] as String,
      estimatedDaysMin: (json['estimated_days_min'] as num).toInt(),
      estimatedDaysMax: (json['estimated_days_max'] as num).toInt(),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      warrantyDays: (json['warranty_days'] as num?)?.toInt(),
      warrantyText: json['warranty_text'] as String?,
      notes: json['notes'] as String?,
      conditions: json['conditions'] as String?,
      viewedAt: json['viewed_at'] == null
          ? null
          : DateTime.parse(json['viewed_at'] as String),
      acceptedAt: json['accepted_at'] == null
          ? null
          : DateTime.parse(json['accepted_at'] as String),
      declinedAt: json['declined_at'] == null
          ? null
          : DateTime.parse(json['declined_at'] as String),
      withdrawnAt: json['withdrawn_at'] == null
          ? null
          : DateTime.parse(json['withdrawn_at'] as String),
      sharePhone: json['share_phone'] as bool? ?? false,
      contactShareConsentAt: json['contact_share_consent_at'] == null
          ? null
          : DateTime.parse(json['contact_share_consent_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$CustomerQuoteDtoToJson(
  _CustomerQuoteDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'repair_request_id': instance.repairRequestId,
  'request_status': instance.requestStatus,
  'status': instance.status,
  'revision_no': instance.revisionNo,
  'supersedes_quote': instance.supersedesQuote,
  'revision_reason': instance.revisionReason,
  'business': instance.business,
  'labour_cost_npr': instance.labourCostNpr,
  'parts_cost_npr': instance.partsCostNpr,
  'total_cost_npr': instance.totalCostNpr,
  'part_quality': instance.partQuality,
  'estimated_days_min': instance.estimatedDaysMin,
  'estimated_days_max': instance.estimatedDaysMax,
  'expires_at': instance.expiresAt.toIso8601String(),
  'warranty_days': instance.warrantyDays,
  'warranty_text': instance.warrantyText,
  'notes': instance.notes,
  'conditions': instance.conditions,
  'viewed_at': instance.viewedAt?.toIso8601String(),
  'accepted_at': instance.acceptedAt?.toIso8601String(),
  'declined_at': instance.declinedAt?.toIso8601String(),
  'withdrawn_at': instance.withdrawnAt?.toIso8601String(),
  'share_phone': instance.sharePhone,
  'contact_share_consent_at': instance.contactShareConsentAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

_CustomerQuoteListDto _$CustomerQuoteListDtoFromJson(
  Map<String, dynamic> json,
) => _CustomerQuoteListDto(
  items: (json['items'] as List<dynamic>)
      .map((e) => CustomerQuoteDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
  limit: (json['limit'] as num).toInt(),
  offset: (json['offset'] as num).toInt(),
);

Map<String, dynamic> _$CustomerQuoteListDtoToJson(
  _CustomerQuoteListDto instance,
) => <String, dynamic>{
  'items': instance.items,
  'total': instance.total,
  'limit': instance.limit,
  'offset': instance.offset,
};

_ShopQuoteRequestSummaryDto _$ShopQuoteRequestSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _ShopQuoteRequestSummaryDto(
  id: json['id'] as String,
  status: json['status'] as String,
  deviceModel: json['device_model'] == null
      ? null
      : RequestDeviceDto.fromJson(json['device_model'] as Map<String, dynamic>),
  customDeviceLabel: json['custom_device_label'] as String?,
  repairCategory: json['repair_category'] == null
      ? null
      : RequestCategoryDto.fromJson(
          json['repair_category'] as Map<String, dynamic>,
        ),
  area: json['area'] == null
      ? null
      : RequestAreaDto.fromJson(json['area'] as Map<String, dynamic>),
  submittedAt: json['submitted_at'] == null
      ? null
      : DateTime.parse(json['submitted_at'] as String),
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$ShopQuoteRequestSummaryDtoToJson(
  _ShopQuoteRequestSummaryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': instance.status,
  'device_model': instance.deviceModel,
  'custom_device_label': instance.customDeviceLabel,
  'repair_category': instance.repairCategory,
  'area': instance.area,
  'submitted_at': instance.submittedAt?.toIso8601String(),
  'expires_at': instance.expiresAt?.toIso8601String(),
};

_CustomerContactDto _$CustomerContactDtoFromJson(Map<String, dynamic> json) =>
    _CustomerContactDto(
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
    );

Map<String, dynamic> _$CustomerContactDtoToJson(_CustomerContactDto instance) =>
    <String, dynamic>{'full_name': instance.fullName, 'phone': instance.phone};

_ShopQuoteDto _$ShopQuoteDtoFromJson(Map<String, dynamic> json) =>
    _ShopQuoteDto(
      id: json['id'] as String,
      repairRequestId: json['repair_request_id'] as String,
      request: ShopQuoteRequestSummaryDto.fromJson(
        json['request'] as Map<String, dynamic>,
      ),
      status: json['status'] as String,
      revisionNo: (json['revision_no'] as num).toInt(),
      supersedesQuote: json['supersedes_quote'] == null
          ? null
          : QuoteSupersedesDto.fromJson(
              json['supersedes_quote'] as Map<String, dynamic>,
            ),
      revisionReason: json['revision_reason'] as String?,
      labourCostNpr: (json['labour_cost_npr'] as num).toInt(),
      partsCostNpr: (json['parts_cost_npr'] as num).toInt(),
      totalCostNpr: (json['total_cost_npr'] as num).toInt(),
      partQuality: json['part_quality'] as String,
      estimatedDaysMin: (json['estimated_days_min'] as num).toInt(),
      estimatedDaysMax: (json['estimated_days_max'] as num).toInt(),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      warrantyDays: (json['warranty_days'] as num?)?.toInt(),
      warrantyText: json['warranty_text'] as String?,
      notes: json['notes'] as String?,
      conditions: json['conditions'] as String?,
      viewedAt: json['viewed_at'] == null
          ? null
          : DateTime.parse(json['viewed_at'] as String),
      acceptedAt: json['accepted_at'] == null
          ? null
          : DateTime.parse(json['accepted_at'] as String),
      declinedAt: json['declined_at'] == null
          ? null
          : DateTime.parse(json['declined_at'] as String),
      withdrawnAt: json['withdrawn_at'] == null
          ? null
          : DateTime.parse(json['withdrawn_at'] as String),
      sharePhone: json['share_phone'] as bool? ?? false,
      contactShareConsentAt: json['contact_share_consent_at'] == null
          ? null
          : DateTime.parse(json['contact_share_consent_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      customerContact: json['customer_contact'] == null
          ? null
          : CustomerContactDto.fromJson(
              json['customer_contact'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ShopQuoteDtoToJson(
  _ShopQuoteDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'repair_request_id': instance.repairRequestId,
  'request': instance.request,
  'status': instance.status,
  'revision_no': instance.revisionNo,
  'supersedes_quote': instance.supersedesQuote,
  'revision_reason': instance.revisionReason,
  'labour_cost_npr': instance.labourCostNpr,
  'parts_cost_npr': instance.partsCostNpr,
  'total_cost_npr': instance.totalCostNpr,
  'part_quality': instance.partQuality,
  'estimated_days_min': instance.estimatedDaysMin,
  'estimated_days_max': instance.estimatedDaysMax,
  'expires_at': instance.expiresAt.toIso8601String(),
  'warranty_days': instance.warrantyDays,
  'warranty_text': instance.warrantyText,
  'notes': instance.notes,
  'conditions': instance.conditions,
  'viewed_at': instance.viewedAt?.toIso8601String(),
  'accepted_at': instance.acceptedAt?.toIso8601String(),
  'declined_at': instance.declinedAt?.toIso8601String(),
  'withdrawn_at': instance.withdrawnAt?.toIso8601String(),
  'share_phone': instance.sharePhone,
  'contact_share_consent_at': instance.contactShareConsentAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'customer_contact': instance.customerContact,
};

_ShopQuoteListDto _$ShopQuoteListDtoFromJson(Map<String, dynamic> json) =>
    _ShopQuoteListDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => ShopQuoteDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      offset: (json['offset'] as num).toInt(),
    );

Map<String, dynamic> _$ShopQuoteListDtoToJson(_ShopQuoteListDto instance) =>
    <String, dynamic>{
      'items': instance.items,
      'total': instance.total,
      'limit': instance.limit,
      'offset': instance.offset,
    };

_QuoteHistoryEntryDto _$QuoteHistoryEntryDtoFromJson(
  Map<String, dynamic> json,
) => _QuoteHistoryEntryDto(
  id: json['id'] as String,
  fromStatus: json['from_status'] as String?,
  toStatus: json['to_status'] as String,
  actor: json['actor'] as String,
  reason: json['reason'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$QuoteHistoryEntryDtoToJson(
  _QuoteHistoryEntryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'from_status': instance.fromStatus,
  'to_status': instance.toStatus,
  'actor': instance.actor,
  'reason': instance.reason,
  'created_at': instance.createdAt.toIso8601String(),
};

_QuoteHistoryListDto _$QuoteHistoryListDtoFromJson(Map<String, dynamic> json) =>
    _QuoteHistoryListDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => QuoteHistoryEntryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      offset: (json['offset'] as num).toInt(),
    );

Map<String, dynamic> _$QuoteHistoryListDtoToJson(
  _QuoteHistoryListDto instance,
) => <String, dynamic>{
  'items': instance.items,
  'total': instance.total,
  'limit': instance.limit,
  'offset': instance.offset,
};

_PublicBusinessProfileDto _$PublicBusinessProfileDtoFromJson(
  Map<String, dynamic> json,
) => _PublicBusinessProfileDto(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  phone: json['phone'] as String,
  primaryArea: json['primary_area'] == null
      ? null
      : ShopAreaDto.fromJson(json['primary_area'] as Map<String, dynamic>),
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
);

Map<String, dynamic> _$PublicBusinessProfileDtoToJson(
  _PublicBusinessProfileDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'phone': instance.phone,
  'primary_area': instance.primaryArea,
  'service_areas': instance.serviceAreas,
  'repair_categories': instance.repairCategories,
  'created_at': instance.createdAt.toIso8601String(),
};
