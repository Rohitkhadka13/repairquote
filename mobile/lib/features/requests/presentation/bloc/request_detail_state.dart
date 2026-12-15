import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/request_failure.dart';
import '../../domain/request_models.dart';

part 'request_detail_state.freezed.dart';

enum RequestDetailStatus { loading, ready, failure }

@freezed
abstract class RequestDetailState with _$RequestDetailState {
  const RequestDetailState._();

  const factory RequestDetailState({
    @Default(RequestDetailStatus.loading) RequestDetailStatus status,
    RepairRequest? request,
    RequestFailure? failure,
    @Default(false) bool isCancelling,
  }) = _RequestDetailState;

  bool get isLoading => status == RequestDetailStatus.loading;

  bool get canCancel =>
      request != null &&
      (request!.status == RepairRequestStatus.draft ||
          request!.status == RepairRequestStatus.submitted) &&
      !isCancelling;

  bool get canEdit => request?.isDraft ?? false;
}
