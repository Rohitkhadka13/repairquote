import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../requests/data/dto/request_dtos.dart';
import '../../../requests/domain/request_models.dart';
import '../../../shop/data/dto/shop_dtos.dart';
import '../../../shop/domain/shop_models.dart';
import '../../domain/quote_models.dart';

part 'quote_dtos.freezed.dart';
part 'quote_dtos.g.dart';

@freezed
abstract class QuoteBusinessSummaryDto with _$QuoteBusinessSummaryDto {
  const factory QuoteBusinessSummaryDto({
    required String id,
    required String name,
    required String phone,
    @JsonKey(name: 'primary_area') RequestAreaDto? primaryArea,
  }) = _QuoteBusinessSummaryDto;

  factory QuoteBusinessSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$QuoteBusinessSummaryDtoFromJson(json);
}

extension QuoteBusinessSummaryDtoMapper on QuoteBusinessSummaryDto {
  QuoteBusinessSummary toEntity() => QuoteBusinessSummary(
    id: id,
    name: name,
    phone: phone,
    primaryArea: primaryArea?.toEntity(),
  );
}

@freezed
abstract class QuoteSupersedesDto with _$QuoteSupersedesDto {
  const factory QuoteSupersedesDto({
    required String id,
    @JsonKey(name: 'revision_no') required int revisionNo,
    required String status,
    @JsonKey(name: 'total_cost_npr') required int totalCostNpr,
  }) = _QuoteSupersedesDto;

  factory QuoteSupersedesDto.fromJson(Map<String, dynamic> json) =>
      _$QuoteSupersedesDtoFromJson(json);
}

extension QuoteSupersedesDtoMapper on QuoteSupersedesDto {
  QuoteSupersedesSummary toEntity() => QuoteSupersedesSummary(
    id: id,
    revisionNo: revisionNo,
    status: QuoteStatus.fromApi(status),
    totalCostNpr: totalCostNpr,
  );
}

@freezed
abstract class CustomerQuoteDto with _$CustomerQuoteDto {
  const factory CustomerQuoteDto({
    required String id,
    @JsonKey(name: 'repair_request_id') required String repairRequestId,
    @JsonKey(name: 'request_status') required String requestStatus,
    required String status,
    @JsonKey(name: 'revision_no') required int revisionNo,
    @JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? supersedesQuote,
    @JsonKey(name: 'revision_reason') String? revisionReason,
    required QuoteBusinessSummaryDto business,
    @JsonKey(name: 'labour_cost_npr') required int labourCostNpr,
    @JsonKey(name: 'parts_cost_npr') required int partsCostNpr,
    @JsonKey(name: 'total_cost_npr') required int totalCostNpr,
    @JsonKey(name: 'part_quality') required String partQuality,
    @JsonKey(name: 'estimated_days_min') required int estimatedDaysMin,
    @JsonKey(name: 'estimated_days_max') required int estimatedDaysMax,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
    @JsonKey(name: 'warranty_days') int? warrantyDays,
    @JsonKey(name: 'warranty_text') String? warrantyText,
    String? notes,
    String? conditions,
    @JsonKey(name: 'viewed_at') DateTime? viewedAt,
    @JsonKey(name: 'accepted_at') DateTime? acceptedAt,
    @JsonKey(name: 'declined_at') DateTime? declinedAt,
    @JsonKey(name: 'withdrawn_at') DateTime? withdrawnAt,
    @JsonKey(name: 'share_phone') @Default(false) bool sharePhone,
    @JsonKey(name: 'contact_share_consent_at') DateTime? contactShareConsentAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _CustomerQuoteDto;

  factory CustomerQuoteDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerQuoteDtoFromJson(json);
}

extension CustomerQuoteDtoMapper on CustomerQuoteDto {
  CustomerQuote toEntity() => CustomerQuote(
    id: id,
    repairRequestId: repairRequestId,
    requestStatus: RepairRequestStatus.fromApi(requestStatus),
    status: QuoteStatus.fromApi(status),
    revisionNo: revisionNo,
    supersedesQuote: supersedesQuote?.toEntity(),
    revisionReason: revisionReason,
    business: business.toEntity(),
    labourCostNpr: labourCostNpr,
    partsCostNpr: partsCostNpr,
    totalCostNpr: totalCostNpr,
    partQuality: PartQuality.fromApi(partQuality),
    estimatedDaysMin: estimatedDaysMin,
    estimatedDaysMax: estimatedDaysMax,
    expiresAt: expiresAt,
    warrantyDays: warrantyDays,
    warrantyText: warrantyText,
    notes: notes,
    conditions: conditions,
    viewedAt: viewedAt,
    acceptedAt: acceptedAt,
    declinedAt: declinedAt,
    withdrawnAt: withdrawnAt,
    sharePhone: sharePhone,
    contactShareConsentAt: contactShareConsentAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

@freezed
abstract class CustomerQuoteListDto with _$CustomerQuoteListDto {
  const factory CustomerQuoteListDto({
    required List<CustomerQuoteDto> items,
    required int total,
    required int limit,
    required int offset,
  }) = _CustomerQuoteListDto;

  factory CustomerQuoteListDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerQuoteListDtoFromJson(json);
}

@freezed
abstract class ShopQuoteRequestSummaryDto with _$ShopQuoteRequestSummaryDto {
  const factory ShopQuoteRequestSummaryDto({
    required String id,
    required String status,
    @JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,
    @JsonKey(name: 'custom_device_label') String? customDeviceLabel,
    @JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory,
    RequestAreaDto? area,
    @JsonKey(name: 'submitted_at') DateTime? submittedAt,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
  }) = _ShopQuoteRequestSummaryDto;

  factory ShopQuoteRequestSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$ShopQuoteRequestSummaryDtoFromJson(json);
}

extension ShopQuoteRequestSummaryDtoMapper on ShopQuoteRequestSummaryDto {
  ShopQuoteRequestSummary toEntity() => ShopQuoteRequestSummary(
    id: id,
    status: RepairRequestStatus.fromApi(status),
    deviceModel: deviceModel?.toEntity(),
    customDeviceLabel: customDeviceLabel,
    repairCategory: repairCategory?.toEntity(),
    area: area?.toEntity(),
    submittedAt: submittedAt,
    expiresAt: expiresAt,
  );
}

@freezed
abstract class CustomerContactDto with _$CustomerContactDto {
  const factory CustomerContactDto({
    @JsonKey(name: 'full_name') required String fullName,
    required String phone,
  }) = _CustomerContactDto;

  factory CustomerContactDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerContactDtoFromJson(json);
}

extension CustomerContactDtoMapper on CustomerContactDto {
  CustomerContact toEntity() =>
      CustomerContact(fullName: fullName, phone: phone);
}

@freezed
abstract class ShopQuoteDto with _$ShopQuoteDto {
  const factory ShopQuoteDto({
    required String id,
    @JsonKey(name: 'repair_request_id') required String repairRequestId,
    required ShopQuoteRequestSummaryDto request,
    required String status,
    @JsonKey(name: 'revision_no') required int revisionNo,
    @JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? supersedesQuote,
    @JsonKey(name: 'revision_reason') String? revisionReason,
    @JsonKey(name: 'labour_cost_npr') required int labourCostNpr,
    @JsonKey(name: 'parts_cost_npr') required int partsCostNpr,
    @JsonKey(name: 'total_cost_npr') required int totalCostNpr,
    @JsonKey(name: 'part_quality') required String partQuality,
    @JsonKey(name: 'estimated_days_min') required int estimatedDaysMin,
    @JsonKey(name: 'estimated_days_max') required int estimatedDaysMax,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
    @JsonKey(name: 'warranty_days') int? warrantyDays,
    @JsonKey(name: 'warranty_text') String? warrantyText,
    String? notes,
    String? conditions,
    @JsonKey(name: 'viewed_at') DateTime? viewedAt,
    @JsonKey(name: 'accepted_at') DateTime? acceptedAt,
    @JsonKey(name: 'declined_at') DateTime? declinedAt,
    @JsonKey(name: 'withdrawn_at') DateTime? withdrawnAt,
    @JsonKey(name: 'share_phone') @Default(false) bool sharePhone,
    @JsonKey(name: 'contact_share_consent_at') DateTime? contactShareConsentAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'customer_contact') CustomerContactDto? customerContact,
  }) = _ShopQuoteDto;

  factory ShopQuoteDto.fromJson(Map<String, dynamic> json) =>
      _$ShopQuoteDtoFromJson(json);
}

extension ShopQuoteDtoMapper on ShopQuoteDto {
  ShopQuote toEntity() => ShopQuote(
    id: id,
    repairRequestId: repairRequestId,
    request: request.toEntity(),
    status: QuoteStatus.fromApi(status),
    revisionNo: revisionNo,
    supersedesQuote: supersedesQuote?.toEntity(),
    revisionReason: revisionReason,
    labourCostNpr: labourCostNpr,
    partsCostNpr: partsCostNpr,
    totalCostNpr: totalCostNpr,
    partQuality: PartQuality.fromApi(partQuality),
    estimatedDaysMin: estimatedDaysMin,
    estimatedDaysMax: estimatedDaysMax,
    expiresAt: expiresAt,
    warrantyDays: warrantyDays,
    warrantyText: warrantyText,
    notes: notes,
    conditions: conditions,
    viewedAt: viewedAt,
    acceptedAt: acceptedAt,
    declinedAt: declinedAt,
    withdrawnAt: withdrawnAt,
    sharePhone: sharePhone,
    contactShareConsentAt: contactShareConsentAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
    customerContact: customerContact?.toEntity(),
  );
}

@freezed
abstract class ShopQuoteListDto with _$ShopQuoteListDto {
  const factory ShopQuoteListDto({
    required List<ShopQuoteDto> items,
    required int total,
    required int limit,
    required int offset,
  }) = _ShopQuoteListDto;

  factory ShopQuoteListDto.fromJson(Map<String, dynamic> json) =>
      _$ShopQuoteListDtoFromJson(json);
}

@freezed
abstract class QuoteHistoryEntryDto with _$QuoteHistoryEntryDto {
  const factory QuoteHistoryEntryDto({
    required String id,
    @JsonKey(name: 'from_status') String? fromStatus,
    @JsonKey(name: 'to_status') required String toStatus,
    required String actor,
    String? reason,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _QuoteHistoryEntryDto;

  factory QuoteHistoryEntryDto.fromJson(Map<String, dynamic> json) =>
      _$QuoteHistoryEntryDtoFromJson(json);
}

extension QuoteHistoryEntryDtoMapper on QuoteHistoryEntryDto {
  QuoteHistoryEntry toEntity() => QuoteHistoryEntry(
    id: id,
    fromStatus: fromStatus == null ? null : QuoteStatus.fromApi(fromStatus!),
    toStatus: QuoteStatus.fromApi(toStatus),
    actor: QuoteHistoryActor.fromApi(actor),
    reason: reason,
    createdAt: createdAt,
  );
}

@freezed
abstract class QuoteHistoryListDto with _$QuoteHistoryListDto {
  const factory QuoteHistoryListDto({
    required List<QuoteHistoryEntryDto> items,
    required int total,
    required int limit,
    required int offset,
  }) = _QuoteHistoryListDto;

  factory QuoteHistoryListDto.fromJson(Map<String, dynamic> json) =>
      _$QuoteHistoryListDtoFromJson(json);
}

@freezed
abstract class PublicBusinessProfileDto with _$PublicBusinessProfileDto {
  const factory PublicBusinessProfileDto({
    required String id,
    required String name,
    String? description,
    required String phone,
    @JsonKey(name: 'primary_area') ShopAreaDto? primaryArea,
    @JsonKey(name: 'service_areas')
    @Default(<ShopAreaDto>[])
    List<ShopAreaDto> serviceAreas,
    @JsonKey(name: 'repair_categories')
    @Default(<ShopCategoryDto>[])
    List<ShopCategoryDto> repairCategories,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _PublicBusinessProfileDto;

  factory PublicBusinessProfileDto.fromJson(Map<String, dynamic> json) =>
      _$PublicBusinessProfileDtoFromJson(json);
}

extension PublicBusinessProfileDtoMapper on PublicBusinessProfileDto {
  PublicBusinessProfile toEntity() => PublicBusinessProfile(
    id: id,
    name: name,
    description: description,
    phone: phone,
    primaryArea: primaryArea?.toEntity(),
    serviceAreas: serviceAreas
        .map<ShopArea>((item) => item.toEntity())
        .toList(growable: false),
    repairCategories: repairCategories
        .map<ShopCategory>((item) => item.toEntity())
        .toList(growable: false),
    createdAt: createdAt,
  );
}
