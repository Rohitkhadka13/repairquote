import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/catalog_failure.dart';
import '../../domain/catalog_models.dart';

part 'catalog_state.freezed.dart';

enum CatalogLoadStatus { initial, loading, ready, failure }

enum CatalogSectionStatus { idle, loading, ready, empty, failure }

@freezed
abstract class CatalogState with _$CatalogState {
  const CatalogState._();

  const factory CatalogState({
    @Default(CatalogLoadStatus.initial) CatalogLoadStatus loadStatus,
    @Default(<DeviceBrand>[]) List<DeviceBrand> brands,
    @Default(<RepairCategory>[]) List<RepairCategory> repairCategories,
    @Default(<District>[]) List<District> districts,
    @Default(<DeviceModel>[]) List<DeviceModel> models,
    @Default(<Area>[]) List<Area> areas,
    @Default(CatalogSectionStatus.idle) CatalogSectionStatus modelStatus,
    @Default(CatalogSectionStatus.idle) CatalogSectionStatus areaStatus,
    CatalogFailure? loadFailure,
    CatalogFailure? modelFailure,
    CatalogFailure? areaFailure,
    DeviceBrand? selectedBrand,
    DeviceModel? selectedModel,
    RepairCategory? selectedCategory,
    District? selectedDistrict,
    Area? selectedArea,
    @Default('') String customDeviceLabel,
    @Default(false) bool isCustomDevice,
    @Default('') String modelQuery,
    @Default(0) int modelTotal,
    @Default(0) int areaTotal,
  }) = _CatalogState;

  bool get hasDevice =>
      selectedModel != null ||
      (isCustomDevice && customDeviceLabel.trim().isNotEmpty);

  bool get hasSelection =>
      hasDevice ||
      selectedCategory != null ||
      selectedDistrict != null ||
      selectedArea != null;

  bool get isSelectionComplete =>
      hasDevice && selectedCategory != null && selectedArea != null;

  bool get isModelListLimited => modelTotal > models.length;

  String get deviceLabel {
    final model = selectedModel;
    if (model != null) {
      return '${model.brandName} ${model.name}';
    }
    if (isCustomDevice) {
      return customDeviceLabel.trim();
    }
    return '';
  }

  String get areaLabel {
    final area = selectedArea;
    final district = selectedDistrict;
    if (area == null) {
      return '';
    }
    if (district == null) {
      return area.name;
    }
    return '${area.name}, ${district.name}';
  }
}
