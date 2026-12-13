import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/features/catalog/domain/catalog_failure.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';

Future<AuthAppHarness> openCatalog(
  WidgetTester tester, {
  FakeCatalogRepository? catalog,
}) async {
  final harness = await pumpAuthApp(
    tester,
    session: buildSession(),
    catalog: catalog,
  );

  await tester.tap(find.text('Choose device and area'));
  await tester.pumpAndSettle();

  return harness;
}

Future<void> selectSamsung(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('catalog-brand-tile')));
  await tester.pumpAndSettle();
  await tester.tap(
    find.byKey(ValueKey('catalog-brand-option-${samsungBrand.id}')),
  );
  await tester.pumpAndSettle();
}

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the home entry opens the catalogue and loads options', (
    tester,
  ) async {
    final harness = await openCatalog(tester);

    expect(find.byKey(const ValueKey('catalog-page')), findsOneWidget);
    expect(find.text('Start a repair'), findsOneWidget);
    expect(find.text('Your device'), findsOneWidget);
    expect(find.text('Repair needed'), findsOneWidget);
    expect(find.text('Screen replacement'), findsOneWidget);
    expect(find.text('Battery replacement'), findsOneWidget);
    expect(harness.catalog.brandCalls, 1);
    expect(harness.catalog.categoryCalls, 1);
    expect(harness.catalog.districtCalls, 1);
  });

  testWidgets('a user can select a listed device, problem, and area', (
    tester,
  ) async {
    final harness = await openCatalog(tester);

    await selectSamsung(tester);
    expect(find.text('Samsung'), findsWidgets);
    expect(harness.catalog.lastModelBrandId, samsungBrand.id);

    await tester.tap(find.byKey(const ValueKey('catalog-model-tile')));
    await tester.pumpAndSettle();
    expect(find.text('Galaxy A15'), findsOneWidget);
    await tester.tap(
      find.byKey(ValueKey('catalog-model-option-${galaxyA15.id}')),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('catalog-category-screen-replacement')),
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const ValueKey('catalog-district-tile')));
    await tester.tap(find.byKey(const ValueKey('catalog-district-tile')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('catalog-district-option-${kathmanduDistrict.id}')),
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const ValueKey('catalog-area-tile')));
    await tester.tap(find.byKey(const ValueKey('catalog-area-tile')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('catalog-area-option-${thamelArea.id}')),
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const ValueKey('catalog-summary')));

    expect(find.text('Samsung Galaxy A15'), findsWidgets);
    expect(find.text('Screen replacement'), findsWidgets);
    expect(find.text('Thamel, Kathmandu'), findsOneWidget);
    expect(find.text('Not selected'), findsNothing);
  });

  testWidgets('an unlisted device can be entered manually', (tester) async {
    await openCatalog(tester);
    await selectSamsung(tester);

    await tester.tap(find.byKey(const ValueKey('catalog-model-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('catalog-unlisted-device')));
    await tester.pumpAndSettle();

    final field = find.byKey(const ValueKey('catalog-custom-device-field'));
    expect(field, findsOneWidget);

    await tester.enterText(field, 'Redmi Note 12');
    await tester.pumpAndSettle();

    expect(find.text('Redmi Note 12'), findsWidgets);

    await scrollTo(
      tester,
      find.byKey(const ValueKey('catalog-use-listed-device')),
    );
    await tester.tap(find.byKey(const ValueKey('catalog-use-listed-device')));
    await tester.pumpAndSettle();

    expect(field, findsNothing);
  });

  testWidgets('model search is debounced and filters the sheet', (
    tester,
  ) async {
    await openCatalog(tester);
    await selectSamsung(tester);

    await tester.tap(find.byKey(const ValueKey('catalog-model-tile')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('catalog-model-search')),
      'S24',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Galaxy S24'), findsOneWidget);
    expect(find.text('Galaxy A15'), findsNothing);
  });

  testWidgets('a load failure shows a safe message and can be retried', (
    tester,
  ) async {
    final catalog = FakeCatalogRepository()
      ..brandsFailure = const CatalogFailure.network();

    await openCatalog(tester, catalog: catalog);

    expect(find.text('Catalogue unavailable'), findsOneWidget);
    expect(
      find.text(
        'Could not reach RepairQuote. Check your connection and try again.',
      ),
      findsOneWidget,
    );

    catalog.brandsFailure = null;
    await tester.tap(find.byKey(const ValueKey('catalog-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Your device'), findsOneWidget);
    expect(find.text('Screen replacement'), findsOneWidget);
  });
}
