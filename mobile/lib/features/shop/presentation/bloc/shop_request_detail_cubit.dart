import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/shop_failure.dart';
import '../../domain/shop_repository.dart';
import 'shop_request_detail_state.dart';

class ShopRequestDetailCubit extends Cubit<ShopRequestDetailState> {
  ShopRequestDetailCubit({required ShopRepository repository})
    : _repository = repository,
      super(const ShopRequestDetailState());

  final ShopRepository _repository;

  Future<void> load(String id) async {
    if (isClosed) {
      return;
    }
    emit(const ShopRequestDetailState());
    try {
      final request = await _repository.fetchRequest(id);
      if (isClosed) {
        return;
      }
      emit(
        ShopRequestDetailState(
          status: ShopRequestDetailStatus.ready,
          request: request,
        ),
      );
    } on ShopFailure catch (failure) {
      if (!isClosed) {
        emit(
          ShopRequestDetailState(
            status: ShopRequestDetailStatus.failure,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          const ShopRequestDetailState(
            status: ShopRequestDetailStatus.failure,
            failure: ShopFailure.unknown(),
          ),
        );
      }
    }
  }
}
