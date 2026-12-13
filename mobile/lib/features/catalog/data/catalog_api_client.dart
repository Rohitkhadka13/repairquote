import 'package:dio/dio.dart';

import '../../auth/data/auth_request_options.dart';
import '../domain/catalog_models.dart';
import 'dto/catalog_dtos.dart';

/// Reads the public catalogue.
///
/// Catalogue calls never attach an access token and never trigger a refresh:
/// a stale session must not turn a public read into a forced sign-out.
class CatalogApiClient {
  CatalogApiClient({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Options get _publicOptions =>
      Options(extra: const {skipAuthHeaderKey: true, skipAuthRefreshKey: true});

  Future<CatalogPage<DeviceBrand>> fetchBrands({int limit = 50}) async {
    final response = await _dio.get<dynamic>(
      '/catalog/brands',
      queryParameters: {'limit': limit},
      options: _publicOptions,
    );
    return _page(response, (json) => BrandDto.fromJson(json).toEntity());
  }

  Future<CatalogPage<DeviceModel>> searchModels({
    required String brandId,
    String query = '',
    int limit = 50,
  }) async {
    final trimmed = query.trim();
    final response = await _dio.get<dynamic>(
      '/catalog/models',
      queryParameters: {
        'brand_id': brandId,
        'limit': limit,
        if (trimmed.isNotEmpty) 'q': trimmed,
      },
      options: _publicOptions,
    );
    return _page(response, (json) => DeviceModelDto.fromJson(json).toEntity());
  }

  Future<CatalogPage<RepairCategory>> fetchRepairCategories({
    int limit = 50,
  }) async {
    final response = await _dio.get<dynamic>(
      '/catalog/repair-categories',
      queryParameters: {'limit': limit},
      options: _publicOptions,
    );
    return _page(
      response,
      (json) => RepairCategoryDto.fromJson(json).toEntity(),
    );
  }

  Future<CatalogPage<District>> fetchDistricts({int limit = 50}) async {
    final response = await _dio.get<dynamic>(
      '/catalog/districts',
      queryParameters: {'limit': limit},
      options: _publicOptions,
    );
    return _page(response, (json) => DistrictDto.fromJson(json).toEntity());
  }

  Future<CatalogPage<Area>> fetchAreas({
    required String districtId,
    int limit = 50,
  }) async {
    final response = await _dio.get<dynamic>(
      '/catalog/areas',
      queryParameters: {'district_id': districtId, 'limit': limit},
      options: _publicOptions,
    );
    return _page(response, (json) => AreaDto.fromJson(json).toEntity());
  }

  CatalogPage<T> _page<T>(
    Response<dynamic> response,
    T Function(Map<String, dynamic> json) parse,
  ) {
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Catalogue response is not an object.');
    }
    final body = Map<String, dynamic>.from(data);
    final rawItems = body['items'];
    final total = body['total'];
    final limit = body['limit'];
    final offset = body['offset'];
    if (rawItems is! List || total is! int || limit is! int || offset is! int) {
      throw const FormatException('Catalogue response shape is invalid.');
    }

    final items = <T>[];
    for (final item in rawItems) {
      if (item is! Map) {
        throw const FormatException('Catalogue item is not an object.');
      }
      items.add(parse(Map<String, dynamic>.from(item)));
    }

    return CatalogPage(
      items: items,
      total: total,
      limit: limit,
      offset: offset,
    );
  }
}
