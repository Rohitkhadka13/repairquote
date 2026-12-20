import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../../domain/quote_repository.dart';
import 'request_quotes_state.dart';

/// Loads and orders the owner's current quotes for one repair request.
class RequestQuotesCubit extends Cubit<RequestQuotesState> {
  RequestQuotesCubit({required QuoteRepository repository})
    : _repository = repository,
      super(const RequestQuotesState());

  static const int pageSize = 50;

  final QuoteRepository _repository;
  String? _requestId;

  Future<void> load(String requestId) {
    _requestId = requestId;
    return _load(keepContent: false);
  }

  Future<void> refresh() => _load(keepContent: true);

  void setSort(QuoteSort sort) {
    if (!isClosed && sort != state.sort) {
      emit(state.copyWith(sort: sort));
    }
  }

  Future<void> _load({required bool keepContent}) async {
    final requestId = _requestId;
    if (isClosed ||
        requestId == null ||
        state.status == RequestQuotesStatus.loading) {
      return;
    }
    if (!keepContent || state.quotes.isEmpty) {
      emit(
        state.copyWith(
          status: RequestQuotesStatus.loading,
          quotes: const [],
          failure: null,
        ),
      );
    } else {
      emit(state.copyWith(failure: null));
    }
    try {
      final page = await _repository.fetchRequestQuotes(
        requestId,
        limit: pageSize,
      );
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: RequestQuotesStatus.ready,
          quotes: page.items,
          failure: null,
        ),
      );
    } on QuoteFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.quotes.isEmpty
                ? RequestQuotesStatus.failure
                : RequestQuotesStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.quotes.isEmpty
                ? RequestQuotesStatus.failure
                : RequestQuotesStatus.ready,
            failure: const QuoteFailure.unknown(),
          ),
        );
      }
    }
  }
}
