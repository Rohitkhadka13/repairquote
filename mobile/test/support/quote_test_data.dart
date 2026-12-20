import 'package:repairquote/features/quotes/domain/quote_failure.dart';
import 'package:repairquote/features/quotes/domain/quote_models.dart';
import 'package:repairquote/features/quotes/domain/quote_repository.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';

import 'catalog_test_data.dart';
import 'shop_test_data.dart';

const String quoteRequestId = shopRequestId;
const String quoteBusinessId = businessId;
const String customerQuoteId = '00000000-0000-0000-0000-000000000b01';
const String acceptedQuoteId = '00000000-0000-0000-0000-000000000b02';
const String revisionQuoteId = '00000000-0000-0000-0000-000000000b03';
const String shopQuoteId = '00000000-0000-0000-0000-000000000b11';
const String shopRevisionQuoteId = '00000000-0000-0000-0000-000000000b12';

const RequestArea quoteRequestArea = RequestArea(
  id: '00000000-0000-0000-0000-000000000501',
  districtId: '00000000-0000-0000-0000-000000000401',
  districtName: 'Kathmandu',
  name: 'Thamel',
);

QuoteBusinessSummary buildQuoteBusinessSummary({
  String id = quoteBusinessId,
  String name = 'Himalaya Phone Care',
  String phone = '+9779812345678',
  RequestArea? primaryArea = quoteRequestArea,
}) {
  return QuoteBusinessSummary(
    id: id,
    name: name,
    phone: phone,
    primaryArea: primaryArea,
  );
}

QuoteSupersedesSummary buildSupersedesSummary({
  String id = acceptedQuoteId,
  int revisionNo = 1,
  QuoteStatus status = QuoteStatus.accepted,
  int totalCostNpr = 16000,
}) {
  return QuoteSupersedesSummary(
    id: id,
    revisionNo: revisionNo,
    status: status,
    totalCostNpr: totalCostNpr,
  );
}

CustomerQuote buildCustomerQuote({
  String id = customerQuoteId,
  String repairRequestId = quoteRequestId,
  RepairRequestStatus requestStatus = RepairRequestStatus.submitted,
  QuoteStatus status = QuoteStatus.submitted,
  int revisionNo = 1,
  QuoteSupersedesSummary? supersedesQuote,
  String? revisionReason,
  QuoteBusinessSummary? business,
  int labourCostNpr = 4500,
  int partsCostNpr = 11500,
  int? totalCostNpr,
  PartQuality partQuality = PartQuality.originalServicePack,
  int estimatedDaysMin = 1,
  int estimatedDaysMax = 3,
  DateTime? expiresAt,
  int? warrantyDays = 90,
  String? warrantyText = '90-day warranty on parts.',
  String? notes = 'Price assumes the frame is not bent.',
  String? conditions = 'Extra parts are quoted separately.',
  DateTime? viewedAt,
  DateTime? acceptedAt,
  DateTime? declinedAt,
  DateTime? withdrawnAt,
  bool sharePhone = false,
  DateTime? contactShareConsentAt,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 2, 3, 11);
  return CustomerQuote(
    id: id,
    repairRequestId: repairRequestId,
    requestStatus: requestStatus,
    status: status,
    revisionNo: revisionNo,
    supersedesQuote: supersedesQuote,
    revisionReason: revisionReason,
    business: business ?? buildQuoteBusinessSummary(),
    labourCostNpr: labourCostNpr,
    partsCostNpr: partsCostNpr,
    totalCostNpr: totalCostNpr ?? labourCostNpr + partsCostNpr,
    partQuality: partQuality,
    estimatedDaysMin: estimatedDaysMin,
    estimatedDaysMax: estimatedDaysMax,
    expiresAt: expiresAt ?? DateTime.utc(2026, 2, 17, 11),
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
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

ShopQuoteRequestSummary buildShopQuoteRequestSummary({
  String id = quoteRequestId,
  RepairRequestStatus status = RepairRequestStatus.submitted,
  String? customDeviceLabel,
  String? description,
  DateTime? expiresAt,
}) {
  return ShopQuoteRequestSummary(
    id: id,
    status: status,
    deviceModel: customDeviceLabel == null ? galaxyA15 : null,
    customDeviceLabel: customDeviceLabel,
    repairCategory: screenRepair,
    area: quoteRequestArea,
    submittedAt: DateTime.utc(2026, 2, 3, 10),
    expiresAt: expiresAt ?? DateTime.utc(2026, 2, 17, 10),
  );
}

ShopQuote buildShopQuote({
  String id = shopQuoteId,
  String repairRequestId = quoteRequestId,
  ShopQuoteRequestSummary? request,
  QuoteStatus status = QuoteStatus.submitted,
  int revisionNo = 1,
  QuoteSupersedesSummary? supersedesQuote,
  String? revisionReason,
  int labourCostNpr = 4500,
  int partsCostNpr = 11500,
  int? totalCostNpr,
  PartQuality partQuality = PartQuality.originalServicePack,
  int estimatedDaysMin = 1,
  int estimatedDaysMax = 3,
  DateTime? expiresAt,
  int? warrantyDays = 90,
  String? warrantyText = '90-day warranty on parts.',
  String? notes = 'Price assumes the frame is not bent.',
  String? conditions = 'Extra parts are quoted separately.',
  DateTime? viewedAt,
  DateTime? acceptedAt,
  DateTime? declinedAt,
  DateTime? withdrawnAt,
  bool sharePhone = false,
  DateTime? contactShareConsentAt,
  CustomerContact? customerContact,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 2, 3, 11);
  return ShopQuote(
    id: id,
    repairRequestId: repairRequestId,
    request: request ?? buildShopQuoteRequestSummary(id: repairRequestId),
    status: status,
    revisionNo: revisionNo,
    supersedesQuote: supersedesQuote,
    revisionReason: revisionReason,
    labourCostNpr: labourCostNpr,
    partsCostNpr: partsCostNpr,
    totalCostNpr: totalCostNpr ?? labourCostNpr + partsCostNpr,
    partQuality: partQuality,
    estimatedDaysMin: estimatedDaysMin,
    estimatedDaysMax: estimatedDaysMax,
    expiresAt: expiresAt ?? DateTime.utc(2026, 2, 17, 11),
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
    customerContact: customerContact,
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

QuoteHistoryEntry buildQuoteHistoryEntry({
  String id = '00000000-0000-0000-0000-000000000c01',
  QuoteStatus? fromStatus,
  QuoteStatus toStatus = QuoteStatus.submitted,
  QuoteHistoryActor actor = QuoteHistoryActor.shop,
  String? reason,
  DateTime? createdAt,
}) {
  return QuoteHistoryEntry(
    id: id,
    fromStatus: fromStatus,
    toStatus: toStatus,
    actor: actor,
    reason: reason,
    createdAt: createdAt ?? DateTime.utc(2026, 2, 3, 11),
  );
}

PublicBusinessProfile buildPublicBusinessProfile({
  String id = quoteBusinessId,
  String name = 'Himalaya Phone Care',
  String? description = 'Screen and battery repairs in New Baneshwor.',
  String phone = '+9779812345678',
  List<ShopArea>? serviceAreas,
  List<ShopCategory>? repairCategories,
  DateTime? createdAt,
}) {
  return PublicBusinessProfile(
    id: id,
    name: name,
    description: description,
    phone: phone,
    primaryArea: baneshworShopArea,
    serviceAreas: serviceAreas ?? const [baneshworShopArea, thamelShopArea],
    repairCategories:
        repairCategories ?? const [screenShopCategory, batteryShopCategory],
    createdAt: createdAt ?? DateTime.utc(2026, 2, 1, 9),
  );
}

CustomerQuote _copyCustomerQuote(
  CustomerQuote quote, {
  RepairRequestStatus? requestStatus,
  QuoteStatus? status,
  DateTime? viewedAt,
  DateTime? acceptedAt,
  DateTime? declinedAt,
  DateTime? withdrawnAt,
  bool? sharePhone,
  DateTime? contactShareConsentAt,
  DateTime? updatedAt,
}) {
  return CustomerQuote(
    id: quote.id,
    repairRequestId: quote.repairRequestId,
    requestStatus: requestStatus ?? quote.requestStatus,
    status: status ?? quote.status,
    revisionNo: quote.revisionNo,
    supersedesQuote: quote.supersedesQuote,
    revisionReason: quote.revisionReason,
    business: quote.business,
    labourCostNpr: quote.labourCostNpr,
    partsCostNpr: quote.partsCostNpr,
    totalCostNpr: quote.totalCostNpr,
    partQuality: quote.partQuality,
    estimatedDaysMin: quote.estimatedDaysMin,
    estimatedDaysMax: quote.estimatedDaysMax,
    expiresAt: quote.expiresAt,
    warrantyDays: quote.warrantyDays,
    warrantyText: quote.warrantyText,
    notes: quote.notes,
    conditions: quote.conditions,
    viewedAt: viewedAt ?? quote.viewedAt,
    acceptedAt: acceptedAt ?? quote.acceptedAt,
    declinedAt: declinedAt ?? quote.declinedAt,
    withdrawnAt: withdrawnAt ?? quote.withdrawnAt,
    sharePhone: sharePhone ?? quote.sharePhone,
    contactShareConsentAt: contactShareConsentAt ?? quote.contactShareConsentAt,
    createdAt: quote.createdAt,
    updatedAt: updatedAt ?? quote.updatedAt,
  );
}

ShopQuote _copyShopQuote(
  ShopQuote quote, {
  QuoteStatus? status,
  CustomerContact? customerContact,
  DateTime? acceptedAt,
  DateTime? declinedAt,
  DateTime? withdrawnAt,
  DateTime? updatedAt,
}) {
  return ShopQuote(
    id: quote.id,
    repairRequestId: quote.repairRequestId,
    request: quote.request,
    status: status ?? quote.status,
    revisionNo: quote.revisionNo,
    supersedesQuote: quote.supersedesQuote,
    revisionReason: quote.revisionReason,
    labourCostNpr: quote.labourCostNpr,
    partsCostNpr: quote.partsCostNpr,
    totalCostNpr: quote.totalCostNpr,
    partQuality: quote.partQuality,
    estimatedDaysMin: quote.estimatedDaysMin,
    estimatedDaysMax: quote.estimatedDaysMax,
    expiresAt: quote.expiresAt,
    warrantyDays: quote.warrantyDays,
    warrantyText: quote.warrantyText,
    notes: quote.notes,
    conditions: quote.conditions,
    viewedAt: quote.viewedAt,
    acceptedAt: acceptedAt ?? quote.acceptedAt,
    declinedAt: declinedAt ?? quote.declinedAt,
    withdrawnAt: withdrawnAt ?? quote.withdrawnAt,
    sharePhone: quote.sharePhone,
    contactShareConsentAt: quote.contactShareConsentAt,
    customerContact: customerContact ?? quote.customerContact,
    createdAt: quote.createdAt,
    updatedAt: updatedAt ?? quote.updatedAt,
  );
}

/// In-memory quote repository for cubit and widget tests.
class FakeQuoteRepository implements QuoteRepository {
  FakeQuoteRepository({
    List<CustomerQuote>? customerQuotes,
    List<ShopQuote>? shopQuotes,
    Map<String, PublicBusinessProfile>? businesses,
    Map<String, List<QuoteHistoryEntry>>? histories,
    Map<String, ShopQuoteRequestSummary>? requestSummaries,
  }) : customerQuotes = [...?customerQuotes],
       shopQuotes = [...?shopQuotes],
       businesses = {...?businesses},
       histories = {...?histories},
       requestSummaries = {...?requestSummaries};

  final List<CustomerQuote> customerQuotes;
  final List<ShopQuote> shopQuotes;
  final Map<String, PublicBusinessProfile> businesses;
  final Map<String, List<QuoteHistoryEntry>> histories;
  final Map<String, ShopQuoteRequestSummary> requestSummaries;

  QuoteFailure? requestQuotesFailure;
  QuoteFailure? customerQuoteFailure;
  QuoteFailure? quoteHistoryFailure;
  QuoteFailure? publicBusinessFailure;
  QuoteFailure? acceptFailure;
  QuoteFailure? declineFailure;
  QuoteFailure? submitFailure;
  QuoteFailure? shopQuotesFailure;
  QuoteFailure? shopQuoteFailure;
  QuoteFailure? shopQuoteHistoryFailure;
  QuoteFailure? withdrawFailure;
  QuoteFailure? reviseFailure;

  /// Optional per-id overrides for target detail 404 tests.
  final Map<String, QuoteFailure> customerQuoteFailures = {};
  final Map<String, QuoteFailure> shopQuoteFailures = {};

  int requestQuotesCalls = 0;
  int customerQuoteCalls = 0;
  int acceptCalls = 0;
  int declineCalls = 0;
  int quoteHistoryCalls = 0;
  int publicBusinessCalls = 0;
  int submitCalls = 0;
  int shopQuotesCalls = 0;
  int shopQuoteCalls = 0;
  int withdrawCalls = 0;
  int reviseCalls = 0;
  int shopQuoteHistoryCalls = 0;
  int _idCounter = 0;

  String? lastRequestId;
  String? lastCustomerQuoteId;
  String? lastHistoryQuoteId;
  String? lastPublicBusinessId;
  String? lastAcceptQuoteId;
  bool? lastSharePhone;
  String? lastDeclineQuoteId;
  String? lastDeclineReason;
  String? lastSubmitRequestId;
  QuoteCreateInput? lastSubmitInput;
  String? lastShopQuotesLimit;
  String? lastWithdrawQuoteId;
  String? lastReviseQuoteId;
  QuoteCreateInput? lastReviseInput;
  String? lastReviseReason;
  String? lastShopQuoteHistoryId;

  @override
  Future<QuotePage<CustomerQuote>> fetchRequestQuotes(
    String requestId, {
    int limit = 50,
    int offset = 0,
  }) async {
    requestQuotesCalls += 1;
    lastRequestId = requestId;
    if (requestQuotesFailure != null) {
      throw requestQuotesFailure!;
    }
    final matches = customerQuotes
        .where((quote) => quote.repairRequestId == requestId)
        .toList(growable: false);
    final page = matches.skip(offset).take(limit).toList(growable: false);
    return QuotePage<CustomerQuote>(
      items: page,
      total: matches.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<CustomerQuote> fetchCustomerQuote(String id) async {
    customerQuoteCalls += 1;
    lastCustomerQuoteId = id;
    final failure = customerQuoteFailures[id] ?? customerQuoteFailure;
    if (failure != null) {
      throw failure;
    }
    final quote = customerQuotes.where((item) => item.id == id).firstOrNull;
    if (quote == null) {
      throw const QuoteFailure.notFound();
    }
    return quote;
  }

  @override
  Future<CustomerQuote> acceptQuote(
    String id, {
    required bool sharePhone,
  }) async {
    acceptCalls += 1;
    lastAcceptQuoteId = id;
    lastSharePhone = sharePhone;
    if (acceptFailure != null) {
      throw acceptFailure!;
    }
    final index = customerQuotes.indexWhere((quote) => quote.id == id);
    if (index < 0) {
      throw const QuoteFailure.notFound();
    }
    final target = customerQuotes[index];
    if (!target.canAccept) {
      throw const QuoteFailure.notAcceptable();
    }
    final now = DateTime.now().toUtc();
    final isRevision = target.isPendingRevision;
    CustomerQuote? previousAccepted;
    if (isRevision) {
      previousAccepted = customerQuotes
          .where(
            (quote) =>
                quote.repairRequestId == target.repairRequestId &&
                quote.isAccepted,
          )
          .firstOrNull;
    }
    final updated = _copyCustomerQuote(
      target,
      status: QuoteStatus.accepted,
      requestStatus: RepairRequestStatus.accepted,
      acceptedAt: now,
      updatedAt: now,
      sharePhone: isRevision
          ? (previousAccepted?.sharePhone ?? false)
          : sharePhone,
      contactShareConsentAt: isRevision
          ? previousAccepted?.contactShareConsentAt
          : (sharePhone ? now : null),
    );
    for (var i = 0; i < customerQuotes.length; i++) {
      final quote = customerQuotes[i];
      if (quote.repairRequestId != target.repairRequestId) {
        continue;
      }
      if (quote.id == target.id) {
        customerQuotes[i] = updated;
      } else if (isRevision &&
          quote.id == previousAccepted?.id &&
          previousAccepted != null) {
        customerQuotes[i] = _copyCustomerQuote(
          quote,
          status: QuoteStatus.superseded,
          updatedAt: now,
        );
      } else if (!isRevision && quote.status == QuoteStatus.submitted) {
        customerQuotes[i] = _copyCustomerQuote(
          quote,
          status: QuoteStatus.closed,
          requestStatus: RepairRequestStatus.accepted,
          updatedAt: now,
        );
      } else if (quote.status == QuoteStatus.submitted) {
        customerQuotes[i] = _copyCustomerQuote(
          quote,
          requestStatus: RepairRequestStatus.accepted,
          updatedAt: now,
        );
      }
    }
    if (!customerQuotes.any((quote) => quote.id == id)) {
      customerQuotes.add(updated);
    }
    return updated;
  }

  @override
  Future<CustomerQuote> declineQuote(String id, {String? reason}) async {
    declineCalls += 1;
    lastDeclineQuoteId = id;
    lastDeclineReason = reason;
    if (declineFailure != null) {
      throw declineFailure!;
    }
    final index = customerQuotes.indexWhere((quote) => quote.id == id);
    if (index < 0) {
      throw const QuoteFailure.notFound();
    }
    final target = customerQuotes[index];
    if (!target.canDecline) {
      throw const QuoteFailure.notAcceptable();
    }
    final now = DateTime.now().toUtc();
    final updated = _copyCustomerQuote(
      target,
      status: QuoteStatus.declined,
      declinedAt: now,
      updatedAt: now,
    );
    customerQuotes[index] = updated;
    return updated;
  }

  @override
  Future<QuotePage<QuoteHistoryEntry>> fetchQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  }) async {
    quoteHistoryCalls += 1;
    lastHistoryQuoteId = id;
    if (quoteHistoryFailure != null) {
      throw quoteHistoryFailure!;
    }
    return _historyPage(id: id, limit: limit, offset: offset);
  }

  @override
  Future<PublicBusinessProfile> fetchPublicBusiness(String id) async {
    publicBusinessCalls += 1;
    lastPublicBusinessId = id;
    if (publicBusinessFailure != null) {
      throw publicBusinessFailure!;
    }
    final profile = businesses[id];
    if (profile == null) {
      throw const QuoteFailure.notFound();
    }
    return profile;
  }

  @override
  Future<ShopQuote> submitQuote({
    required String requestId,
    required QuoteCreateInput input,
  }) async {
    submitCalls += 1;
    lastSubmitRequestId = requestId;
    lastSubmitInput = input;
    if (submitFailure != null) {
      throw submitFailure!;
    }
    final now = DateTime.now().toUtc();
    _idCounter += 1;
    final summary =
        requestSummaries[requestId] ??
        buildShopQuoteRequestSummary(id: requestId);
    final created = ShopQuote(
      id: '00000000-0000-0000-0000-${(0xd00 + _idCounter).toRadixString(16).padLeft(12, '0')}',
      repairRequestId: requestId,
      request: summary,
      status: QuoteStatus.submitted,
      revisionNo: 1,
      labourCostNpr: input.labourCostNpr,
      partsCostNpr: input.partsCostNpr,
      totalCostNpr: input.totalCostNpr,
      partQuality: input.partQuality,
      estimatedDaysMin: input.estimatedDaysMin,
      estimatedDaysMax: input.estimatedDaysMax,
      expiresAt: now.add(Duration(days: input.expiresInDays)),
      warrantyDays: input.warrantyDays,
      warrantyText: input.warrantyText,
      notes: input.notes,
      conditions: input.conditions,
      sharePhone: false,
      createdAt: now,
      updatedAt: now,
    );
    shopQuotes.insert(0, created);
    return created;
  }

  @override
  Future<QuotePage<ShopQuote>> fetchShopQuotes({
    int limit = 50,
    int offset = 0,
  }) async {
    shopQuotesCalls += 1;
    if (shopQuotesFailure != null) {
      throw shopQuotesFailure!;
    }
    final page = shopQuotes.skip(offset).take(limit).toList(growable: false);
    return QuotePage<ShopQuote>(
      items: page,
      total: shopQuotes.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<ShopQuote> fetchShopQuote(String id) async {
    shopQuoteCalls += 1;
    final failure = shopQuoteFailures[id] ?? shopQuoteFailure;
    if (failure != null) {
      throw failure;
    }
    final quote = shopQuotes.where((item) => item.id == id).firstOrNull;
    if (quote == null) {
      throw const QuoteFailure.notFound();
    }
    return quote;
  }

  @override
  Future<ShopQuote> withdrawShopQuote(String id) async {
    withdrawCalls += 1;
    lastWithdrawQuoteId = id;
    if (withdrawFailure != null) {
      throw withdrawFailure!;
    }
    final index = shopQuotes.indexWhere((quote) => quote.id == id);
    if (index < 0) {
      throw const QuoteFailure.notFound();
    }
    final target = shopQuotes[index];
    if (!target.canWithdraw) {
      throw const QuoteFailure.notAcceptable();
    }
    final now = DateTime.now().toUtc();
    final updated = _copyShopQuote(
      target,
      status: QuoteStatus.withdrawn,
      withdrawnAt: now,
      updatedAt: now,
    );
    shopQuotes[index] = updated;
    return updated;
  }

  @override
  Future<ShopQuote> reviseShopQuote(
    String id, {
    required QuoteCreateInput input,
    required String reason,
  }) async {
    reviseCalls += 1;
    lastReviseQuoteId = id;
    lastReviseInput = input;
    lastReviseReason = reason;
    if (reviseFailure != null) {
      throw reviseFailure!;
    }
    final index = shopQuotes.indexWhere((quote) => quote.id == id);
    if (index < 0) {
      throw const QuoteFailure.notFound();
    }
    final target = shopQuotes[index];
    if (!target.canRevise) {
      throw const QuoteFailure.notAcceptable();
    }
    final now = DateTime.now().toUtc();
    _idCounter += 1;
    final revision = ShopQuote(
      id: '00000000-0000-0000-0000-${(0xe00 + _idCounter).toRadixString(16).padLeft(12, '0')}',
      repairRequestId: target.repairRequestId,
      request: target.request,
      status: QuoteStatus.submitted,
      revisionNo: target.revisionNo + 1,
      supersedesQuote: QuoteSupersedesSummary(
        id: target.id,
        revisionNo: target.revisionNo,
        status: target.status,
        totalCostNpr: target.totalCostNpr,
      ),
      revisionReason: reason,
      labourCostNpr: input.labourCostNpr,
      partsCostNpr: input.partsCostNpr,
      totalCostNpr: input.totalCostNpr,
      partQuality: input.partQuality,
      estimatedDaysMin: input.estimatedDaysMin,
      estimatedDaysMax: input.estimatedDaysMax,
      expiresAt: now.add(Duration(days: input.expiresInDays)),
      warrantyDays: input.warrantyDays,
      warrantyText: input.warrantyText,
      notes: input.notes,
      conditions: input.conditions,
      viewedAt: null,
      acceptedAt: null,
      declinedAt: null,
      withdrawnAt: null,
      sharePhone: target.sharePhone,
      contactShareConsentAt: target.contactShareConsentAt,
      customerContact: null,
      createdAt: now,
      updatedAt: now,
    );
    if (target.status == QuoteStatus.submitted) {
      shopQuotes[index] = _copyShopQuote(
        target,
        status: QuoteStatus.superseded,
        updatedAt: now,
      );
    }
    shopQuotes.insert(0, revision);
    return revision;
  }

  @override
  Future<QuotePage<QuoteHistoryEntry>> fetchShopQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  }) async {
    shopQuoteHistoryCalls += 1;
    lastShopQuoteHistoryId = id;
    if (shopQuoteHistoryFailure != null) {
      throw shopQuoteHistoryFailure!;
    }
    return _historyPage(id: id, limit: limit, offset: offset);
  }

  QuotePage<QuoteHistoryEntry> _historyPage({
    required String id,
    required int limit,
    required int offset,
  }) {
    final entries = histories[id] ?? const <QuoteHistoryEntry>[];
    final page = entries.skip(offset).take(limit).toList(growable: false);
    return QuotePage<QuoteHistoryEntry>(
      items: page,
      total: entries.length,
      limit: limit,
      offset: offset,
    );
  }
}
