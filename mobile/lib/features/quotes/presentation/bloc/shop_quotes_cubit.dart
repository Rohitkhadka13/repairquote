import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_repository.dart';
import 'shop_quotes_state.dart';

/// Loads the active shop's own quote history across statuses.
class ShopQuotesCubit extends Cubit<ShopQuotesState> {
  ShopQuotesCubit({required QuoteRepository repository})
    : _repository = repository,
      super(const ShopQuotesState());

  static const int pageSize = 50;

  final QuoteRepository _repository;

  Future<void> load() => _load(keepContent: false);

  Future<void> refresh() => _load(keepContent: true);

  Future<void> _load({required bool keepContent}) async {
    if (isClosed || state.status == ShopQuotesStatus.loading) {
      return;
    }
    if (!keepContent || state.quotes.isEmpty) {
      emit(
        state.copyWith(
          status: ShopQuotesStatus.loading,
          quotes: const [],
          failure: null,
        ),
      );
    } else {
      emit(state.copyWith(failure: null));
    }
    try {
      final page = await _repository.fetchShopQuotes(limit: pageSize);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: ShopQuotesStatus.ready,
          quotes: page.items,
          total: page.total,
          failure: null,
        ),
      );
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.quotes.isEmpty
                ? ShopQuotesStatus.failure
                : ShopQuotesStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.quotes.isEmpty
                ? ShopQuotesStatus.failure
                : ShopQuotesStatus.ready,
            failure: const QuoteFailure.unknown(),
          ),
        );
      }
    }
  }
}
