import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/request_failure.dart';
import '../../domain/request_models.dart';
import '../../domain/request_repository.dart';
import 'request_wizard_state.dart';

/// Coordinates the four-step draft wizard with the server-backed draft.
class RequestWizardCubit extends Cubit<RequestWizardState> {
  RequestWizardCubit({
    required RequestRepository repository,
    required PhotoPicker photoPicker,
    required String clientRequestId,
    String Function()? newLocalId,
  }) : _repository = repository,
       _photoPicker = photoPicker,
       _newLocalId = newLocalId ?? (() => const Uuid().v4()),
       super(RequestWizardState(clientRequestId: clientRequestId));

  final RequestRepository _repository;
  final PhotoPicker _photoPicker;
  final String Function() _newLocalId;

  Future<void> start({String? draftId}) async {
    if (draftId == null || draftId.isEmpty) {
      return;
    }

    emit(
      state.copyWith(isLoadingDraft: true, loadFailure: null, failure: null),
    );

    try {
      final draft = await _repository.fetchRequest(draftId);
      if (isClosed) {
        return;
      }
      if (!draft.isDraft) {
        emit(
          state.copyWith(
            isLoadingDraft: false,
            loadFailure: const RequestFailure.conflict(),
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isLoadingDraft: false,
          draft: draft,
          hydratedDraft: draft,
          step: _initialStep(draft),
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isLoadingDraft: false, loadFailure: failure));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoadingDraft: false,
            loadFailure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> saveDevice({
    String? deviceModelId,
    String? customDeviceLabel,
  }) async {
    if (state.isBusy || isClosed) {
      return;
    }
    final label = customDeviceLabel?.trim();
    final hasModel = deviceModelId != null && deviceModelId.isNotEmpty;
    final hasLabel = label != null && label.isNotEmpty;
    if (hasModel == hasLabel) {
      return;
    }

    final draft = state.draft;
    if (draft != null) {
      final unchanged =
          (hasModel &&
              draft.deviceModel?.id == deviceModelId &&
              draft.customDeviceLabel == null) ||
          (hasLabel &&
              draft.customDeviceLabel == label &&
              draft.deviceModel == null);
      if (unchanged) {
        emit(state.copyWith(step: RequestWizardStep.problem, failure: null));
        return;
      }
    }

    emit(state.copyWith(isSaving: true, failure: null));
    try {
      final updated = draft == null
          ? hasModel
                ? await _repository.createDraft(
                    clientRequestId: state.clientRequestId,
                    deviceModelId: deviceModelId,
                  )
                : await _repository.createUnlistedDeviceDraft(
                    clientRequestId: state.clientRequestId,
                    customDeviceLabel: label!,
                  )
          : hasModel
          ? await _repository.updateDevice(
              draft.id,
              deviceModelId: deviceModelId,
            )
          : await _repository.updateUnlistedDevice(
              draft.id,
              customDeviceLabel: label!,
            );
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          draft: updated,
          step: RequestWizardStep.problem,
          isSaving: false,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, failure: failure));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSaving: false,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> saveProblem({
    required String repairCategoryId,
    required String description,
  }) async {
    if (state.isBusy || isClosed) {
      return;
    }
    final draft = state.draft;
    final trimmed = description.trim();
    if (draft == null || repairCategoryId.isEmpty || trimmed.isEmpty) {
      return;
    }

    final unchanged =
        draft.repairCategory?.id == repairCategoryId &&
        draft.description == trimmed;
    if (unchanged) {
      emit(state.copyWith(step: RequestWizardStep.area, failure: null));
      return;
    }

    emit(state.copyWith(isSaving: true, failure: null));
    try {
      final updated = await _repository.updateProblem(
        draft.id,
        repairCategoryId: repairCategoryId,
        description: trimmed,
      );
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          draft: updated,
          step: RequestWizardStep.area,
          isSaving: false,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, failure: failure));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSaving: false,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> saveArea({required String areaId}) async {
    if (state.isBusy || isClosed) {
      return;
    }
    final draft = state.draft;
    if (draft == null || areaId.isEmpty) {
      return;
    }
    if (draft.area?.id == areaId) {
      emit(state.copyWith(step: RequestWizardStep.review, failure: null));
      return;
    }

    emit(state.copyWith(isSaving: true, failure: null));
    try {
      final updated = await _repository.updateArea(draft.id, areaId: areaId);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          draft: updated,
          step: RequestWizardStep.review,
          isSaving: false,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, failure: failure));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSaving: false,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> submit() async {
    if (!state.canSubmit || isClosed) {
      return;
    }
    final draft = state.draft!;
    emit(state.copyWith(isSubmitting: true, failure: null));
    try {
      final submitted = await _repository.submitRequest(draft.id);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          draft: submitted,
          isSubmitting: false,
          submitted: true,
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSubmitting: false, failure: failure));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSubmitting: false,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  Future<void> cancelDraft() async {
    if (state.isBusy || isClosed) {
      return;
    }
    final draft = state.draft;
    if (draft == null) {
      return;
    }
    emit(state.copyWith(isCancelling: true, failure: null));
    try {
      final cancelled = await _repository.cancelRequest(draft.id);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          draft: cancelled,
          isCancelling: false,
          cancelled: true,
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

  Future<void> pickAndUploadPhoto() async {
    if (isClosed || !state.canAddPhoto) {
      return;
    }

    emit(state.copyWith(isPickingPhoto: true, failure: null));
    PickedPhoto? picked;
    try {
      picked = await _photoPicker.pickPhoto();
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            isPickingPhoto: false,
            failure: const RequestFailure.unknown(),
          ),
        );
      }
      return;
    }
    if (isClosed) {
      return;
    }
    if (picked == null) {
      emit(state.copyWith(isPickingPhoto: false));
      return;
    }
    if (picked.bytes.isEmpty) {
      emit(
        state.copyWith(
          isPickingPhoto: false,
          failure: const RequestFailure.unknown(),
        ),
      );
      return;
    }
    if (picked.bytes.length > maxImageUploadBytes) {
      emit(
        state.copyWith(
          isPickingPhoto: false,
          failure: const RequestFailure.imageTooLarge(),
        ),
      );
      return;
    }

    final pending = PendingPhoto(
      localId: _newLocalId(),
      filename: picked.filename.isEmpty ? 'photo.jpg' : picked.filename,
      bytes: picked.bytes,
      status: PendingPhotoStatus.uploading,
    );
    emit(
      state.copyWith(
        isPickingPhoto: false,
        pendingPhotos: [...state.pendingPhotos, pending],
        failure: null,
      ),
    );
    await _uploadPending(pending.localId);
  }

  Future<void> retryPhoto(String localId) async {
    if (isClosed) {
      return;
    }
    final index = state.pendingPhotos.indexWhere(
      (photo) => photo.localId == localId,
    );
    if (index < 0 ||
        state.pendingPhotos[index].status != PendingPhotoStatus.failed) {
      return;
    }
    final photos = [...state.pendingPhotos];
    photos[index] = photos[index].copyWith(
      status: PendingPhotoStatus.uploading,
      progress: 0,
      failure: null,
    );
    emit(state.copyWith(pendingPhotos: photos, failure: null));
    await _uploadPending(localId);
  }

  void removePendingPhoto(String localId) {
    if (isClosed) {
      return;
    }
    final index = state.pendingPhotos.indexWhere(
      (photo) => photo.localId == localId,
    );
    if (index < 0 ||
        state.pendingPhotos[index].status == PendingPhotoStatus.uploading) {
      return;
    }
    emit(
      state.copyWith(
        pendingPhotos: state.pendingPhotos
            .where((photo) => photo.localId != localId)
            .toList(growable: false),
      ),
    );
  }

  Future<void> deletePhoto(String imageId) async {
    if (isClosed || state.isBusy) {
      return;
    }
    final draft = state.draft;
    if (draft == null || state.deletingImageIds.contains(imageId)) {
      return;
    }
    emit(
      state.copyWith(
        deletingImageIds: {...state.deletingImageIds, imageId},
        failure: null,
      ),
    );
    try {
      await _repository.deleteImage(draft.id, imageId);
      if (isClosed) {
        return;
      }
      final current = state.draft;
      if (current == null) {
        return;
      }
      emit(
        state.copyWith(
          draft: current.copyWith(
            images: current.images
                .where((image) => image.id != imageId)
                .toList(growable: false),
          ),
          deletingImageIds: {
            for (final id in state.deletingImageIds)
              if (id != imageId) id,
          },
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            deletingImageIds: {
              for (final id in state.deletingImageIds)
                if (id != imageId) id,
            },
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            deletingImageIds: {
              for (final id in state.deletingImageIds)
                if (id != imageId) id,
            },
            failure: const RequestFailure.unknown(),
          ),
        );
      }
    }
  }

  void goToStep(RequestWizardStep target) {
    if (isClosed || state.isBusy || target.index >= state.step.index) {
      return;
    }
    emit(state.copyWith(step: target, failure: null));
  }

  void previousStep() {
    if (isClosed || state.isBusy || state.step == RequestWizardStep.device) {
      return;
    }
    emit(
      state.copyWith(
        step: RequestWizardStep.values[state.step.index - 1],
        failure: null,
      ),
    );
  }

  void clearFailure() {
    if (!isClosed) {
      emit(state.copyWith(failure: null));
    }
  }

  Future<void> _uploadPending(String localId) async {
    final draft = state.draft;
    final index = state.pendingPhotos.indexWhere(
      (photo) => photo.localId == localId,
    );
    if (draft == null || index < 0) {
      return;
    }
    final pending = state.pendingPhotos[index];

    try {
      final image = await _repository.uploadImage(
        draft.id,
        filename: pending.filename,
        bytes: pending.bytes,
        onProgress: (progress) => _updateProgress(localId, progress),
      );
      if (isClosed) {
        return;
      }
      final current = state.draft;
      if (current == null) {
        return;
      }
      emit(
        state.copyWith(
          draft: current.copyWith(images: [...current.images, image]),
          pendingPhotos: state.pendingPhotos
              .where((photo) => photo.localId != localId)
              .toList(growable: false),
          failure: null,
        ),
      );
    } on RequestFailure catch (failure) {
      if (!isClosed) {
        _markPendingFailed(localId, failure);
      }
    } on Object {
      if (!isClosed) {
        _markPendingFailed(localId, const RequestFailure.unknown());
      }
    }
  }

  void _updateProgress(String localId, double progress) {
    if (isClosed) {
      return;
    }
    final index = state.pendingPhotos.indexWhere(
      (photo) => photo.localId == localId,
    );
    if (index < 0) {
      return;
    }
    final photos = [...state.pendingPhotos];
    photos[index] = photos[index].copyWith(
      status: PendingPhotoStatus.uploading,
      progress: progress.clamp(0, 1),
    );
    emit(state.copyWith(pendingPhotos: photos));
  }

  void _markPendingFailed(String localId, RequestFailure failure) {
    final index = state.pendingPhotos.indexWhere(
      (photo) => photo.localId == localId,
    );
    if (index < 0) {
      return;
    }
    final photos = [...state.pendingPhotos];
    photos[index] = photos[index].copyWith(
      status: PendingPhotoStatus.failed,
      failure: failure,
    );
    emit(state.copyWith(pendingPhotos: photos, failure: failure));
  }

  static RequestWizardStep _initialStep(RepairRequest draft) {
    if (draft.repairCategory == null ||
        (draft.description?.trim().isEmpty ?? true)) {
      return RequestWizardStep.problem;
    }
    if (draft.area == null) {
      return RequestWizardStep.area;
    }
    return RequestWizardStep.review;
  }
}
