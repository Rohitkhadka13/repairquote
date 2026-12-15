import 'dart:convert';
import 'dart:typed_data';

import 'package:repairquote/features/catalog/domain/catalog_models.dart';
import 'package:repairquote/features/requests/domain/request_failure.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/requests/domain/request_repository.dart';

import 'catalog_test_data.dart';

final Uint8List tinyPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

RepairRequest buildRequest({
  String id = '00000000-0000-0000-0000-000000000901',
  String clientRequestId = 'client-request-1',
  RepairRequestStatus status = RepairRequestStatus.draft,
  DeviceModel? deviceModel = galaxyA15,
  String? customDeviceLabel,
  RepairCategory? repairCategory,
  String? description,
  RequestArea? area,
  List<RepairRequestImage> images = const [],
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? submittedAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 2, 1, 9);
  return RepairRequest(
    id: id,
    clientRequestId: clientRequestId,
    status: status,
    deviceModel: deviceModel,
    customDeviceLabel: customDeviceLabel,
    repairCategory: repairCategory,
    description: description,
    area: area,
    images: images,
    createdAt: created,
    updatedAt: updatedAt ?? created,
    submittedAt: submittedAt,
  );
}

RepairRequestImage buildImage({
  String id = '00000000-0000-0000-0000-000000000a01',
  String requestId = '00000000-0000-0000-0000-000000000901',
  int index = 1,
}) {
  return RepairRequestImage(
    id: id,
    contentType: 'image/jpeg',
    byteSize: tinyPngBytes.length,
    width: 1,
    height: 1,
    createdAt: DateTime.utc(2026, 2, 1, 9),
    url: '/api/v1/repair-requests/$requestId/images/$id',
  );
}

/// In-memory request repository for unit and widget tests.
class FakeRequestRepository implements RequestRepository {
  FakeRequestRepository({List<RepairRequest>? requests})
    : requests = [...?requests];

  final List<RepairRequest> requests;
  RequestFailure? fetchFailure;
  RequestFailure? createFailure;
  RequestFailure? updateFailure;
  RequestFailure? uploadFailure;
  RequestFailure? submitFailure;
  RequestFailure? cancelFailure;
  RequestFailure? imageFailure;

  int fetchListCalls = 0;
  int fetchCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int submitCalls = 0;
  int cancelCalls = 0;
  int uploadCalls = 0;
  int deleteCalls = 0;
  int loadImageCalls = 0;
  int _idCounter = 0;

  String? lastUploadedFilename;
  Uint8List? lastUploadedBytes;

  @override
  Future<RepairRequestPage> fetchRequests({
    RepairRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) async {
    fetchListCalls += 1;
    if (fetchFailure != null) {
      throw fetchFailure!;
    }
    final matches = status == null
        ? requests
        : requests.where((request) => request.status == status).toList();
    return RepairRequestPage(
      items: matches,
      total: matches.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<RepairRequest> fetchRequest(String id) async {
    fetchCalls += 1;
    if (fetchFailure != null) {
      throw fetchFailure!;
    }
    return _find(id);
  }

  @override
  Future<RepairRequest> createDraft({
    required String clientRequestId,
    required String deviceModelId,
  }) {
    return _createDraft(
      clientRequestId: clientRequestId,
      deviceModel: [
        galaxyA15,
        galaxyS24,
        redmiNote13,
      ].firstWhere((model) => model.id == deviceModelId),
    );
  }

  @override
  Future<RepairRequest> createUnlistedDeviceDraft({
    required String clientRequestId,
    required String customDeviceLabel,
  }) {
    return _createDraft(
      clientRequestId: clientRequestId,
      customDeviceLabel: customDeviceLabel,
    );
  }

  Future<RepairRequest> _createDraft({
    required String clientRequestId,
    DeviceModel? deviceModel,
    String? customDeviceLabel,
  }) async {
    createCalls += 1;
    if (createFailure != null) {
      throw createFailure!;
    }
    final existing = requests
        .where((request) => request.clientRequestId == clientRequestId)
        .firstOrNull;
    if (existing != null) {
      return existing;
    }
    _idCounter += 1;
    final draft = buildRequest(
      id: '00000000-0000-0000-0000-${(_idCounter + 900).toString().padLeft(12, '0')}',
      clientRequestId: clientRequestId,
      deviceModel: deviceModel,
      customDeviceLabel: customDeviceLabel,
    );
    requests.insert(0, draft);
    return draft;
  }

  @override
  Future<RepairRequest> updateDevice(
    String id, {
    required String deviceModelId,
  }) {
    return _update(
      id,
      (request) => request.copyWith(
        deviceModel: [
          galaxyA15,
          galaxyS24,
          redmiNote13,
        ].firstWhere((model) => model.id == deviceModelId),
        customDeviceLabel: '',
      ),
    );
  }

  @override
  Future<RepairRequest> updateUnlistedDevice(
    String id, {
    required String customDeviceLabel,
  }) async {
    updateCalls += 1;
    if (updateFailure != null) {
      throw updateFailure!;
    }
    final index = requests.indexWhere((request) => request.id == id);
    if (index < 0) {
      throw const RequestFailure.notFound();
    }
    final current = requests[index];
    final updated = RepairRequest(
      id: current.id,
      clientRequestId: current.clientRequestId,
      status: current.status,
      customDeviceLabel: customDeviceLabel,
      repairCategory: current.repairCategory,
      description: current.description,
      area: current.area,
      images: current.images,
      createdAt: current.createdAt,
      updatedAt: DateTime.utc(2026, 2, 1, 10),
      submittedAt: current.submittedAt,
      cancelledAt: current.cancelledAt,
      expiredAt: current.expiredAt,
      expiresAt: current.expiresAt,
    );
    requests[index] = updated;
    return updated;
  }

  @override
  Future<RepairRequest> updateProblem(
    String id, {
    required String repairCategoryId,
    required String description,
  }) {
    return _update(
      id,
      (request) => request.copyWith(
        repairCategory: [
          screenRepair,
          batteryRepair,
        ].firstWhere((category) => category.id == repairCategoryId),
        description: description,
      ),
    );
  }

  @override
  Future<RepairRequest> updateArea(String id, {required String areaId}) {
    return _update(id, (request) {
      final area = [
        thamelArea,
        baneshworArea,
        patanArea,
      ].firstWhere((area) => area.id == areaId);
      final district = [
        kathmanduDistrict,
        lalitpurDistrict,
      ].firstWhere((district) => district.id == area.districtId);
      return request.copyWith(
        area: RequestArea(
          id: area.id,
          districtId: district.id,
          districtName: district.name,
          name: area.name,
        ),
      );
    });
  }

  Future<RepairRequest> _update(
    String id,
    RepairRequest Function(RepairRequest request) change,
  ) async {
    updateCalls += 1;
    if (updateFailure != null) {
      throw updateFailure!;
    }
    final index = requests.indexWhere((request) => request.id == id);
    if (index < 0) {
      throw const RequestFailure.notFound();
    }
    final updated = change(
      requests[index],
    ).copyWith(updatedAt: DateTime.utc(2026, 2, 1, 10));
    requests[index] = updated;
    return updated;
  }

  @override
  Future<RepairRequest> submitRequest(String id) async {
    submitCalls += 1;
    if (submitFailure != null) {
      throw submitFailure!;
    }
    return _update(
      id,
      (request) => request.copyWith(
        status: RepairRequestStatus.submitted,
        submittedAt: DateTime.utc(2026, 2, 1, 10),
      ),
    );
  }

  @override
  Future<RepairRequest> cancelRequest(String id) async {
    cancelCalls += 1;
    if (cancelFailure != null) {
      throw cancelFailure!;
    }
    return _update(
      id,
      (request) => request.copyWith(status: RepairRequestStatus.cancelled),
    );
  }

  @override
  Future<RepairRequestImage> uploadImage(
    String requestId, {
    required String filename,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  }) async {
    uploadCalls += 1;
    lastUploadedFilename = filename;
    lastUploadedBytes = bytes;
    if (uploadFailure != null) {
      throw uploadFailure!;
    }
    onProgress?.call(1);
    final image = buildImage(
      id: '00000000-0000-0000-0000-${(0xa00 + uploadCalls).toRadixString(16)}',
      requestId: requestId,
      index: uploadCalls,
    );
    final index = requests.indexWhere((request) => request.id == requestId);
    if (index >= 0) {
      requests[index] = requests[index].copyWith(
        images: [...requests[index].images, image],
      );
    }
    return image;
  }

  @override
  Future<void> deleteImage(String requestId, String imageId) async {
    deleteCalls += 1;
    if (imageFailure != null) {
      throw imageFailure!;
    }
    final index = requests.indexWhere((request) => request.id == requestId);
    if (index >= 0) {
      requests[index] = requests[index].copyWith(
        images: requests[index].images
            .where((image) => image.id != imageId)
            .toList(growable: false),
      );
    }
  }

  @override
  Future<Uint8List> loadImage(String url) async {
    loadImageCalls += 1;
    if (imageFailure != null) {
      throw imageFailure!;
    }
    return tinyPngBytes;
  }

  RepairRequest _find(String id) {
    final request = requests.where((request) => request.id == id).firstOrNull;
    if (request == null) {
      throw const RequestFailure.notFound();
    }
    return request;
  }
}

class FakePhotoPicker implements PhotoPicker {
  PickedPhoto? photo;
  Object? error;
  int calls = 0;

  @override
  Future<PickedPhoto?> pickPhoto() async {
    calls += 1;
    if (error != null) {
      throw error!;
    }
    return photo;
  }
}
