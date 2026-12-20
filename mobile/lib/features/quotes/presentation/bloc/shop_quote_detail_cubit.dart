import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../../domain/quote_repository.dart';
import 'shop_quote_detail_state.dart';

/// Loads one shop-owned quote with history and handles withdrawal.
class ShopQuoteDetailCubit extends Cubit<ShopQuoteDetailState> {
  ShopQuoteDetailCubit({required QuoteRepository repository})
    : _repository = repository,
      super(const ShopQuoteDetailState());

  final QuoteRepository _repository;

  Future<void> load(String id) => _load(id, keepContent: false);

  Future<void> refresh(String id) => _load(id, keepContent: true);

  Future<void> _load(String id, {required bool keepContent}) async {
    if (isClosed) {
      return;
    }
    if (!keepContent || state.quote == null) {
      emit(const ShopQuoteDetailState());
    } else {
      emit(state.copyWith(actionFailure: null));
    }
    try {
      final quote = await _repository.fetchShopQuote(id);
      final history = await _historyOrNull(id);
      if (isClosed) {
        return;
      }
      emit(
        ShopQuoteDetailState(
          status: ShopQuoteDetailStatus.ready,
          quote: quote,
          history: history ?? const [],
        ),
      );
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(
          ShopQuoteDetailState(
            status: state.quote == null
                ? ShopQuoteDetailStatus.failure
                : ShopQuoteDetailStatus.ready,
            quote: state.quote,
            history: state.history,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          ShopQuoteDetailState(
            status: state.quote == null
                ? ShopQuoteDetailStatus.failure
                : ShopQuoteDetailStatus.ready,
            quote: state.quote,
            history: state.history,
            failure: const QuoteFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<bool> withdraw(String id) async {
    final quote = state.quote;
    if (isClosed ||
        state.isWithdrawing ||
        quote == null ||
        !quote.canWithdraw) {
      return false;
    }
    emit(state.copyWith(isWithdrawing: true, actionFailure: null));
    try {
      final updated = await _repository.withdrawShopQuote(id);
      final history = await _historyOrNull(id);
      if (isClosed) {
        return false;
      }
      emit(
        state.copyWith(
          status: ShopQuoteDetailStatus.ready,
          quote: updated,
          history: history ?? state.history,
          isWithdrawing: false,
          actionFailure: null,
          failure: null,
        ),
      );
      return true;
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isWithdrawing: false, actionFailure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isWithdrawing: false,
            actionFailure: const QuoteFailure.unknown(),
          ),
        );
      }
      return false;
    }
  }

  Future<List<QuoteHistoryEntry>?> _historyOrNull(String id) async {
    try {
      final page = await _repository.fetchShopQuoteHistory(id, limit: 50);
      return page.items;
    } on QuoteFailure {
      return null;
    }
  }
}
