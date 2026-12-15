import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/requests/domain/request_failure.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/requests/domain/request_repository.dart';
import 'package:repairquote/features/requests/presentation/bloc/request_wizard_cubit.dart';
import 'package:repairquote/features/requests/presentation/bloc/request_wizard_state.dart';
import 'package:repairquote/features/requests/presentation/bloc/requests_cubit.dart';
import 'package:repairquote/features/requests/presentation/bloc/requests_state.dart';

import '../support/catalog_test_data.dart';
import '../support/request_test_data.dart';

class _BlockingRequestRepository extends FakeRequestRepository {
  final Completer<void> gate = Completer<void>();

  @override
  Future<RepairRequestImage> uploadImage(
    String requestId, {
    required String filename,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  }) async {
    await gate.future;
    return super.uploadImage(
      requestId,
      filename: filename,
      bytes: bytes,
      onProgress: onProgress,
    );
  }
}

RepairRequest _completeDraft({List<RepairRequestImage> images = const []}) {
  return buildRequest(
    status: RepairRequestStatus.draft,
    repairCategory: screenRepair,
    description: 'Cracked screen.',
    area: const RequestArea(
      id: '00000000-0000-0000-0000-000000000501',
      districtId: '00000000-0000-0000-0000-000000000401',
      districtName: 'Kathmandu',
      name: 'Thamel',
    ),
    images: images,
  );
}

void main() {
  group('RequestsCubit', () {
    late FakeRequestRepository repository;
    late RequestsCubit cubit;

    setUp(() {
      repository = FakeRequestRepository(requests: [_completeDraft()]);
      cubit = RequestsCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('load publishes the owner-scoped list and latest draft', () async {
      await cubit.load();

      expect(cubit.state.status, RequestsStatus.ready);
      expect(cubit.state.requests, hasLength(1));
      expect(cubit.state.latestDraft, isNotNull);
      expect(repository.fetchListCalls, 1);
    });

    test(
      'a failed refresh keeps existing content and exposes the failure',
      () async {
        await cubit.load();
        repository.fetchFailure = const RequestFailure.network();

        await cubit.refresh();

        expect(cubit.state.status, RequestsStatus.ready);
        expect(cubit.state.requests, hasLength(1));
        expect(cubit.state.failure, const RequestFailure.network());
      },
    );

    test('clear resets content after sign-out', () async {
      await cubit.load();
      cubit.clear();

      expect(cubit.state.requests, isEmpty);
      expect(cubit.state.status, RequestsStatus.initial);
    });
  });

  group('RequestWizardCubit', () {
    late FakeRequestRepository repository;
    late FakePhotoPicker picker;
    late RequestWizardCubit cubit;

    setUp(() {
      repository = FakeRequestRepository();
      picker = FakePhotoPicker();
      cubit = RequestWizardCubit(
        repository: repository,
        photoPicker: picker,
        clientRequestId: 'client-1',
      );
    });

    tearDown(() => cubit.close());

    test('device choice creates a draft and advances the wizard', () async {
      await cubit.saveDevice(deviceModelId: galaxyA15.id);

      expect(repository.createCalls, 1);
      expect(cubit.state.draft?.clientRequestId, 'client-1');
      expect(cubit.state.draft?.deviceModel, galaxyA15);
      expect(cubit.state.step, RequestWizardStep.problem);
      expect(cubit.state.isSaving, isFalse);
    });

    test('saving each step persists it and reaches review', () async {
      await cubit.saveDevice(deviceModelId: galaxyA15.id);
      await cubit.saveProblem(
        repairCategoryId: screenRepair.id,
        description: 'Cracked screen.',
      );
      expect(cubit.state.step, RequestWizardStep.area);

      await cubit.saveArea(areaId: thamelArea.id);
      expect(cubit.state.step, RequestWizardStep.review);
      expect(cubit.state.canSubmit, isTrue);
    });

    test('submit moves the draft to submitted', () async {
      await cubit.saveDevice(deviceModelId: galaxyA15.id);
      await cubit.saveProblem(
        repairCategoryId: screenRepair.id,
        description: 'Cracked screen.',
      );
      await cubit.saveArea(areaId: thamelArea.id);

      await cubit.submit();

      expect(repository.submitCalls, 1);
      expect(cubit.state.submitted, isTrue);
      expect(cubit.state.draft?.status, RepairRequestStatus.submitted);
      expect(cubit.state.canSubmit, isFalse);
    });

    test('discarding a draft cancels it through the API', () async {
      await cubit.saveDevice(deviceModelId: galaxyA15.id);

      await cubit.cancelDraft();

      expect(repository.cancelCalls, 1);
      expect(cubit.state.cancelled, isTrue);
      expect(cubit.state.draft?.status, RepairRequestStatus.cancelled);
    });

    test(
      'a photo uploads, joins the draft, and clears pending state',
      () async {
        await cubit.saveDevice(deviceModelId: galaxyA15.id);
        picker.photo = PickedPhoto(filename: 'screen.jpg', bytes: tinyPngBytes);

        await cubit.pickAndUploadPhoto();

        expect(repository.uploadCalls, 1);
        expect(cubit.state.pendingPhotos, isEmpty);
        expect(cubit.state.draft?.images, hasLength(1));
        expect(cubit.state.photoCount, 1);
      },
    );

    test('a failed upload stays pending and can be retried', () async {
      repository.uploadFailure = const RequestFailure.network();
      await cubit.saveDevice(deviceModelId: galaxyA15.id);
      picker.photo = PickedPhoto(filename: 'screen.jpg', bytes: tinyPngBytes);

      await cubit.pickAndUploadPhoto();

      expect(
        cubit.state.pendingPhotos.single.status,
        PendingPhotoStatus.failed,
      );
      expect(cubit.state.canAddPhoto, isTrue);

      repository.uploadFailure = null;
      await cubit.retryPhoto(cubit.state.pendingPhotos.single.localId);

      expect(repository.uploadCalls, 2);
      expect(cubit.state.pendingPhotos, isEmpty);
      expect(cubit.state.draft?.images, hasLength(1));
    });

    test('no more than three photos can be added', () async {
      final images = [
        buildImage(id: 'image-1'),
        buildImage(id: 'image-2'),
        buildImage(id: 'image-3'),
      ];
      repository.requests.add(_completeDraft(images: images));
      await cubit.start(draftId: repository.requests.first.id);

      expect(cubit.state.photoCount, 3);
      expect(cubit.state.canAddPhoto, isFalse);

      await cubit.pickAndUploadPhoto();

      expect(picker.calls, 0);
    });

    test('submit stays disabled while an upload is pending', () async {
      final blocking = _BlockingRequestRepository()
        ..requests.add(_completeDraft());
      final blockingCubit = RequestWizardCubit(
        repository: blocking,
        photoPicker: picker,
        clientRequestId: 'client-1',
      );
      addTearDown(blockingCubit.close);
      await blockingCubit.start(draftId: blocking.requests.first.id);
      picker.photo = PickedPhoto(filename: 'screen.jpg', bytes: tinyPngBytes);

      final upload = blockingCubit.pickAndUploadPhoto();
      await pumpEventQueue();

      expect(blockingCubit.state.pendingPhotos, hasLength(1));
      expect(blockingCubit.state.canSubmit, isFalse);

      blocking.gate.complete();
      await upload;

      expect(blockingCubit.state.pendingPhotos, isEmpty);
      expect(blockingCubit.state.canSubmit, isTrue);
    });

    test('resume picks the first incomplete step', () async {
      repository.requests.add(buildRequest(status: RepairRequestStatus.draft));
      await cubit.start(draftId: repository.requests.first.id);

      expect(cubit.state.step, RequestWizardStep.problem);
      expect(cubit.state.hydratedDraft, isNotNull);
    });
  });
}
