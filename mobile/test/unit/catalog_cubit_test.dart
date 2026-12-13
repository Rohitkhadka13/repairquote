import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/catalog/domain/catalog_failure.dart';
import 'package:repairquote/features/catalog/domain/catalog_models.dart';
import 'package:repairquote/features/catalog/presentation/bloc/catalog_cubit.dart';
import 'package:repairquote/features/catalog/presentation/bloc/catalog_state.dart';

import '../support/catalog_test_data.dart';

class _RacingCatalogRepository extends FakeCatalogRepository {
  final Map<String, Completer<CatalogPage<DeviceModel>>> modelCompleters = {};

  @override
  Future<CatalogPage<DeviceModel>> searchModels({
    required String brandId,
    String query = '',
    int limit = 50,
  }) {
    modelCalls += 1;
    lastModelBrandId = brandId;
    lastModelQuery = query;
    final completer = Completer<CatalogPage<DeviceModel>>();
    modelCompleters[brandId] = completer;
    return completer.future;
  }
}

void main() {
  late FakeCatalogRepository repository;
  late CatalogCubit cubit;

  setUp(() {
    repository = FakeCatalogRepository();
    cubit = CatalogCubit(
      repository: repository,
      modelSearchDebounce: Duration.zero,
    );
  });

  tearDown(() => cubit.close());

  test('load fetches brands, categories, and districts', () async {
    await cubit.load();

    expect(cubit.state.loadStatus, CatalogLoadStatus.ready);
    expect(cubit.state.brands, [samsungBrand, xiaomiBrand]);
    expect(cubit.state.repairCategories, [screenRepair, batteryRepair]);
    expect(cubit.state.districts, [kathmanduDistrict, lalitpurDistrict]);
    expect(repository.brandCalls, 1);
    expect(repository.categoryCalls, 1);
    expect(repository.districtCalls, 1);
  });

  test('a failed load is typed and can be retried', () async {
    repository.brandsFailure = const CatalogFailure.network();

    await cubit.load();
    expect(cubit.state.loadStatus, CatalogLoadStatus.failure);
    expect(cubit.state.loadFailure, const CatalogFailure.network());

    repository.brandsFailure = null;
    await cubit.load();

    expect(cubit.state.loadStatus, CatalogLoadStatus.ready);
    expect(cubit.state.loadFailure, isNull);
    expect(cubit.state.brands, isNotEmpty);
  });

  test(
    'selecting a brand loads its models and reset other selections',
    () async {
      await cubit.load();
      await cubit.selectBrand(samsungBrand);

      expect(cubit.state.selectedBrand, samsungBrand);
      expect(cubit.state.models, [galaxyA15, galaxyS24]);
      expect(cubit.state.modelStatus, CatalogSectionStatus.ready);
      expect(repository.lastModelBrandId, samsungBrand.id);

      cubit.selectModel(galaxyA15);
      await cubit.selectBrand(xiaomiBrand);

      expect(cubit.state.selectedModel, isNull);
      expect(cubit.state.models, [redmiNote13]);
    },
  );

  test('model search debounces and uses the trimmed query', () async {
    await cubit.load();
    await cubit.selectBrand(samsungBrand);

    cubit.searchModels('  s24 ');
    await Future<void>.delayed(const Duration(milliseconds: 5));

    expect(repository.lastModelQuery, '  s24 ');
    expect(cubit.state.modelQuery, '  s24 ');
    expect(cubit.state.models, [galaxyS24]);
  });

  test('model failures are typed and retryable', () async {
    await cubit.load();
    repository.modelsFailure = const CatalogFailure.server();

    await cubit.selectBrand(samsungBrand);

    expect(cubit.state.modelStatus, CatalogSectionStatus.failure);
    expect(cubit.state.modelFailure, const CatalogFailure.server());

    repository.modelsFailure = null;
    await cubit.retryModels();

    expect(cubit.state.modelStatus, CatalogSectionStatus.ready);
    expect(cubit.state.models, isNotEmpty);
    expect(cubit.state.modelFailure, isNull);
  });

  test('an older model response cannot overwrite a newer brand', () async {
    final racing = _RacingCatalogRepository();
    final racingCubit = CatalogCubit(
      repository: racing,
      modelSearchDebounce: Duration.zero,
    );
    addTearDown(racingCubit.close);
    await racingCubit.load();

    final samsungRequest = racingCubit.selectBrand(samsungBrand);
    final xiaomiRequest = racingCubit.selectBrand(xiaomiBrand);

    racing.modelCompleters[xiaomiBrand.id]!.complete(
      catalogPage([redmiNote13]),
    );
    await xiaomiRequest;
    racing.modelCompleters[samsungBrand.id]!.complete(
      catalogPage([galaxyA15, galaxyS24]),
    );
    await samsungRequest;

    expect(racingCubit.state.selectedBrand, xiaomiBrand);
    expect(racingCubit.state.models, [redmiNote13]);
  });

  test('unlisted device fallback replaces the listed model', () async {
    await cubit.load();
    await cubit.selectBrand(samsungBrand);
    cubit.selectModel(galaxyA15);

    cubit.useCustomDevice();
    expect(cubit.state.selectedModel, isNull);
    expect(cubit.state.isCustomDevice, isTrue);
    expect(cubit.state.hasDevice, isFalse);

    cubit.updateCustomDeviceLabel('  Redmi Note 12  ');
    expect(cubit.state.hasDevice, isTrue);
    expect(cubit.state.deviceLabel, 'Redmi Note 12');

    cubit.useListedDevice();
    expect(cubit.state.isCustomDevice, isFalse);
    expect(cubit.state.customDeviceLabel, '');
    expect(cubit.state.hasDevice, isFalse);
  });

  test('measuring selection requires device, category, and area', () async {
    await cubit.load();
    await cubit.selectBrand(samsungBrand);
    cubit.selectModel(galaxyA15);
    cubit.selectCategory(screenRepair);

    expect(cubit.state.isSelectionComplete, isFalse);

    await cubit.selectDistrict(kathmanduDistrict);
    cubit.selectArea(thamelArea);

    expect(cubit.state.isSelectionComplete, isTrue);
    expect(cubit.state.areaLabel, 'Thamel, Kathmandu');
  });

  test(
    'selecting a district loads its areas and clears the old area',
    () async {
      await cubit.load();
      await cubit.selectDistrict(kathmanduDistrict);
      cubit.selectArea(thamelArea);

      expect(cubit.state.areas, [thamelArea, baneshworArea]);
      expect(cubit.state.selectedArea, thamelArea);

      await cubit.selectDistrict(lalitpurDistrict);

      expect(cubit.state.selectedArea, isNull);
      expect(cubit.state.areas, [patanArea]);
      expect(repository.lastAreaDistrictId, lalitpurDistrict.id);
    },
  );

  test('area failures are typed and retryable', () async {
    await cubit.load();
    repository.areasFailure = const CatalogFailure.rateLimited(
      retryAfter: Duration(seconds: 5),
    );

    await cubit.selectDistrict(kathmanduDistrict);

    expect(cubit.state.areaStatus, CatalogSectionStatus.failure);
    expect(cubit.state.areaFailure, isA<CatalogRateLimitedFailure>());

    repository.areasFailure = null;
    await cubit.retryAreas();

    expect(cubit.state.areaStatus, CatalogSectionStatus.ready);
    expect(cubit.state.areas, isNotEmpty);
  });

  test('clear selection resets device, problem, and area state', () async {
    await cubit.load();
    await cubit.selectBrand(samsungBrand);
    cubit.selectModel(galaxyS24);
    cubit.selectCategory(batteryRepair);
    await cubit.selectDistrict(kathmanduDistrict);
    cubit.selectArea(baneshworArea);

    expect(cubit.state.hasSelection, isTrue);

    cubit.clearSelection();

    expect(cubit.state.hasSelection, isFalse);
    expect(cubit.state.selectedBrand, isNull);
    expect(cubit.state.selectedModel, isNull);
    expect(cubit.state.selectedCategory, isNull);
    expect(cubit.state.selectedDistrict, isNull);
    expect(cubit.state.selectedArea, isNull);
    expect(cubit.state.models, isEmpty);
    expect(cubit.state.areas, isEmpty);
    expect(cubit.state.modelStatus, CatalogSectionStatus.idle);
    expect(cubit.state.areaStatus, CatalogSectionStatus.idle);
  });
}
