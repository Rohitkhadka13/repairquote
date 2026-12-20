import '../../catalog/domain/catalog_models.dart';
import '../../requests/domain/request_models.dart';
import '../../shop/domain/shop_models.dart';

/// Lifecycle of a shop estimate for one repair request.
enum QuoteStatus {
  submitted,
  accepted,
  declined,
  withdrawn,
  expired,
  superseded,
  closed;

  static QuoteStatus fromApi(String value) {
    return switch (value) {
      'submitted' => QuoteStatus.submitted,
      'accepted' => QuoteStatus.accepted,
      'declined' => QuoteStatus.declined,
      'withdrawn' => QuoteStatus.withdrawn,
      'expired' => QuoteStatus.expired,
      'superseded' => QuoteStatus.superseded,
      'closed' => QuoteStatus.closed,
      _ => throw FormatException('Unknown quote status: $value'),
    };
  }

  String get apiValue => name;

  bool get isOpen =>
      this == QuoteStatus.submitted || this == QuoteStatus.accepted;
}

/// Source and condition of replacement parts included in an estimate.
enum PartQuality {
  originalServicePack,
  refurbished,
  aftermarket,
  compatible,
  unspecified;

  static PartQuality fromApi(String value) {
    return switch (value) {
      'original_service_pack' => PartQuality.originalServicePack,
      'refurbished' => PartQuality.refurbished,
      'aftermarket' => PartQuality.aftermarket,
      'compatible' => PartQuality.compatible,
      'unspecified' => PartQuality.unspecified,
      _ => throw FormatException('Unknown part quality: $value'),
    };
  }

  String get apiValue {
    return switch (this) {
      PartQuality.originalServicePack => 'original_service_pack',
      PartQuality.refurbished => 'refurbished',
      PartQuality.aftermarket => 'aftermarket',
      PartQuality.compatible => 'compatible',
      PartQuality.unspecified => 'unspecified',
    };
  }
}

/// Who performed a quote status transition, without exposing user IDs.
enum QuoteHistoryActor {
  customer,
  shop,
  system;

  static QuoteHistoryActor fromApi(String value) {
    return switch (value) {
      'customer' => QuoteHistoryActor.customer,
      'shop' => QuoteHistoryActor.shop,
      'system' => QuoteHistoryActor.system,
      _ => throw FormatException('Unknown quote history actor: $value'),
    };
  }
}

/// Customer-facing comparison orderings.
enum QuoteSort { newest, lowestTotal, fastest, soonestExpiry }

/// Minimum and maximum quote expiry window allowed by the API.
const int minQuoteExpiryDays = 1;
const int maxQuoteExpiryDays = 30;

/// Maximum revision chain length enforced by the server.
const int maxQuoteRevisionChain = 5;

/// Public-safe shop summary embedded in each customer quote.
class QuoteBusinessSummary {
  const QuoteBusinessSummary({
    required this.id,
    required this.name,
    required this.phone,
    this.primaryArea,
  });

  final String id;
  final String name;
  final String phone;
  final RequestArea? primaryArea;
}

/// Compact reference to the quote a revision replaces.
class QuoteSupersedesSummary {
  const QuoteSupersedesSummary({
    required this.id,
    required this.revisionNo,
    required this.status,
    required this.totalCostNpr,
  });

  final String id;
  final int revisionNo;
  final QuoteStatus status;
  final int totalCostNpr;
}

/// Append-only status transition shown in a quote's history.
class QuoteHistoryEntry {
  const QuoteHistoryEntry({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.actor,
    required this.createdAt,
    this.reason,
  });

  final String id;
  final QuoteStatus? fromStatus;
  final QuoteStatus toStatus;
  final QuoteHistoryActor actor;
  final String? reason;
  final DateTime createdAt;
}

/// A customer's view of a shop estimate.
class CustomerQuote {
  const CustomerQuote({
    required this.id,
    required this.repairRequestId,
    required this.requestStatus,
    required this.status,
    required this.revisionNo,
    required this.business,
    required this.labourCostNpr,
    required this.partsCostNpr,
    required this.totalCostNpr,
    required this.partQuality,
    required this.estimatedDaysMin,
    required this.estimatedDaysMax,
    required this.expiresAt,
    required this.sharePhone,
    required this.createdAt,
    required this.updatedAt,
    this.supersedesQuote,
    this.revisionReason,
    this.warrantyDays,
    this.warrantyText,
    this.notes,
    this.conditions,
    this.viewedAt,
    this.acceptedAt,
    this.declinedAt,
    this.withdrawnAt,
    this.contactShareConsentAt,
  });

  final String id;
  final String repairRequestId;
  final RepairRequestStatus requestStatus;
  final QuoteStatus status;
  final int revisionNo;
  final QuoteSupersedesSummary? supersedesQuote;
  final String? revisionReason;
  final QuoteBusinessSummary business;
  final int labourCostNpr;
  final int partsCostNpr;
  final int totalCostNpr;
  final PartQuality partQuality;
  final int estimatedDaysMin;
  final int estimatedDaysMax;
  final DateTime expiresAt;
  final int? warrantyDays;
  final String? warrantyText;
  final String? notes;
  final String? conditions;
  final DateTime? viewedAt;
  final DateTime? acceptedAt;
  final DateTime? declinedAt;
  final DateTime? withdrawnAt;
  final bool sharePhone;
  final DateTime? contactShareConsentAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// A submitted revision of an already accepted estimate.
  bool get isPendingRevision =>
      status == QuoteStatus.submitted &&
      requestStatus == RepairRequestStatus.accepted &&
      supersedesQuote != null;

  bool get isInitialSubmission =>
      status == QuoteStatus.submitted &&
      requestStatus == RepairRequestStatus.submitted;

  bool get canAccept => isInitialSubmission || isPendingRevision;

  bool get canDecline => isInitialSubmission || isPendingRevision;

  bool get isAccepted => status == QuoteStatus.accepted;
}

/// Privacy-safe request summary embedded in a shop quote view.
class ShopQuoteRequestSummary {
  const ShopQuoteRequestSummary({
    required this.id,
    required this.status,
    this.deviceModel,
    this.customDeviceLabel,
    this.repairCategory,
    this.area,
    this.submittedAt,
    this.expiresAt,
  });

  final String id;
  final RepairRequestStatus status;
  final DeviceModel? deviceModel;
  final String? customDeviceLabel;
  final RepairCategory? repairCategory;
  final RequestArea? area;
  final DateTime? submittedAt;
  final DateTime? expiresAt;

  String get deviceLabel {
    final model = deviceModel;
    if (model != null) {
      return '${model.brandName} ${model.name}';
    }
    return customDeviceLabel ?? '';
  }

  String get problemLabel => repairCategory?.name ?? '';

  String get areaLabel => area?.label ?? '';
}

/// Customer identity shared only after acceptance and explicit consent.
class CustomerContact {
  const CustomerContact({required this.fullName, required this.phone});

  final String fullName;
  final String phone;
}

/// A shop's own view of an estimate.
class ShopQuote {
  const ShopQuote({
    required this.id,
    required this.repairRequestId,
    required this.request,
    required this.status,
    required this.revisionNo,
    required this.labourCostNpr,
    required this.partsCostNpr,
    required this.totalCostNpr,
    required this.partQuality,
    required this.estimatedDaysMin,
    required this.estimatedDaysMax,
    required this.expiresAt,
    required this.sharePhone,
    required this.createdAt,
    required this.updatedAt,
    this.supersedesQuote,
    this.revisionReason,
    this.warrantyDays,
    this.warrantyText,
    this.notes,
    this.conditions,
    this.viewedAt,
    this.acceptedAt,
    this.declinedAt,
    this.withdrawnAt,
    this.contactShareConsentAt,
    this.customerContact,
  });

  final String id;
  final String repairRequestId;
  final ShopQuoteRequestSummary request;
  final QuoteStatus status;
  final int revisionNo;
  final QuoteSupersedesSummary? supersedesQuote;
  final String? revisionReason;
  final int labourCostNpr;
  final int partsCostNpr;
  final int totalCostNpr;
  final PartQuality partQuality;
  final int estimatedDaysMin;
  final int estimatedDaysMax;
  final DateTime expiresAt;
  final int? warrantyDays;
  final String? warrantyText;
  final String? notes;
  final String? conditions;
  final DateTime? viewedAt;
  final DateTime? acceptedAt;
  final DateTime? declinedAt;
  final DateTime? withdrawnAt;
  final bool sharePhone;
  final DateTime? contactShareConsentAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CustomerContact? customerContact;

  bool get canWithdraw => status == QuoteStatus.submitted;

  bool get canRevise =>
      status == QuoteStatus.submitted || status == QuoteStatus.accepted;

  bool get isAccepted => status == QuoteStatus.accepted;
}

/// Public-safe business profile returned for a customer with a quote.
class PublicBusinessProfile {
  const PublicBusinessProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.serviceAreas,
    required this.repairCategories,
    required this.createdAt,
    this.description,
    this.primaryArea,
  });

  final String id;
  final String name;
  final String? description;
  final String phone;
  final ShopArea? primaryArea;
  final List<ShopArea> serviceAreas;
  final List<ShopCategory> repairCategories;
  final DateTime createdAt;
}

/// Validated quote terms submitted by a shop.
class QuoteCreateInput {
  const QuoteCreateInput({
    required this.labourCostNpr,
    required this.partsCostNpr,
    required this.partQuality,
    required this.estimatedDaysMin,
    required this.estimatedDaysMax,
    required this.expiresInDays,
    this.warrantyDays,
    this.warrantyText,
    this.notes,
    this.conditions,
  });

  final int labourCostNpr;
  final int partsCostNpr;
  final PartQuality partQuality;
  final int estimatedDaysMin;
  final int estimatedDaysMax;
  final int expiresInDays;
  final int? warrantyDays;
  final String? warrantyText;
  final String? notes;
  final String? conditions;

  int get totalCostNpr => labourCostNpr + partsCostNpr;
}

/// One page of API results.
class QuotePage<T> {
  const QuotePage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<T> items;
  final int total;
  final int limit;
  final int offset;
}
