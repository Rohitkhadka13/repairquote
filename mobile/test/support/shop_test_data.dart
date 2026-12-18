import 'dart:typed_data';

import 'package:repairquote/features/catalog/domain/catalog_models.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';
import 'package:repairquote/features/shop/domain/shop_repository.dart';

import 'catalog_test_data.dart';
import 'request_test_data.dart';

const ShopArea thamelShopArea = ShopArea(
  id: '00000000-0000-0000-0000-000000000501',
  districtId: '00000000-0000-0000-0000-000000000401',
  districtName: 'Kathmandu',
  name: 'Thamel',
);
const ShopArea baneshworShopArea = ShopArea(
  id: '00000000-0000-0000-0000-000000000502',
  districtId: '00000000-0000-0000-0000-000000000401',
  districtName: 'Kathmandu',
  name: 'New Baneshwor',
);
const ShopArea patanShopArea = ShopArea(
  id: '00000000-0000-0000-0000-000000000503',
  districtId: '00000000-0000-0000-0000-000000000402',
  districtName: 'Lalitpur',
  name: 'Patan',
);

const ShopCategory screenShopCategory = ShopCategory(
  id: '00000000-0000-0000-0000-000000000301',
  name: 'Screen replacement',
  slug: 'screen-replacement',
);
const ShopCategory batteryShopCategory = ShopCategory(
  id: '00000000-0000-0000-0000-000000000302',
  name: 'Battery replacement',
  slug: 'battery-replacement',
);

const shopLocationId = '00000000-0000-0000-0000-000000000711';
const businessId = '00000000-0000-0000-0000-000000000701';
const shopRequestId = '00000000-0000-0000-0000-000000000801';
const shopImageId = '00000000-0000-0000-0000-000000000a11';

BusinessProfile buildBusinessProfile({
  String id = businessId,
  String name = 'Himalaya Phone Care',
  String? description = 'Screen and battery repairs in New Baneshwor.',
  String phone = '+9779812345678',
  BusinessStatus status = BusinessStatus.pending,
  ShopLocation? location,
  List<ShopArea> serviceAreas = const [baneshworShopArea, thamelShopArea],
  List<ShopCategory> repairCategories = const [
    screenShopCategory,
    batteryShopCategory,
  ],
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? approvedAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 2, 1, 9);
  return BusinessProfile(
    id: id,
    name: name,
    description: description,
    phone: phone,
    status: status,
    location:
        location ??
        const ShopLocation(
          id: shopLocationId,
          area: baneshworShopArea,
          addressLine: 'Near Baneshwor Chowk',
          landmark: 'Opposite the bank',
          isPrimary: true,
        ),
    serviceAreas: serviceAreas,
    repairCategories: repairCategories,
    createdAt: created,
    updatedAt: updatedAt ?? created,
    approvedAt:
        approvedAt ??
        (status == BusinessStatus.active ? DateTime.utc(2026, 2, 2, 9) : null),
  );
}

ShopRequest buildShopRequest({
  String id = shopRequestId,
  RepairRequestStatus status = RepairRequestStatus.submitted,
  DeviceModel? deviceModel = galaxyA15,
  String? customDeviceLabel,
  RepairCategory? repairCategory = screenRepair,
  String? description = 'Cracked screen on the top-right corner.',
  RequestArea? area = const RequestArea(
    id: '00000000-0000-0000-0000-000000000501',
    districtId: '00000000-0000-0000-0000-000000000401',
    districtName: 'Kathmandu',
    name: 'Thamel',
  ),
  List<RepairRequestImage>? images,
  DateTime? submittedAt,
  DateTime? expiresAt,
}) {
  final submitted = submittedAt ?? DateTime.utc(2026, 2, 3, 10);
  return ShopRequest(
    id: id,
    status: status,
    deviceModel: deviceModel,
    customDeviceLabel: customDeviceLabel,
    repairCategory: repairCategory,
    description: description,
    area: area,
    images: images ?? [buildImage(id: shopImageId, requestId: id)],
    submittedAt: submitted,
    expiresAt: expiresAt ?? submitted.add(const Duration(days: 14)),
  );
}

/// In-memory shop repository for cubit and widget tests.
class FakeShopRepository implements ShopRepository {
  FakeShopRepository({
    this.business,
    List<ShopRequest>? requests,
    this.inboxTotal,
  }) : requests = [...?requests];

  BusinessProfile? business;
  final List<ShopRequest> requests;
  int? inboxTotal;

  ShopFailure? fetchBusinessFailure;
  ShopFailure? createFailure;
  ShopFailure? updateFailure;
  ShopFailure? categoriesFailure;
  ShopFailure? areasFailure;
  ShopFailure? inboxFailure;
  ShopFailure? requestFailure;
  ShopFailure? imageFailure;

  int fetchBusinessCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int replaceCategoriesCalls = 0;
  int replaceServiceAreasCalls = 0;
  int inboxCalls = 0;
  int requestCalls = 0;
  int loadImageCalls = 0;
  final List<String> callOrder = [];

  ShopBusinessInput? lastCreatedInput;
  List<String>? lastCreatedServiceAreaIds;
  List<String>? lastCreatedRepairCategoryIds;
  ShopBusinessInput? lastUpdatedInput;
  List<String>? lastRepairCategoryIds;
  List<String>? lastServiceAreaIds;
  String? lastRequestId;
  String? lastImageUrl;
  int? lastInboxLimit;
  int? lastInboxOffset;

  @override
  Future<BusinessProfile?> fetchBusiness() async {
    fetchBusinessCalls += 1;
    callOrder.add('fetchBusiness');
    if (fetchBusinessFailure != null) {
      throw fetchBusinessFailure!;
    }
    return business;
  }

  @override
  Future<BusinessProfile> createBusiness({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  }) async {
    createCalls += 1;
    callOrder.add('createBusiness');
    lastCreatedInput = input;
    lastCreatedServiceAreaIds = [...serviceAreaIds];
    lastCreatedRepairCategoryIds = [...repairCategoryIds];
    if (createFailure != null) {
      throw createFailure!;
    }
    final created = buildBusinessProfile(
      name: input.name,
      description: input.description,
      phone: input.phone,
      status: BusinessStatus.pending,
      location: ShopLocation(
        id: shopLocationId,
        area: _shopArea(input.areaId),
        addressLine: input.addressLine,
        landmark: input.landmark,
        isPrimary: true,
      ),
      serviceAreas: serviceAreaIds.map(_shopArea).toList(growable: false),
      repairCategories: repairCategoryIds
          .map(_shopCategory)
          .toList(growable: false),
    );
    business = created;
    return created;
  }

  @override
  Future<BusinessProfile> updateBusiness({
    required ShopBusinessInput input,
  }) async {
    updateCalls += 1;
    callOrder.add('updateBusiness');
    lastUpdatedInput = input;
    if (updateFailure != null) {
      throw updateFailure!;
    }
    final current = business;
    if (current == null) {
      throw const ShopFailure.notFound();
    }
    final primaryArea = _shopArea(input.areaId);
    final serviceAreas = [...current.serviceAreas];
    if (!serviceAreas.any((area) => area.id == primaryArea.id)) {
      serviceAreas.add(primaryArea);
    }
    final updated = BusinessProfile(
      id: current.id,
      name: input.name,
      description: input.description,
      phone: input.phone,
      status: current.status,
      location: ShopLocation(
        id: current.location?.id ?? shopLocationId,
        area: primaryArea,
        addressLine: input.addressLine,
        landmark: input.landmark,
        isPrimary: true,
      ),
      serviceAreas: serviceAreas,
      repairCategories: current.repairCategories,
      createdAt: current.createdAt,
      updatedAt: DateTime.utc(2026, 2, 5, 10),
      approvedAt: current.approvedAt,
    );
    business = updated;
    return updated;
  }

  @override
  Future<BusinessProfile> replaceRepairCategories(
    List<String> categoryIds,
  ) async {
    replaceCategoriesCalls += 1;
    callOrder.add('replaceCategories');
    lastRepairCategoryIds = [...categoryIds];
    if (categoriesFailure != null) {
      throw categoriesFailure!;
    }
    final current = business;
    if (current == null) {
      throw const ShopFailure.notFound();
    }
    final updated = BusinessProfile(
      id: current.id,
      name: current.name,
      description: current.description,
      phone: current.phone,
      status: current.status,
      location: current.location,
      serviceAreas: current.serviceAreas,
      repairCategories: categoryIds.map(_shopCategory).toList(growable: false),
      createdAt: current.createdAt,
      updatedAt: DateTime.utc(2026, 2, 5, 10),
      approvedAt: current.approvedAt,
    );
    business = updated;
    return updated;
  }

  @override
  Future<BusinessProfile> replaceServiceAreas(List<String> areaIds) async {
    replaceServiceAreasCalls += 1;
    callOrder.add('replaceServiceAreas');
    lastServiceAreaIds = [...areaIds];
    if (areasFailure != null) {
      throw areasFailure!;
    }
    final current = business;
    if (current == null) {
      throw const ShopFailure.notFound();
    }
    final primaryAreaId = current.location?.area.id;
    if (primaryAreaId != null && !areaIds.contains(primaryAreaId)) {
      throw const ShopFailure.validation(
        fieldErrors: {
          'service_area_ids':
              'Include the primary location area in your service areas.',
        },
      );
    }
    final updated = BusinessProfile(
      id: current.id,
      name: current.name,
      description: current.description,
      phone: current.phone,
      status: current.status,
      location: current.location,
      serviceAreas: areaIds.map(_shopArea).toList(growable: false),
      repairCategories: current.repairCategories,
      createdAt: current.createdAt,
      updatedAt: DateTime.utc(2026, 2, 5, 10),
      approvedAt: current.approvedAt,
    );
    business = updated;
    return updated;
  }

  @override
  Future<ShopRequestPage> fetchInbox({int limit = 50, int offset = 0}) async {
    inboxCalls += 1;
    callOrder.add('fetchInbox');
    lastInboxLimit = limit;
    lastInboxOffset = offset;
    if (inboxFailure != null) {
      throw inboxFailure!;
    }
    return ShopRequestPage(
      items: List<ShopRequest>.of(requests),
      total: inboxTotal ?? requests.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<ShopRequest> fetchRequest(String id) async {
    requestCalls += 1;
    callOrder.add('fetchRequest');
    lastRequestId = id;
    if (requestFailure != null) {
      throw requestFailure!;
    }
    for (final request in requests) {
      if (request.id == id) {
        return request;
      }
    }
    throw const ShopFailure.notFound();
  }

  @override
  Future<Uint8List> loadImage(String url) async {
    loadImageCalls += 1;
    callOrder.add('loadImage');
    lastImageUrl = url;
    if (imageFailure != null) {
      throw imageFailure!;
    }
    return tinyPngBytes;
  }
}

ShopArea _shopArea(String id) {
  return switch (id) {
    '00000000-0000-0000-0000-000000000501' => thamelShopArea,
    '00000000-0000-0000-0000-000000000502' => baneshworShopArea,
    '00000000-0000-0000-0000-000000000503' => patanShopArea,
    _ => ShopArea(
      id: id,
      districtId: kathmanduDistrict.id,
      districtName: kathmanduDistrict.name,
      name: id,
    ),
  };
}

ShopCategory _shopCategory(String id) {
  return switch (id) {
    '00000000-0000-0000-0000-000000000301' => screenShopCategory,
    '00000000-0000-0000-0000-000000000302' => batteryShopCategory,
    _ => ShopCategory(id: id, name: id, slug: id),
  };
}
