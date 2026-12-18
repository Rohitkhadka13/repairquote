import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';
import '../../domain/shop_repository.dart';
import 'shop_state.dart';

/// Owns the signed-in user's shop profile and approval status.
class ShopCubit extends Cubit<ShopState> {
  ShopCubit({required ShopRepository repository})
    : _repository = repository,
      super(const ShopState());

  final ShopRepository _repository;

  Future<void> load({bool refresh = false}) async {
    if (isClosed || state.status == ShopLoadStatus.loading) {
      return;
    }
    if (!refresh || state.business == null) {
      emit(state.copyWith(status: ShopLoadStatus.loading, failure: null));
    } else {
      emit(state.copyWith(failure: null));
    }
    try {
      final business = await _repository.fetchBusiness();
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: ShopLoadStatus.ready,
          business: business,
          failure: null,
        ),
      );
    } on ShopFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.business == null
                ? ShopLoadStatus.failure
                : ShopLoadStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.business == null
                ? ShopLoadStatus.failure
                : ShopLoadStatus.ready,
            failure: const ShopFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<bool> createBusiness({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  }) async {
    if (state.isSaving) {
      return false;
    }
    emit(state.copyWith(isSaving: true, failure: null));
    try {
      final business = await _repository.createBusiness(
        input: input,
        serviceAreaIds: serviceAreaIds,
        repairCategoryIds: repairCategoryIds,
      );
      if (isClosed) {
        return false;
      }
      emit(
        state.copyWith(
          status: ShopLoadStatus.ready,
          business: business,
          isSaving: false,
          failure: null,
        ),
      );
      return true;
    } on ShopFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, failure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(isSaving: false, failure: const ShopFailure.unknown()),
        );
      }
      return false;
    }
  }

  Future<bool> updateBusiness({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  }) async {
    if (state.isSaving || state.business == null) {
      return false;
    }
    emit(state.copyWith(isSaving: true, failure: null));
    try {
      var business = await _repository.updateBusiness(input: input);
      business = await _repository.replaceRepairCategories(repairCategoryIds);
      business = await _repository.replaceServiceAreas(serviceAreaIds);
      if (isClosed) {
        return false;
      }
      emit(
        state.copyWith(
          status: ShopLoadStatus.ready,
          business: business,
          isSaving: false,
          failure: null,
        ),
      );
      return true;
    } on ShopFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, failure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(isSaving: false, failure: const ShopFailure.unknown()),
        );
      }
      return false;
    }
  }

  void clearFailure() {
    if (!isClosed && state.failure != null) {
      emit(state.copyWith(failure: null));
    }
  }

  void clear() {
    if (!isClosed) {
      emit(const ShopState());
    }
  }
}
