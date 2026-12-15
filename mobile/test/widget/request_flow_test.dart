import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/features/catalog/domain/catalog_failure.dart';
import 'package:repairquote/features/requests/domain/request_failure.dart';
import 'package:repairquote/features/requests/domain/request_models.dart';
import 'package:repairquote/features/requests/domain/request_repository.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';
import '../support/request_test_data.dart';

Future<AuthAppHarness> pumpHome(
  WidgetTester tester, {
  FakeCatalogRepository? catalog,
  FakeRequestRepository? requests,
  FakePhotoPicker? photoPicker,
}) {
  return pumpAuthApp(
    tester,
    session: buildSession(),
    catalog: catalog,
    requests: requests,
    photoPicker: photoPicker,
  );
}

Future<AuthAppHarness> openWizard(
  WidgetTester tester, {
  FakeCatalogRepository? catalog,
  FakeRequestRepository? requests,
  FakePhotoPicker? photoPicker,
}) async {
  final harness = await pumpHome(
    tester,
    catalog: catalog,
    requests: requests,
    photoPicker: photoPicker,
  );
  await tapKey(tester, 'home-start-request-cta');
  return harness;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> selectListedDevice(WidgetTester tester) async {
  await tapKey(tester, 'wizard-brand-tile');
  await tapKey(tester, 'catalog-brand-option-${samsungBrand.id}');
  await tapKey(tester, 'wizard-model-tile');
  await tapKey(tester, 'catalog-model-option-${galaxyA15.id}');
}

Future<void> fillProblemStep(WidgetTester tester) async {
  await tapKey(tester, 'wizard-category-screen-replacement');
  await tester.enterText(
    find.byKey(const ValueKey('wizard-description')),
    'Cracked screen in the top-right corner after a fall.',
  );
  await tester.pumpAndSettle();
  await tapKey(tester, 'wizard-problem-continue');
}

Future<void> fillAreaStep(WidgetTester tester) async {
  await tapKey(tester, 'wizard-district-tile');
  await tapKey(tester, 'catalog-district-option-${kathmanduDistrict.id}');
  await tapKey(tester, 'wizard-area-tile');
  await tapKey(tester, 'catalog-area-option-${thamelArea.id}');
  await tapKey(tester, 'wizard-area-continue');
}

void main() {
  testWidgets('home starts a request and the wizard saves each step', (
    tester,
  ) async {
    final harness = await openWizard(tester);

    expect(find.text('Which phone needs repair?'), findsOneWidget);
    expect(harness.catalog.brandCalls, 1);
    expect(harness.catalog.categoryCalls, 1);
    expect(harness.catalog.districtCalls, 1);

    await selectListedDevice(tester);
    await tapKey(tester, 'wizard-device-continue');

    expect(harness.requests.createCalls, 1);
    expect(find.text('What needs repair?'), findsOneWidget);

    await fillProblemStep(tester);
    expect(harness.requests.updateCalls, 1);
    expect(find.text('Where is the repair needed?'), findsOneWidget);

    await fillAreaStep(tester);
    expect(harness.requests.updateCalls, 2);
    expect(find.text('Review your request'), findsOneWidget);
    expect(find.text('Samsung Galaxy A15'), findsWidgets);
    expect(find.text('Screen replacement'), findsWidgets);
    expect(find.text('Thamel, Kathmandu'), findsOneWidget);

    await tapKey(tester, 'wizard-submit');

    expect(harness.requests.submitCalls, 1);
    expect(find.text('Request'), findsOneWidget);
    expect(find.text('Samsung Galaxy A15'), findsOneWidget);
    expect(
      find.text('Cracked screen in the top-right corner after a fall.'),
      findsOneWidget,
    );
    expect(find.text('Submitted'), findsWidgets);
  });

  testWidgets('a saved draft reappears on home and resumes at review', (
    tester,
  ) async {
    final draft = buildRequest(
      status: RepairRequestStatus.draft,
      repairCategory: screenRepair,
      description: 'Cracked glass near the camera.',
      area: const RequestArea(
        id: '00000000-0000-0000-0000-000000000501',
        districtId: '00000000-0000-0000-0000-000000000401',
        districtName: 'Kathmandu',
        name: 'Thamel',
      ),
    );
    final requests = FakeRequestRepository(requests: [draft]);
    final harness = await pumpHome(tester, requests: requests);

    expect(find.byKey(const ValueKey('home-draft-card')), findsOneWidget);
    await tapKey(tester, 'home-continue-draft');

    expect(harness.requests.fetchCalls, 1);
    expect(find.text('Review your request'), findsOneWidget);
    expect(find.text('Cracked glass near the camera.'), findsOneWidget);
    expect(find.text('Samsung Galaxy A15'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('wizard-submit')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wizard-submit')), findsOneWidget);
  });

  testWidgets('photos upload privately and can be retried after a failure', (
    tester,
  ) async {
    final picker = FakePhotoPicker()
      ..photo = PickedPhoto(filename: 'screen.jpg', bytes: tinyPngBytes);
    final requests = FakeRequestRepository()
      ..uploadFailure = const RequestFailure.network();
    await openWizard(tester, requests: requests, photoPicker: picker);

    await selectListedDevice(tester);
    await tapKey(tester, 'wizard-device-continue');
    await tapKey(tester, 'wizard-add-photo');

    expect(picker.calls, 1);
    expect(requests.uploadCalls, 1);
    expect(requests.lastUploadedFilename, 'screen.jpg');
    expect(find.text('1/3 photos'), findsOneWidget);
    expect(
      find.text('Upload failed. Retry or remove this photo.'),
      findsOneWidget,
    );

    requests.uploadFailure = null;
    await tapText(tester, 'Retry');

    expect(requests.uploadCalls, 2);
    expect(
      find.text('Upload failed. Retry or remove this photo.'),
      findsNothing,
    );
    expect(find.text('1/3 photos'), findsOneWidget);
  });

  testWidgets('the request list opens an owner-scoped detail screen', (
    tester,
  ) async {
    final submitted = buildRequest(
      id: '00000000-0000-0000-0000-000000000911',
      status: RepairRequestStatus.submitted,
      repairCategory: batteryRepair,
      description: 'Battery drains before lunch.',
      area: const RequestArea(
        id: '00000000-0000-0000-0000-000000000502',
        districtId: '00000000-0000-0000-0000-000000000401',
        districtName: 'Kathmandu',
        name: 'New Baneshwor',
      ),
      submittedAt: DateTime.utc(2026, 2, 1, 10),
    );
    await pumpHome(
      tester,
      requests: FakeRequestRepository(requests: [submitted]),
    );

    expect(find.byKey(const ValueKey('home-request-summary')), findsOneWidget);
    await tapKey(tester, 'home-see-all-requests');

    expect(find.text('My requests'), findsOneWidget);
    await tapKey(tester, 'request-card-${submitted.id}');

    expect(find.text('Request'), findsOneWidget);
    expect(find.text('Battery drains before lunch.'), findsOneWidget);
    expect(find.text('New Baneshwor, Kathmandu'), findsWidgets);
    expect(find.text('Submitted'), findsWidgets);
  });

  testWidgets('an unlisted device can be entered and saved', (tester) async {
    final harness = await openWizard(tester);

    await tapKey(tester, 'wizard-brand-tile');
    await tapKey(tester, 'catalog-brand-option-${samsungBrand.id}');
    await tapKey(tester, 'wizard-model-tile');
    await tapKey(tester, 'catalog-unlisted-device');
    await tester.enterText(
      find.byKey(const ValueKey('wizard-custom-device-field')),
      'Samsung Galaxy A54',
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'wizard-device-continue');

    expect(harness.requests.createCalls, 1);
    expect(harness.requests.requests.first.deviceLabel, 'Samsung Galaxy A54');
    expect(find.text('What needs repair?'), findsOneWidget);
  });

  testWidgets('a catalogue load failure can be retried in the wizard', (
    tester,
  ) async {
    final catalog = FakeCatalogRepository()
      ..brandsFailure = const CatalogFailure.network();
    await openWizard(tester, catalog: catalog);

    expect(
      find.text(
        'Could not reach RepairQuote. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('wizard-catalog-retry')), findsOneWidget);

    catalog.brandsFailure = null;
    await tapKey(tester, 'wizard-catalog-retry');

    expect(find.text('Which phone needs repair?'), findsOneWidget);
    expect(find.text('Choose a brand'), findsOneWidget);
  });
}
