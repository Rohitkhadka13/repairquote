import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../../domain/quote_repository.dart';
import 'quote_detail_state.dart';

/// Loads one customer quote with its history and public shop profile, and
/// performs acceptance or decline actions.
class QuoteDetailCubit extends Cubit<QuoteDetailState> {
  QuoteDetailCubit({required QuoteRepository repository})
    : _repository = repository,
      super(const QuoteDetailState());

  final QuoteRepository _repository;

  Future<void> load(String id) async {
    if (isClosed) {
      return;
    }
    emit(const QuoteDetailState());
    try {
      final quote = await _repository.fetchCustomerQuote(id);
      final results = await Future.wait<Object?>([
        _historyOrNull(id),
        _businessOrNull(quote.business.id),
      ]);
      if (isClosed) {
        return;
      }
      final history = results[0] as List<QuoteHistoryEntry>?;
      final business = results[1] as PublicBusinessProfile?;
      emit(
        QuoteDetailState(
          status: QuoteDetailStatus.ready,
          quote: quote,
          history: history ?? const [],
          business: business,
        ),
      );
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(
          QuoteDetailState(status: QuoteDetailStatus.failure, failure: failure),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          const QuoteDetailState(
            status: QuoteDetailStatus.failure,
            failure: QuoteFailure.unknown(),
          ),
        );
      }
    }
  }

  /// Clears a previous accept/decline failure so reopening a sheet starts clean.
  void clearActionFailure() {
    if (!isClosed && state.actionFailure != null) {
      emit(state.copyWith(actionFailure: null));
    }
  }

  Future<bool> accept(String id, {required bool sharePhone}) async {
    if (isClosed || state.isBusy || state.quote == null) {
      return false;
    }
    emit(state.copyWith(isAccepting: true, actionFailure: null));
    try {
      final updated = await _repository.acceptQuote(id, sharePhone: sharePhone);
      final history = await _historyOrNull(id);
      if (isClosed) {
        return false;
      }
      emit(
        state.copyWith(
          status: QuoteDetailStatus.ready,
          quote: updated,
          history: history ?? state.history,
          isAccepting: false,
          actionFailure: null,
        ),
      );
      return true;
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isAccepting: false, actionFailure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isAccepting: false,
            actionFailure: const QuoteFailure.unknown(),
          ),
        );
      }
      return false;
    }
  }

  Future<bool> decline(String id, {String? reason}) async {
    if (isClosed || state.isBusy || state.quote == null) {
      return false;
    }
    emit(state.copyWith(isDeclining: true, actionFailure: null));
    try {
      final updated = await _repository.declineQuote(id, reason: reason);
      final history = await _historyOrNull(id);
      if (isClosed) {
        return false;
      }
      emit(
        state.copyWith(
          status: QuoteDetailStatus.ready,
          quote: updated,
          history: history ?? state.history,
          isDeclining: false,
          actionFailure: null,
        ),
      );
      return true;
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isDeclining: false, actionFailure: failure));
      }
      return false;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isDeclining: false,
            actionFailure: const QuoteFailure.unknown(),
          ),
        );
      }
      return false;
    }
  }

  Future<List<QuoteHistoryEntry>?> _historyOrNull(String id) async {
    try {
      final page = await _repository.fetchQuoteHistory(id, limit: 50);
      return page.items;
    } on QuoteFailure {
      return null;
    }
  }

  Future<PublicBusinessProfile?> _businessOrNull(String id) async {
    try {
      return await _repository.fetchPublicBusiness(id);
    } on QuoteFailure {
      return null;
    }
  }
}
