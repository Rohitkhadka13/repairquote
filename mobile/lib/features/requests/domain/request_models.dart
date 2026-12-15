import '../../catalog/domain/catalog_models.dart';

/// Maximum number of photos accepted per request.
const int maxPhotosPerRequest = 3;

/// Raw upload cap enforced by the API for one image.
const int maxImageUploadBytes = 8 * 1024 * 1024;

/// Lifecycle of a consumer repair request.
enum RepairRequestStatus {
  draft,
  submitted,
  accepted,
  cancelled,
  expired;

  static RepairRequestStatus fromApi(String value) {
    return switch (value) {
      'draft' => RepairRequestStatus.draft,
      'submitted' => RepairRequestStatus.submitted,
      'accepted' => RepairRequestStatus.accepted,
      'cancelled' => RepairRequestStatus.cancelled,
      'expired' => RepairRequestStatus.expired,
      _ => throw FormatException('Unknown repair request status: $value'),
    };
  }

  String get apiValue => name;

  bool get isOpen =>
      this == RepairRequestStatus.draft ||
      this == RepairRequestStatus.submitted;
}

/// The district and area attached to a repair request.
class RequestArea {
  const RequestArea({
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

/// A private photo attached to a request. The URL is authenticated.
class RepairRequestImage {
  const RepairRequestImage({
    required this.id,
    required this.contentType,
    required this.byteSize,
    required this.width,
    required this.height,
    required this.createdAt,
    required this.url,
  });

  final String id;
  final String contentType;
  final int byteSize;
  final int width;
  final int height;
  final DateTime createdAt;
  final String url;
}

/// A consumer's repair request as returned by the owner-only API.
class RepairRequest {
  const RepairRequest({
    required this.id,
    required this.clientRequestId,
    required this.status,
    required this.images,
    required this.createdAt,
    required this.updatedAt,
    this.deviceModel,
    this.customDeviceLabel,
    this.repairCategory,
    this.description,
    this.area,
    this.submittedAt,
    this.cancelledAt,
    this.expiredAt,
    this.expiresAt,
  });

  final String id;
  final String clientRequestId;
  final RepairRequestStatus status;
  final DeviceModel? deviceModel;
  final String? customDeviceLabel;
  final RepairCategory? repairCategory;
  final String? description;
  final RequestArea? area;
  final List<RepairRequestImage> images;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? submittedAt;
  final DateTime? cancelledAt;
  final DateTime? expiredAt;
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

  bool get isDraft => status == RepairRequestStatus.draft;

  bool get isCompleteForSubmit =>
      deviceModel != null || (customDeviceLabel?.trim().isNotEmpty ?? false);

  RepairRequest copyWith({
    RepairRequestStatus? status,
    DeviceModel? deviceModel,
    String? customDeviceLabel,
    RepairCategory? repairCategory,
    String? description,
    RequestArea? area,
    List<RepairRequestImage>? images,
    DateTime? updatedAt,
    DateTime? submittedAt,
    DateTime? cancelledAt,
    DateTime? expiredAt,
    DateTime? expiresAt,
  }) {
    return RepairRequest(
      id: id,
      clientRequestId: clientRequestId,
      status: status ?? this.status,
      deviceModel: deviceModel ?? this.deviceModel,
      customDeviceLabel: customDeviceLabel ?? this.customDeviceLabel,
      repairCategory: repairCategory ?? this.repairCategory,
      description: description ?? this.description,
      area: area ?? this.area,
      images: images ?? this.images,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      expiredAt: expiredAt ?? this.expiredAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}

/// One page of owner-scoped requests.
class RepairRequestPage {
  const RepairRequestPage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<RepairRequest> items;
  final int total;
  final int limit;
  final int offset;
}
