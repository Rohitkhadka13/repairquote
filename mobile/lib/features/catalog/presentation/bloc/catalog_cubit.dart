import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/catalog_failure.dart';
import '../../domain/catalog_models.dart';
import '../../domain/catalog_repository.dart';
import 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit({
    required CatalogRepository repository,
    Duration modelSearchDebounce = const Duration(milliseconds: 300),
  }) : _repository = repository,
       _modelSearchDebounceDuration = modelSearchDebounce,
       super(const CatalogState());

  final CatalogRepository _repository;
  final Duration _modelSearchDebounceDuration;
  Timer? _modelSearchDebounce;
  int _modelRequestId = 0;
  int _areaRequestId = 0;

  Future<void> load() async {
    if (state.loadStatus == CatalogLoadStatus.loading) {
      return;
    }

    emit(
      state.copyWith(loadStatus: CatalogLoadStatus.loading, loadFailure: null),
    );

    try {
      final results = await Future.wait<Object>([
        _repository.fetchBrands(),
        _repository.fetchRepairCategories(),
        _repository.fetchDistricts(),
      ], eagerError: true);
      if (isClosed) {
        return;
      }

      final brands = results[0] as CatalogPage<DeviceBrand>;
      final categories = results[1] as CatalogPage<RepairCategory>;
      final districts = results[2] as CatalogPage<District>;
      emit(
        state.copyWith(
          loadStatus: CatalogLoadStatus.ready,
          brands: brands.items,
          repairCategories: categories.items,
          districts: districts.items,
        ),
      );
    } on CatalogFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            loadStatus: CatalogLoadStatus.failure,
            loadFailure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            loadStatus: CatalogLoadStatus.failure,
            loadFailure: const CatalogFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> selectBrand(DeviceBrand brand) async {
    if (state.selectedBrand == brand) {
      return;
    }

    _modelSearchDebounce?.cancel();
    _modelRequestId += 1;
    emit(
      state.copyWith(
        selectedBrand: brand,
        selectedModel: null,
        isCustomDevice: false,
        customDeviceLabel: '',
        models: const [],
        modelStatus: CatalogSectionStatus.loading,
        modelFailure: null,
        modelQuery: '',
        modelTotal: 0,
      ),
    );
    await _loadModels(brand, '');
  }

  void searchModels(String query) {
    final brand = state.selectedBrand;
    if (brand == null) {
      return;
    }

    _modelSearchDebounce?.cancel();
    _modelRequestId += 1;
    emit(
      state.copyWith(
        modelQuery: query,
        modelStatus: CatalogSectionStatus.loading,
        modelFailure: null,
      ),
    );
    _modelSearchDebounce = Timer(_modelSearchDebounceDuration, () {
      if (isClosed) {
        return;
      }
      final currentBrand = state.selectedBrand;
      if (currentBrand == null || currentBrand != brand) {
        return;
      }
      unawaited(_loadModels(currentBrand, query));
    });
  }

  Future<void> retryModels() async {
    final brand = state.selectedBrand;
    if (brand == null) {
      return;
    }

    _modelSearchDebounce?.cancel();
    _modelRequestId += 1;
    emit(
      state.copyWith(
        modelStatus: CatalogSectionStatus.loading,
        modelFailure: null,
      ),
    );
    await _loadModels(brand, state.modelQuery);
  }

  Future<void> _loadModels(DeviceBrand brand, String query) async {
    final requestId = ++_modelRequestId;
    try {
      final page = await _repository.searchModels(
        brandId: brand.id,
        query: query,
      );
      if (isClosed ||
          requestId != _modelRequestId ||
          state.selectedBrand != brand) {
        return;
      }
      emit(
        state.copyWith(
          models: page.items,
          modelTotal: page.total,
          modelStatus: page.items.isEmpty
              ? CatalogSectionStatus.empty
              : CatalogSectionStatus.ready,
          modelFailure: null,
        ),
      );
    } on CatalogFailure catch (failure) {
      if (!isClosed &&
          requestId == _modelRequestId &&
          state.selectedBrand == brand) {
        emit(
          state.copyWith(
            modelStatus: CatalogSectionStatus.failure,
            modelFailure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed &&
          requestId == _modelRequestId &&
          state.selectedBrand == brand) {
        emit(
          state.copyWith(
            modelStatus: CatalogSectionStatus.failure,
            modelFailure: const CatalogFailure.unknown(),
          ),
        );
      }
    }
  }

  void selectModel(DeviceModel model) {
    if (state.selectedBrand == null ||
        model.brandId != state.selectedBrand!.id) {
      return;
    }
    emit(
      state.copyWith(
        selectedModel: model,
        isCustomDevice: false,
        customDeviceLabel: '',
      ),
    );
  }

  void useCustomDevice() {
    emit(state.copyWith(isCustomDevice: true, selectedModel: null));
  }

  void useListedDevice() {
    emit(state.copyWith(isCustomDevice: false, customDeviceLabel: ''));
  }

  void updateCustomDeviceLabel(String label) {
    emit(
      state.copyWith(
        customDeviceLabel: label,
        isCustomDevice: true,
        selectedModel: null,
      ),
    );
  }

  void selectCategory(RepairCategory category) {
    emit(state.copyWith(selectedCategory: category));
  }

  Future<void> selectDistrict(District district) async {
    if (state.selectedDistrict == district) {
      return;
    }

    _areaRequestId += 1;
    emit(
      state.copyWith(
        selectedDistrict: district,
        selectedArea: null,
        areas: const [],
        areaStatus: CatalogSectionStatus.loading,
        areaFailure: null,
        areaTotal: 0,
      ),
    );
    await _loadAreas(district);
  }

  Future<void> retryAreas() async {
    final district = state.selectedDistrict;
    if (district == null) {
      return;
    }

    _areaRequestId += 1;
    emit(
      state.copyWith(
        areaStatus: CatalogSectionStatus.loading,
        areaFailure: null,
      ),
    );
    await _loadAreas(district);
  }

  Future<void> _loadAreas(District district) async {
    final requestId = ++_areaRequestId;
    try {
      final page = await _repository.fetchAreas(districtId: district.id);
      if (isClosed ||
          requestId != _areaRequestId ||
          state.selectedDistrict != district) {
        return;
      }
      emit(
        state.copyWith(
          areas: page.items,
          areaTotal: page.total,
          areaStatus: page.items.isEmpty
              ? CatalogSectionStatus.empty
              : CatalogSectionStatus.ready,
          areaFailure: null,
        ),
      );
    } on CatalogFailure catch (failure) {
      if (!isClosed &&
          requestId == _areaRequestId &&
          state.selectedDistrict == district) {
        emit(
          state.copyWith(
            areaStatus: CatalogSectionStatus.failure,
            areaFailure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed &&
          requestId == _areaRequestId &&
          state.selectedDistrict == district) {
        emit(
          state.copyWith(
            areaStatus: CatalogSectionStatus.failure,
            areaFailure: const CatalogFailure.unknown(),
          ),
        );
      }
    }
  }

  void selectArea(Area area) {
    if (state.selectedDistrict == null ||
        area.districtId != state.selectedDistrict!.id) {
      return;
    }
    emit(state.copyWith(selectedArea: area));
  }

  void clearSelection() {
    _modelSearchDebounce?.cancel();
    _modelRequestId += 1;
    _areaRequestId += 1;
    emit(
      state.copyWith(
        selectedBrand: null,
        selectedModel: null,
        selectedCategory: null,
        selectedDistrict: null,
        selectedArea: null,
        customDeviceLabel: '',
        isCustomDevice: false,
        models: const [],
        areas: const [],
        modelStatus: CatalogSectionStatus.idle,
        areaStatus: CatalogSectionStatus.idle,
        modelFailure: null,
        areaFailure: null,
        modelQuery: '',
        modelTotal: 0,
        areaTotal: 0,
      ),
    );
  }

  /// Restores selections from a saved request draft.
  ///
  /// Models and areas are refreshed in the background so the pickers remain
  /// usable, while the saved selections stay visible even if a catalogue row
  /// was deactivated after the draft was created.
  Future<void> hydrateSelection({
    DeviceModel? deviceModel,
    String? customDeviceLabel,
    RepairCategory? repairCategory,
    District? district,
    Area? area,
  }) async {
    if (isClosed) {
      return;
    }

    _modelSearchDebounce?.cancel();
    _modelRequestId += 1;
    _areaRequestId += 1;

    final label = customDeviceLabel?.trim() ?? '';
    final hasCustomDevice = label.isNotEmpty;
    final brand = deviceModel == null
        ? null
        : DeviceBrand(
            id: deviceModel.brandId,
            name: deviceModel.brandName,
            slug: '',
          );

    emit(
      state.copyWith(
        selectedBrand: brand,
        selectedModel: deviceModel,
        selectedCategory: repairCategory,
        selectedDistrict: district,
        selectedArea: area,
        customDeviceLabel: hasCustomDevice ? label : '',
        isCustomDevice: hasCustomDevice,
        models: const [],
        areas: const [],
        modelStatus: brand == null
            ? CatalogSectionStatus.idle
            : CatalogSectionStatus.loading,
        areaStatus: district == null
            ? CatalogSectionStatus.idle
            : CatalogSectionStatus.loading,
        modelFailure: null,
        areaFailure: null,
        modelQuery: '',
        modelTotal: 0,
        areaTotal: 0,
      ),
    );

    if (brand != null) {
      await _loadModels(brand, '');
    }
    if (district != null) {
      await _loadAreas(district);
    }
  }

  @override
  Future<void> close() {
    _modelSearchDebounce?.cancel();
    return super.close();
  }
}
