import 'package:dio/dio.dart';

import '../domain/catalog_failure.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';
import 'catalog_api_client.dart';
import 'catalog_failure_mapper.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({required CatalogApiClient client}) : _client = client;

  final CatalogApiClient _client;

  @override
  Future<CatalogPage<DeviceBrand>> fetchBrands({int limit = 50}) {
    return _guard(() => _client.fetchBrands(limit: limit));
  }

  @override
  Future<CatalogPage<DeviceModel>> searchModels({
    required String brandId,
    String query = '',
    int limit = 50,
  }) {
    return _guard(
      () => _client.searchModels(brandId: brandId, query: query, limit: limit),
    );
  }

  @override
  Future<CatalogPage<RepairCategory>> fetchRepairCategories({int limit = 50}) {
    return _guard(() => _client.fetchRepairCategories(limit: limit));
  }

  @override
  Future<CatalogPage<District>> fetchDistricts({int limit = 50}) {
    return _guard(() => _client.fetchDistricts(limit: limit));
  }

  @override
  Future<CatalogPage<Area>> fetchAreas({
    required String districtId,
    int limit = 50,
  }) {
    return _guard(
      () => _client.fetchAreas(districtId: districtId, limit: limit),
    );
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw mapCatalogDioException(exception);
    } on FormatException {
      throw const CatalogFailure.server();
    }
  }
}
