import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/request_failure.dart';
import '../../domain/request_repository.dart';
import 'requests_state.dart';

/// Shared owner-scoped request list used by home and the request list.
class RequestsCubit extends Cubit<RequestsState> {
  RequestsCubit({required RequestRepository repository})
    : _repository = repository,
      super(const RequestsState());

  final RequestRepository _repository;

  Future<void> load() => _load(keepContent: false);

  /// Reloads without blanking an existing list.
  Future<void> refresh() => _load(keepContent: true);

  void clear() {
    if (!isClosed) {
      emit(const RequestsState());
    }
  }

  Future<void> _load({required bool keepContent}) async {
    if (isClosed || state.status == RequestsStatus.loading) {
      return;
    }

    if (!keepContent || state.requests.isEmpty) {
      emit(state.copyWith(status: RequestsStatus.loading, failure: null));
    }

    try {
      final page = await _repository.fetchRequests();
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: RequestsStatus.ready,
          requests: page.items,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.requests.isEmpty
                ? RequestsStatus.failure
                : RequestsStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.requests.isEmpty
                ? RequestsStatus.failure
                : RequestsStatus.ready,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }
}
