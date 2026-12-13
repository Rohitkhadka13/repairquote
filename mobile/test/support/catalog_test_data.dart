import 'package:repairquote/features/catalog/domain/catalog_failure.dart';
import 'package:repairquote/features/catalog/domain/catalog_models.dart';
import 'package:repairquote/features/catalog/domain/catalog_repository.dart';

const samsungBrand = DeviceBrand(
  id: '00000000-0000-0000-0000-000000000101',
  name: 'Samsung',
  slug: 'samsung',
);
const xiaomiBrand = DeviceBrand(
  id: '00000000-0000-0000-0000-000000000102',
  name: 'Xiaomi',
  slug: 'xiaomi',
);

const galaxyA15 = DeviceModel(
  id: '00000000-0000-0000-0000-000000000201',
  brandId: '00000000-0000-0000-0000-000000000101',
  brandName: 'Samsung',
  name: 'Galaxy A15',
  releaseYear: 2023,
);
const galaxyS24 = DeviceModel(
  id: '00000000-0000-0000-0000-000000000202',
  brandId: '00000000-0000-0000-0000-000000000101',
  brandName: 'Samsung',
  name: 'Galaxy S24',
  releaseYear: 2024,
);
const redmiNote13 = DeviceModel(
  id: '00000000-0000-0000-0000-000000000203',
  brandId: '00000000-0000-0000-0000-000000000102',
  brandName: 'Xiaomi',
  name: 'Redmi Note 13',
  releaseYear: 2024,
);

const screenRepair = RepairCategory(
  id: '00000000-0000-0000-0000-000000000301',
  name: 'Screen replacement',
  slug: 'screen-replacement',
  description: 'Cracked glass.',
);
const batteryRepair = RepairCategory(
  id: '00000000-0000-0000-0000-000000000302',
  name: 'Battery replacement',
  slug: 'battery-replacement',
  description: 'Fast draining.',
);

const kathmanduDistrict = District(
  id: '00000000-0000-0000-0000-000000000401',
  name: 'Kathmandu',
);
const lalitpurDistrict = District(
  id: '00000000-0000-0000-0000-000000000402',
  name: 'Lalitpur',
);

const thamelArea = Area(
  id: '00000000-0000-0000-0000-000000000501',
  districtId: '00000000-0000-0000-0000-000000000401',
  name: 'Thamel',
);
const baneshworArea = Area(
  id: '00000000-0000-0000-0000-000000000502',
  districtId: '00000000-0000-0000-0000-000000000401',
  name: 'New Baneshwor',
);
const patanArea = Area(
  id: '00000000-0000-0000-0000-000000000503',
  districtId: '00000000-0000-0000-0000-000000000402',
  name: 'Patan',
);

CatalogPage<T> catalogPage<T>(List<T> items) {
  return CatalogPage(items: items, total: items.length, limit: 50, offset: 0);
}

/// In-memory catalogue repository for bloc and widget tests.
class FakeCatalogRepository implements CatalogRepository {
  List<DeviceBrand> brands = [samsungBrand, xiaomiBrand];
  List<DeviceModel> models = [galaxyA15, galaxyS24, redmiNote13];
  List<RepairCategory> categories = [screenRepair, batteryRepair];
  List<District> districts = [kathmanduDistrict, lalitpurDistrict];
  List<Area> areas = [thamelArea, baneshworArea, patanArea];

  CatalogFailure? brandsFailure;
  CatalogFailure? modelsFailure;
  CatalogFailure? categoriesFailure;
  CatalogFailure? districtsFailure;
  CatalogFailure? areasFailure;

  int brandCalls = 0;
  int modelCalls = 0;
  int categoryCalls = 0;
  int districtCalls = 0;
  int areaCalls = 0;
  String? lastModelQuery;
  String? lastModelBrandId;
  String? lastAreaDistrictId;

  @override
  Future<CatalogPage<DeviceBrand>> fetchBrands({int limit = 50}) async {
    brandCalls += 1;
    if (brandsFailure != null) {
      throw brandsFailure!;
    }
    return catalogPage(brands);
  }

  @override
  Future<CatalogPage<DeviceModel>> searchModels({
    required String brandId,
    String query = '',
    int limit = 50,
  }) async {
    modelCalls += 1;
    lastModelBrandId = brandId;
    lastModelQuery = query;
    if (modelsFailure != null) {
      throw modelsFailure!;
    }
    final normalized = query.trim().toLowerCase();
    final matches = models
        .where(
          (model) =>
              model.brandId == brandId &&
              model.name.toLowerCase().contains(normalized),
        )
        .toList(growable: false);
    return catalogPage(matches);
  }

  @override
  Future<CatalogPage<RepairCategory>> fetchRepairCategories({
    int limit = 50,
  }) async {
    categoryCalls += 1;
    if (categoriesFailure != null) {
      throw categoriesFailure!;
    }
    return catalogPage(categories);
  }

  @override
  Future<CatalogPage<District>> fetchDistricts({int limit = 50}) async {
    districtCalls += 1;
    if (districtsFailure != null) {
      throw districtsFailure!;
    }
    return catalogPage(districts);
  }

  @override
  Future<CatalogPage<Area>> fetchAreas({
    required String districtId,
    int limit = 50,
  }) async {
    areaCalls += 1;
    lastAreaDistrictId = districtId;
    if (areasFailure != null) {
      throw areasFailure!;
    }
    final matches = areas
        .where((area) => area.districtId == districtId)
        .toList(growable: false);
    return catalogPage(matches);
  }
}
