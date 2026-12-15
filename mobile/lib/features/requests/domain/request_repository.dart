import 'dart:typed_data';

import 'request_models.dart';

/// A compressed photo selected by the consumer.
class PickedPhoto {
  const PickedPhoto({required this.filename, required this.bytes});

  final String filename;
  final Uint8List bytes;
}

/// Opens the platform photo picker. Abstracted for tests and future sources.
abstract interface class PhotoPicker {
  Future<PickedPhoto?> pickPhoto();
}

/// Owner-scoped repair request and private image operations.
abstract interface class RequestRepository {
  Future<RepairRequestPage> fetchRequests({
    RepairRequestStatus? status,
    int limit = 50,
    int offset = 0,
  });

  Future<RepairRequest> fetchRequest(String id);

  Future<RepairRequest> createDraft({
    required String clientRequestId,
    required String deviceModelId,
  });

  Future<RepairRequest> createUnlistedDeviceDraft({
    required String clientRequestId,
    required String customDeviceLabel,
  });

  Future<RepairRequest> updateDevice(
    String id, {
    required String deviceModelId,
  });

  Future<RepairRequest> updateUnlistedDevice(
    String id, {
    required String customDeviceLabel,
  });

  Future<RepairRequest> updateProblem(
    String id, {
    required String repairCategoryId,
    required String description,
  });

  Future<RepairRequest> updateArea(String id, {required String areaId});

  Future<RepairRequest> submitRequest(String id);

  Future<RepairRequest> cancelRequest(String id);

  Future<RepairRequestImage> uploadImage(
    String requestId, {
    required String filename,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteImage(String requestId, String imageId);

  /// Loads a private image through the authenticated API.
  Future<Uint8List> loadImage(String url);
}
