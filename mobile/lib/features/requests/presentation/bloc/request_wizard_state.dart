import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/request_failure.dart';
import '../../domain/request_models.dart';

part 'request_wizard_state.freezed.dart';

enum RequestWizardStep { device, problem, area, review }

enum PendingPhotoStatus { uploading, failed }

/// A picked photo that is still uploading or waiting to be retried.
class PendingPhoto {
  const PendingPhoto({
    required this.localId,
    required this.filename,
    required this.bytes,
    required this.status,
    this.progress = 0,
    this.failure,
  });

  final String localId;
  final String filename;
  final Uint8List bytes;
  final PendingPhotoStatus status;
  final double progress;
  final RequestFailure? failure;

  static const Object _unset = Object();

  PendingPhoto copyWith({
    PendingPhotoStatus? status,
    double? progress,
    Object? failure = _unset,
  }) {
    return PendingPhoto(
      localId: localId,
      filename: filename,
      bytes: bytes,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      failure: identical(failure, _unset)
          ? this.failure
          : failure as RequestFailure?,
    );
  }
}

@freezed
abstract class RequestWizardState with _$RequestWizardState {
  const RequestWizardState._();

  const factory RequestWizardState({
    required String clientRequestId,
    @Default(RequestWizardStep.device) RequestWizardStep step,
    RepairRequest? draft,
    RepairRequest? hydratedDraft,
    @Default(false) bool isLoadingDraft,
    RequestFailure? loadFailure,
    @Default(false) bool isSaving,
    @Default(false) bool isSubmitting,
    @Default(false) bool isCancelling,
    @Default(false) bool isPickingPhoto,
    RequestFailure? failure,
    @Default(<PendingPhoto>[]) List<PendingPhoto> pendingPhotos,
    @Default(<String>{}) Set<String> deletingImageIds,
    @Default(false) bool submitted,
    @Default(false) bool cancelled,
  }) = _RequestWizardState;

  int get stepNumber => step.index + 1;

  int get totalSteps => RequestWizardStep.values.length;

  int get photoCount => (draft?.images.length ?? 0) + pendingPhotos.length;

  bool get canAddPhoto =>
      draft != null &&
      photoCount < maxPhotosPerRequest &&
      !isPickingPhoto &&
      !isSaving;

  bool get hasActiveUploads => pendingPhotos.any(
    (photo) => photo.status == PendingPhotoStatus.uploading,
  );

  bool get hasPendingPhotos => pendingPhotos.isNotEmpty;

  bool get isDraftComplete {
    final request = draft;
    if (request == null) {
      return false;
    }
    final hasDevice =
        request.deviceModel != null ||
        (request.customDeviceLabel?.trim().isNotEmpty ?? false);
    return hasDevice &&
        request.repairCategory != null &&
        (request.description?.trim().isNotEmpty ?? false) &&
        request.area != null;
  }

  bool get canSubmit =>
      draft != null &&
      isDraftComplete &&
      draft!.status == RepairRequestStatus.draft &&
      !isSaving &&
      !isSubmitting &&
      !isCancelling &&
      pendingPhotos.isEmpty &&
      deletingImageIds.isEmpty;

  bool get isBusy => isSaving || isSubmitting || isCancelling;
}
