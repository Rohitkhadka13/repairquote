import 'package:dio/dio.dart';

import '../domain/request_models.dart';
import 'dto/request_dtos.dart';

/// Thin HTTP client for owner-scoped repair requests and private images.
class RequestApiClient {
  RequestApiClient({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<RepairRequestPage> fetchRequests({
    RepairRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get<dynamic>(
      '/repair-requests',
      queryParameters: {
        if (status != null) 'status': status.apiValue,
        'limit': limit,
        'offset': offset,
      },
    );
    return _page(response);
  }

  Future<RepairRequest> fetchRequest(String id) async {
    final response = await _dio.get<dynamic>('/repair-requests/$id');
    return _request(response);
  }

  Future<RepairRequest> createDraft({
    required String clientRequestId,
    String? deviceModelId,
    String? customDeviceLabel,
  }) async {
    final data = <String, dynamic>{'client_request_id': clientRequestId};
    if (deviceModelId != null) {
      data['device_model_id'] = deviceModelId;
    }
    if (customDeviceLabel != null) {
      data['custom_device_label'] = customDeviceLabel;
    }
    final response = await _dio.post<dynamic>('/repair-requests', data: data);
    return _request(response);
  }

  Future<RepairRequest> updateRequest(
    String id,
    Map<String, dynamic> patch,
  ) async {
    final response = await _dio.patch<dynamic>(
      '/repair-requests/$id',
      data: patch,
    );
    return _request(response);
  }

  Future<RepairRequest> submitRequest(String id) async {
    final response = await _dio.post<dynamic>('/repair-requests/$id/submit');
    return _request(response);
  }

  Future<RepairRequest> cancelRequest(String id) async {
    final response = await _dio.post<dynamic>('/repair-requests/$id/cancel');
    return _request(response);
  }

  Future<RepairRequestImage> uploadImage(
    String requestId, {
    required String filename,
    required List<int> bytes,
    void Function(double progress)? onProgress,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final response = await _dio.post<dynamic>(
      '/repair-requests/$requestId/images',
      data: form,
      onSendProgress: onProgress == null
          ? null
          : (sent, total) {
              if (total <= 0) {
                return;
              }
              onProgress((sent / total).clamp(0, 1));
            },
    );
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Image response is not an object.');
    }
    return RequestImageDto.fromJson(Map<String, dynamic>.from(data)).toEntity();
  }

  Future<void> deleteImage(String requestId, String imageId) async {
    await _dio.delete<void>('/repair-requests/$requestId/images/$imageId');
  }

  Future<List<int>> loadImage(String url) async {
    final response = await _dio.get<List<int>>(
      _pathFor(url),
      options: Options(
        responseType: ResponseType.bytes,
        headers: const {'Accept': 'image/jpeg'},
      ),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Image response is empty.');
    }
    return data;
  }

  RepairRequestPage _page(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Request list response is not an object.');
    }
    final dto = RepairRequestListDto.fromJson(Map<String, dynamic>.from(data));
    return RepairRequestPage(
      items: dto.items.map((item) => item.toEntity()).toList(growable: false),
      total: dto.total,
      limit: dto.limit,
      offset: dto.offset,
    );
  }

  RepairRequest _request(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Request response is not an object.');
    }
    return RepairRequestDto.fromJson(
      Map<String, dynamic>.from(data),
    ).toEntity();
  }

  /// Converts the absolute API path from an image payload into a Dio path.
  ///
  /// The API returns `/api/v1/repair-requests/...`; the shared Dio client
  /// already targets `/api/v1`, so the prefix must not be duplicated.
  String _pathFor(String url) {
    final path = Uri.parse(url).path;
    final basePath = Uri.parse(_dio.options.baseUrl).path;
    if (basePath.isNotEmpty && path.startsWith('$basePath/')) {
      return path.substring(basePath.length);
    }
    return path;
  }
}
