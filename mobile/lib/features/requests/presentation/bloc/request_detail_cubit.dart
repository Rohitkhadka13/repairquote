import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/request_failure.dart';
import '../../domain/request_repository.dart';
import 'request_detail_state.dart';

class RequestDetailCubit extends Cubit<RequestDetailState> {
  RequestDetailCubit({required RequestRepository repository})
    : _repository = repository,
      super(const RequestDetailState());

  final RequestRepository _repository;

  Future<void> load(String id, {bool silent = false}) async {
    if (isClosed) {
      return;
    }
    if (!silent || state.request == null) {
      emit(state.copyWith(status: RequestDetailStatus.loading, failure: null));
    }
    try {
      final request = await _repository.fetchRequest(id);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: RequestDetailStatus.ready,
          request: request,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.request == null
                ? RequestDetailStatus.failure
                : RequestDetailStatus.ready,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: state.request == null
                ? RequestDetailStatus.failure
                : RequestDetailStatus.ready,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> cancel() async {
    final request = state.request;
    if (request == null || state.isCancelling) {
      return;
    }
    emit(state.copyWith(isCancelling: true, failure: null));
    try {
      final cancelled = await _repository.cancelRequest(request.id);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: RequestDetailStatus.ready,
          request: cancelled,
          isCancelling: false,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isCancelling: false, failure: failure));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isCancelling: false,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }
}
