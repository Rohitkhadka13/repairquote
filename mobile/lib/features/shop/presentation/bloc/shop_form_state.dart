import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../catalog/domain/catalog_failure.dart';
import '../../../catalog/domain/catalog_models.dart';

part 'shop_form_state.freezed.dart';

enum ShopFormCatalogStatus { loading, ready, failure }

@freezed
abstract class ShopFormState with _$ShopFormState {
  const ShopFormState._();

  const factory ShopFormState({
    @Default(ShopFormCatalogStatus.loading) ShopFormCatalogStatus status,
    @Default(<RepairCategory>[]) List<RepairCategory> categories,
    @Default(<District>[]) List<District> districts,
    @Default(<Area>[]) List<Area> areas,
    String? primaryDistrictId,
    String? primaryAreaId,
    @Default(<String>[]) List<String> serviceAreaIds,
    @Default(<String>[]) List<String> repairCategoryIds,
    CatalogFailure? failure,
  }) = _ShopFormState;

  bool get isReady => status == ShopFormCatalogStatus.ready;

  District? get primaryDistrict {
    for (final district in districts) {
      if (district.id == primaryDistrictId) {
        return district;
      }
    }
    return null;
  }

  Area? get primaryArea {
    for (final area in areas) {
      if (area.id == primaryAreaId) {
        return area;
      }
    }
    return null;
  }

  List<Area> get primaryAreas {
    final districtId = primaryDistrictId;
    if (districtId == null) {
      return const [];
    }
    return areas
        .where((area) => area.districtId == districtId)
        .toList(growable: false);
  }

  bool isCategorySelected(String id) => repairCategoryIds.contains(id);

  bool isServiceAreaSelected(String id) => serviceAreaIds.contains(id);

  bool isPrimaryArea(String id) => primaryAreaId == id;

  String areaLabel(Area area) {
    for (final district in districts) {
      if (district.id == area.districtId) {
        return '${area.name}, ${district.name}';
      }
    }
    return area.name;
  }
}
