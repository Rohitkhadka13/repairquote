import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../domain/shop_failure.dart';
import '../domain/shop_models.dart';
import '../domain/shop_repository.dart';
import 'shop_api_client.dart';
import 'shop_failure_mapper.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl({required ShopApiClient client}) : _client = client;

  final ShopApiClient _client;

  @override
  Future<BusinessProfile?> fetchBusiness() async {
    try {
      return await _guard(_client.fetchBusiness);
    } on ShopNotFoundFailure {
      return null;
    }
  }

  @override
  Future<BusinessProfile> createBusiness({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  }) {
    return _guard(
      () => _client.createBusiness(
        input: input,
        serviceAreaIds: serviceAreaIds,
        repairCategoryIds: repairCategoryIds,
      ),
    );
  }

  @override
  Future<BusinessProfile> updateBusiness({required ShopBusinessInput input}) {
    return _guard(() => _client.updateBusiness(input));
  }

  @override
  Future<BusinessProfile> replaceRepairCategories(List<String> categoryIds) {
    return _guard(() => _client.replaceRepairCategories(categoryIds));
  }

  @override
  Future<BusinessProfile> replaceServiceAreas(List<String> areaIds) {
    return _guard(() => _client.replaceServiceAreas(areaIds));
  }

  @override
  Future<ShopRequestPage> fetchInbox({int limit = 50, int offset = 0}) {
    return _guard(() => _client.fetchInbox(limit: limit, offset: offset));
  }

  @override
  Future<ShopRequest> fetchRequest(String id) {
    return _guard(() => _client.fetchRequest(id));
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
      throw mapShopDioException(exception);
    } on FormatException {
      throw const ShopFailure.server();
    }
  }
}
