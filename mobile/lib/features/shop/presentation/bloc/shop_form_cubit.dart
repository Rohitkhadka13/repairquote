import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../catalog/domain/catalog_failure.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../../catalog/domain/catalog_repository.dart';
import '../../domain/shop_models.dart';
import 'shop_form_state.dart';

/// Loads catalogue options and manages selections for the shop profile form.
class ShopFormCubit extends Cubit<ShopFormState> {
  ShopFormCubit({required CatalogRepository repository})
    : _repository = repository,
      super(const ShopFormState());

  final CatalogRepository _repository;

  Future<void> load({BusinessProfile? existing}) async {
    if (isClosed) {
      return;
    }
    emit(const ShopFormState());
    try {
      final results = await Future.wait<Object>([
        _repository.fetchRepairCategories(),
        _repository.fetchDistricts(),
      ], eagerError: true);
      if (isClosed) {
        return;
      }
      final categories = (results[0] as CatalogPage<RepairCategory>).items
          .toList();
      final districts = (results[1] as CatalogPage<District>).items.toList();
      final areaPages = await Future.wait<CatalogPage<Area>>([
        for (final district in districts)
          _repository.fetchAreas(districtId: district.id),
      ]);
      if (isClosed) {
        return;
      }
      final areas = <Area>[for (final page in areaPages) ...page.items];

      if (existing != null) {
        _mergeExisting(
          existing: existing,
          categories: categories,
          districts: districts,
          areas: areas,
        );
      }

      final primaryAreaId = existing?.location?.area.id;
      final primaryDistrictId = existing?.location?.area.districtId;
      final serviceAreaIds = existing == null
          ? const <String>[]
          : [
              ...existing.serviceAreaIds,
              if (primaryAreaId != null &&
                  !existing.serviceAreaIds.contains(primaryAreaId))
                primaryAreaId,
            ];
      final categoryIds = existing?.repairCategoryIds ?? const <String>[];

      emit(
        state.copyWith(
          status: ShopFormCatalogStatus.ready,
          categories: categories,
          districts: districts,
          areas: areas,
          primaryDistrictId: primaryDistrictId,
          primaryAreaId: primaryAreaId,
          serviceAreaIds: List<String>.unmodifiable(serviceAreaIds),
          repairCategoryIds: List<String>.unmodifiable(categoryIds),
          failure: null,
        ),
      );
    } on CatalogFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ShopFormCatalogStatus.failure,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ShopFormCatalogStatus.failure,
            failure: const CatalogFailure.unknown(),
          ),
        );
      }
    }
  }

  void selectPrimaryDistrict(String? districtId) {
    if (districtId == state.primaryDistrictId) {
      return;
    }
    final currentArea = state.primaryArea;
    final keepArea =
        currentArea != null && currentArea.districtId == districtId;
    emit(
      state.copyWith(
        primaryDistrictId: districtId,
        primaryAreaId: keepArea ? currentArea.id : null,
      ),
    );
  }

  void selectPrimaryArea(String? areaId) {
    if (areaId == null) {
      emit(state.copyWith(primaryAreaId: null));
      return;
    }
    final area = _findArea(areaId);
    if (area == null || area.districtId != state.primaryDistrictId) {
      return;
    }
    final serviceAreas = [...state.serviceAreaIds];
    if (!serviceAreas.contains(areaId)) {
      serviceAreas.add(areaId);
    }
    emit(
      state.copyWith(
        primaryAreaId: areaId,
        serviceAreaIds: List<String>.unmodifiable(serviceAreas),
      ),
    );
  }

  void toggleServiceArea(String id) {
    if (id == state.primaryAreaId) {
      return;
    }
    final serviceAreas = [...state.serviceAreaIds];
    if (serviceAreas.contains(id)) {
      serviceAreas.remove(id);
    } else {
      serviceAreas.add(id);
    }
    emit(
      state.copyWith(serviceAreaIds: List<String>.unmodifiable(serviceAreas)),
    );
  }

  void toggleCategory(String id) {
    final categoryIds = [...state.repairCategoryIds];
    if (categoryIds.contains(id)) {
      categoryIds.remove(id);
    } else {
      categoryIds.add(id);
    }
    emit(
      state.copyWith(repairCategoryIds: List<String>.unmodifiable(categoryIds)),
    );
  }

  void _mergeExisting({
    required BusinessProfile existing,
    required List<RepairCategory> categories,
    required List<District> districts,
    required List<Area> areas,
  }) {
    final area = existing.location?.area;
    if (area != null) {
      if (!districts.any((item) => item.id == area.districtId)) {
        districts.add(District(id: area.districtId, name: area.districtName));
      }
      if (!areas.any((item) => item.id == area.id)) {
        areas.add(
          Area(id: area.id, districtId: area.districtId, name: area.name),
        );
      }
    }
    for (final serviceArea in existing.serviceAreas) {
      if (!districts.any((item) => item.id == serviceArea.districtId)) {
        districts.add(
          District(id: serviceArea.districtId, name: serviceArea.districtName),
        );
      }
      if (!areas.any((item) => item.id == serviceArea.id)) {
        areas.add(
          Area(
            id: serviceArea.id,
            districtId: serviceArea.districtId,
            name: serviceArea.name,
          ),
        );
      }
    }
    for (final category in existing.repairCategories) {
      if (!categories.any((item) => item.id == category.id)) {
        categories.add(
          RepairCategory(
            id: category.id,
            name: category.name,
            slug: category.slug,
          ),
        );
      }
    }
  }

  Area? _findArea(String id) {
    for (final area in state.areas) {
      if (area.id == id) {
        return area;
      }
    }
    return null;
  }
}
