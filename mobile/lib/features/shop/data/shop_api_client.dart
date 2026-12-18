import 'package:dio/dio.dart';

import '../domain/shop_models.dart';
import 'dto/shop_dtos.dart';

/// Thin HTTP client for owner-scoped shop endpoints and eligible inbox reads.
class ShopApiClient {
  ShopApiClient({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<BusinessProfile> fetchBusiness() async {
    final response = await _dio.get<dynamic>('/shop/business');
    return _business(response);
  }

  Future<BusinessProfile> createBusiness({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  }) async {
    final response = await _dio.post<dynamic>(
      '/businesses',
      data: {
        'name': input.name,
        if (input.description != null) 'description': input.description,
        'phone': input.phone,
        'area_id': input.areaId,
        if (input.addressLine != null) 'address_line': input.addressLine,
        if (input.landmark != null) 'landmark': input.landmark,
        'service_area_ids': serviceAreaIds,
        'repair_category_ids': repairCategoryIds,
      },
    );
    return _business(response);
  }

  Future<BusinessProfile> updateBusiness(ShopBusinessInput input) async {
    final response = await _dio.patch<dynamic>(
      '/shop/business',
      data: {
        'name': input.name,
        'description': input.description,
        'phone': input.phone,
        'area_id': input.areaId,
        'address_line': input.addressLine,
        'landmark': input.landmark,
      },
    );
    return _business(response);
  }

  Future<BusinessProfile> replaceRepairCategories(
    List<String> categoryIds,
  ) async {
    final response = await _dio.put<dynamic>(
      '/shop/business/categories',
      data: {'repair_category_ids': categoryIds},
    );
    return _business(response);
  }

  Future<BusinessProfile> replaceServiceAreas(List<String> areaIds) async {
    final response = await _dio.put<dynamic>(
      '/shop/business/service-areas',
      data: {'service_area_ids': areaIds},
    );
    return _business(response);
  }

  Future<ShopRequestPage> fetchInbox({int limit = 50, int offset = 0}) async {
    final response = await _dio.get<dynamic>(
      '/shop/repair-requests',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Shop inbox response is not an object.');
    }
    final dto = ShopRequestListDto.fromJson(Map<String, dynamic>.from(data));
    return ShopRequestPage(
      items: dto.items.map((item) => item.toEntity()).toList(growable: false),
      total: dto.total,
      limit: dto.limit,
      offset: dto.offset,
    );
  }

  Future<ShopRequest> fetchRequest(String id) async {
    final response = await _dio.get<dynamic>('/shop/repair-requests/$id');
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Shop request response is not an object.');
    }
    return ShopRequestDto.fromJson(Map<String, dynamic>.from(data)).toEntity();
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

  BusinessProfile _business(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Shop profile response is not an object.');
    }
    return BusinessDto.fromJson(Map<String, dynamic>.from(data)).toEntity();
  }

  /// Converts an absolute API path into a path relative to the Dio base URL.
  String _pathFor(String url) {
    final path = Uri.parse(url).path;
    final basePath = Uri.parse(_dio.options.baseUrl).path;
    if (basePath.isNotEmpty && path.startsWith('$basePath/')) {
      return path.substring(basePath.length);
    }
    return path;
  }
}
