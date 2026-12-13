import 'catalog_models.dart';

/// Public catalogue reads used by the request setup screen.
abstract interface class CatalogRepository {
  Future<CatalogPage<DeviceBrand>> fetchBrands({int limit = 50});

  Future<CatalogPage<DeviceModel>> searchModels({
    required String brandId,
    String query = '',
    int limit = 50,
  });

  Future<CatalogPage<RepairCategory>> fetchRepairCategories({int limit = 50});

  Future<CatalogPage<District>> fetchDistricts({int limit = 50});

  Future<CatalogPage<Area>> fetchAreas({
    required String districtId,
    int limit = 50,
  });
}
