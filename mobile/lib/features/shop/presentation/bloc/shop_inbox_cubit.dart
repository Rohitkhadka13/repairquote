import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/shop_failure.dart';
import '../../domain/shop_repository.dart';
import 'shop_inbox_state.dart';

/// Loads the active shop's eligible-request inbox.
class ShopInboxCubit extends Cubit<ShopInboxState> {
  ShopInboxCubit({required ShopRepository repository})
    : _repository = repository,
      super(const ShopInboxState());

  static const int pageSize = 50;

  final ShopRepository _repository;

  Future<void> load() => _load(keepContent: false);

  Future<void> refresh() => _load(keepContent: true);

  Future<void> _load({required bool keepContent}) async {
    if (isClosed || state.status == ShopInboxStatus.loading) {
      return;
    }
    if (!keepContent || state.requests.isEmpty) {
      emit(state.copyWith(status: ShopInboxStatus.loading, failure: null));
    } else {
      emit(state.copyWith(failure: null));
    }
    try {
      final page = await _repository.fetchInbox(limit: pageSize);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: ShopInboxStatus.ready,
          requests: page.items,
          total: page.total,
          failure: null,
        ),
      );
    } on ShopFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.requests.isEmpty
                ? ShopInboxStatus.failure
                : ShopInboxStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.requests.isEmpty
                ? ShopInboxStatus.failure
                : ShopInboxStatus.ready,
            failure: const ShopFailure.unknown(),
          ),
        );
      }
    }
  }
}
