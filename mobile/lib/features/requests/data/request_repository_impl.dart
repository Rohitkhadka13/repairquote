import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../domain/request_failure.dart';
import '../domain/request_models.dart';
import '../domain/request_repository.dart';
import 'request_api_client.dart';
import 'request_failure_mapper.dart';

class RequestRepositoryImpl implements RequestRepository {
  RequestRepositoryImpl({required RequestApiClient client}) : _client = client;

  final RequestApiClient _client;

  @override
  Future<RepairRequestPage> fetchRequests({
    RepairRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) {
    return _guard(
      () => _client.fetchRequests(status: status, limit: limit, offset: offset),
    );
  }

  @override
  Future<RepairRequest> fetchRequest(String id) {
    return _guard(() => _client.fetchRequest(id));
  }

  @override
  Future<RepairRequest> createDraft({
    required String clientRequestId,
    required String deviceModelId,
  }) {
    return _guard(
      () => _client.createDraft(
        clientRequestId: clientRequestId,
        deviceModelId: deviceModelId,
      ),
    );
  }

  @override
  Future<RepairRequest> createUnlistedDeviceDraft({
    required String clientRequestId,
    required String customDeviceLabel,
  }) {
    return _guard(
      () => _client.createDraft(
        clientRequestId: clientRequestId,
        customDeviceLabel: customDeviceLabel,
      ),
    );
  }

  @override
  Future<RepairRequest> updateDevice(
    String id, {
    required String deviceModelId,
  }) {
    return _guard(
      () => _client.updateRequest(id, {'device_model_id': deviceModelId}),
    );
  }

  @override
  Future<RepairRequest> updateUnlistedDevice(
    String id, {
    required String customDeviceLabel,
  }) {
    return _guard(
      () =>
          _client.updateRequest(id, {'custom_device_label': customDeviceLabel}),
    );
  }

  @override
  Future<RepairRequest> updateProblem(
    String id, {
    required String repairCategoryId,
    required String description,
  }) {
    return _guard(
      () => _client.updateRequest(id, {
        'repair_category_id': repairCategoryId,
        'description': description,
      }),
    );
  }

  @override
  Future<RepairRequest> updateArea(String id, {required String areaId}) {
    return _guard(() => _client.updateRequest(id, {'area_id': areaId}));
  }

  @override
  Future<RepairRequest> submitRequest(String id) {
    return _guard(() => _client.submitRequest(id));
  }

  @override
  Future<RepairRequest> cancelRequest(String id) {
    return _guard(() => _client.cancelRequest(id));
  }

  @override
  Future<RepairRequestImage> uploadImage(
    String requestId, {
    required String filename,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  }) {
    return _guard(
      () => _client.uploadImage(
        requestId,
        filename: filename,
        bytes: bytes,
        onProgress: onProgress,
      ),
    );
  }

  @override
  Future<void> deleteImage(String requestId, String imageId) {
    return _guard(() => _client.deleteImage(requestId, imageId));
  }

  @override
  Future<Uint8List> loadImage(String url) async {
    final bytes = await _guard(() => _client.loadImage(url));
    return Uint8List.fromList(bytes);
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw mapRequestDioException(exception);
    } on FormatException {
      throw const RequestFailure.server();
    }
  }
}
