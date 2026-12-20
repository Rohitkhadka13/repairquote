import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../../domain/quote_repository.dart';
import 'shop_quote_form_state.dart';

/// Submits a new shop estimate or a revision with an explicit reason.
class ShopQuoteFormCubit extends Cubit<ShopQuoteFormState> {
  ShopQuoteFormCubit({required QuoteRepository repository})
    : _repository = repository,
      super(const ShopQuoteFormState());

  final QuoteRepository _repository;

  Future<ShopQuote?> submit({
    required String requestId,
    required QuoteCreateInput input,
  }) {
    return _save(
      () => _repository.submitQuote(requestId: requestId, input: input),
    );
  }

  Future<ShopQuote?> revise({
    required String quoteId,
    required QuoteCreateInput input,
    required String reason,
  }) {
    return _save(
      () => _repository.reviseShopQuote(quoteId, input: input, reason: reason),
    );
  }

  void clearFailure() {
    if (!isClosed && state.failure != null) {
      emit(state.copyWith(failure: null));
    }
  }

  Future<ShopQuote?> _save(Future<ShopQuote> Function() action) async {
    if (isClosed || state.isSaving) {
      return null;
    }
    emit(const ShopQuoteFormState(isSaving: true));
    try {
      final saved = await action();
      if (isClosed) {
        return null;
      }
      emit(const ShopQuoteFormState());
      return saved;
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(ShopQuoteFormState(failure: failure));
      }
      return null;
    } on Object {
      if (!isClosed) {
        emit(const ShopQuoteFormState(failure: QuoteFailure.unknown()));
      }
      return null;
    }
  }
}
