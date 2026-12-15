import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/request_failure.dart';
import '../../domain/request_models.dart';

part 'requests_state.freezed.dart';

enum RequestsStatus { initial, loading, ready, failure }

@freezed
abstract class RequestsState with _$RequestsState {
  const RequestsState._();

  const factory RequestsState({
    @Default(RequestsStatus.initial) RequestsStatus status,
    @Default(<RepairRequest>[]) List<RepairRequest> requests,
    RequestFailure? failure,
  }) = _RequestsState;

  RepairRequest? get latestDraft {
    for (final request in requests) {
      if (request.isDraft) {
        return request;
      }
    }
    return null;
  }

  RepairRequest? get latestSubmitted {
    for (final request in requests) {
      if (request.status == RepairRequestStatus.submitted) {
        return request;
      }
    }
    return null;
  }

  bool get hasRequests => requests.isNotEmpty;

  bool get isLoading =>
      status == RequestsStatus.loading || status == RequestsStatus.initial;
}
