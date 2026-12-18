import '../../catalog/domain/catalog_models.dart';
import '../../requests/domain/request_models.dart';

/// Approval lifecycle of a business profile.
enum BusinessStatus {
  pending,
  active,
  suspended,
  closed;

  static BusinessStatus fromApi(String value) {
    return switch (value) {
      'pending' => BusinessStatus.pending,
      'active' => BusinessStatus.active,
      'suspended' => BusinessStatus.suspended,
      'closed' => BusinessStatus.closed,
      _ => throw FormatException('Unknown business status: $value'),
    };
  }

  String get apiValue => name;

  bool get isActive => this == BusinessStatus.active;
}

/// An area as attached to a business location or service area.
class ShopArea {
  const ShopArea({
    required this.id,
    required this.districtId,
    required this.districtName,
    required this.name,
  });

  final String id;
  final String districtId;
  final String districtName;
  final String name;

  String get label => '$name, $districtName';
}

/// A repair category a shop has opted into.
class ShopCategory {
  const ShopCategory({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;
}

/// The shop's primary location.
class ShopLocation {
  const ShopLocation({
    required this.id,
    required this.area,
    this.addressLine,
    this.landmark,
    required this.isPrimary,
  });

  final String id;
  final ShopArea area;
  final String? addressLine;
  final String? landmark;
  final bool isPrimary;
}

/// Owner-scoped business profile returned by `/shop/business`.
class BusinessProfile {
  const BusinessProfile({
    required this.id,
    required this.name,
    this.description,
    required this.phone,
    required this.status,
    this.location,
    required this.serviceAreas,
    required this.repairCategories,
    required this.createdAt,
    required this.updatedAt,
    this.approvedAt,
  });

  final String id;
  final String name;
  final String? description;
  final String phone;
  final BusinessStatus status;
  final ShopLocation? location;
  final List<ShopArea> serviceAreas;
  final List<ShopCategory> repairCategories;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? approvedAt;

  String get primaryAreaLabel => location?.area.label ?? '';

  List<String> get repairCategoryIds =>
      repairCategories.map((category) => category.id).toList(growable: false);

  List<String> get serviceAreaIds =>
      serviceAreas.map((area) => area.id).toList(growable: false);
}

/// Editable shop profile fields submitted together.
class ShopBusinessInput {
  const ShopBusinessInput({
    required this.name,
    this.description,
    required this.phone,
    required this.areaId,
    this.addressLine,
    this.landmark,
  });

  final String name;
  final String? description;
  final String phone;
  final String areaId;
  final String? addressLine;
  final String? landmark;
}

/// A privacy-safe repair request as shown to an eligible active shop.
///
/// Customer name, phone, email, and exact address are intentionally absent.
class ShopRequest {
  const ShopRequest({
    required this.id,
    required this.status,
    required this.images,
    this.deviceModel,
    this.customDeviceLabel,
    this.repairCategory,
    this.description,
    this.area,
    this.submittedAt,
    this.expiresAt,
  });

  final String id;
  final RepairRequestStatus status;
  final DeviceModel? deviceModel;
  final String? customDeviceLabel;
  final RepairCategory? repairCategory;
  final String? description;
  final RequestArea? area;
  final List<RepairRequestImage> images;
  final DateTime? submittedAt;
  final DateTime? expiresAt;

  int get imageCount => images.length;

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

/// One page of eligible open requests for the shop inbox.
class ShopRequestPage {
  const ShopRequestPage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<ShopRequest> items;
  final int total;
  final int limit;
  final int offset;
}
