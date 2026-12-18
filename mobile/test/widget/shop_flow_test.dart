import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/app/router/app_router.dart';
import 'package:repairquote/features/catalog/domain/catalog_failure.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';
import '../support/shop_test_data.dart';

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

Future<void> enterKey(WidgetTester tester, String key, String value) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

Future<void> scrollToKey(WidgetTester tester, String key) async {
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
}

GoRouter _router(WidgetTester tester) {
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Future<AuthAppHarness> pumpHome(
  WidgetTester tester, {
  FakeShopRepository? shop,
}) {
  return pumpAuthApp(tester, session: buildSession(), shop: shop);
}

Future<void> openShop(WidgetTester tester) async {
  await tapKey(tester, 'home-shop-tools');
}

Future<void> fillOnboardingForm(
  WidgetTester tester, {
  String name = 'Himalaya Phone Care',
  String description = 'Screen and battery repairs in Baneshwor.',
  String phone = '9812345678',
}) async {
  await enterKey(tester, 'shop-name-field', name);
  await enterKey(tester, 'shop-description-field', description);
  await enterKey(tester, 'shop-phone-field', phone);
  await tapKey(tester, 'shop-district-tile');
  await tapKey(tester, 'catalog-district-option-${kathmanduDistrict.id}');
  await tapKey(tester, 'shop-area-tile');
  await tapKey(tester, 'catalog-area-option-${baneshworArea.id}');
  await tapKey(tester, 'shop-service-area-${thamelArea.id}');
  await tapKey(tester, 'shop-category-${screenRepair.id}');
  await enterKey(tester, 'shop-address-field', 'Near Baneshwor Chowk');
  await enterKey(tester, 'shop-landmark-field', 'Opposite the bank');
}

void main() {
  testWidgets('unauthenticated users are redirected from shop routes', (
    tester,
  ) async {
    await pumpAuthApp(tester);

    for (final path in [
      RoutePaths.shop,
      RoutePaths.shopEdit,
      RoutePaths.shopInbox,
      RoutePaths.shopRequestDetail.replaceFirst(':id', shopRequestId),
    ]) {
      _router(tester).go(path);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    }
  });

  testWidgets('onboarding validates, creates a pending shop, and edits it', (
    tester,
  ) async {
    final harness = await pumpHome(tester);
    expect(find.byKey(const ValueKey('home-shop-card')), findsOneWidget);
    expect(harness.shop.fetchBusinessCalls, 0);

    await openShop(tester);

    expect(harness.shop.fetchBusinessCalls, 1);
    expect(find.text('Set up your shop'), findsOneWidget);
    expect(harness.catalog.categoryCalls, 1);
    expect(harness.catalog.districtCalls, 1);
    expect(harness.catalog.areaCalls, 2);

    await tapKey(tester, 'shop-form-submit');
    expect(find.text('Enter your shop name.'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-area-error')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('shop-service-areas-error')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('shop-categories-error')), findsOneWidget);
    expect(harness.shop.createCalls, 0);

    await fillOnboardingForm(tester);

    final primaryCheckbox = tester.widget<CheckboxListTile>(
      find.byKey(ValueKey('shop-service-area-${baneshworArea.id}')),
    );
    expect(primaryCheckbox.value, isTrue);
    expect(primaryCheckbox.onChanged, isNull);

    await tapKey(tester, 'shop-form-submit');

    expect(harness.shop.createCalls, 1);
    expect(harness.shop.lastCreatedInput?.name, 'Himalaya Phone Care');
    expect(
      harness.shop.lastCreatedInput?.description,
      'Screen and battery repairs in Baneshwor.',
    );
    expect(harness.shop.lastCreatedInput?.phone, '9812345678');
    expect(harness.shop.lastCreatedInput?.areaId, baneshworArea.id);
    expect(harness.shop.lastCreatedInput?.addressLine, 'Near Baneshwor Chowk');
    expect(harness.shop.lastCreatedInput?.landmark, 'Opposite the bank');
    expect(harness.shop.lastCreatedServiceAreaIds, [
      baneshworArea.id,
      thamelArea.id,
    ]);
    expect(harness.shop.lastCreatedRepairCategoryIds, [screenRepair.id]);

    expect(find.byKey(const ValueKey('shop-status-pending')), findsOneWidget);
    expect(find.text('Pending approval'), findsOneWidget);
    await scrollToKey(tester, 'shop-profile-card');
    expect(find.text('Himalaya Phone Care'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-open-inbox')), findsNothing);

    await tapKey(tester, 'shop-edit-profile');

    expect(find.text('Edit shop profile'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('shop-name-field')))
          .controller
          ?.text,
      'Himalaya Phone Care',
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(ValueKey('shop-service-area-${baneshworArea.id}')),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(ValueKey('shop-service-area-${thamelArea.id}')),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(ValueKey('shop-category-${screenRepair.id}')),
          )
          .value,
      isTrue,
    );

    await enterKey(tester, 'shop-name-field', 'Himalaya Mobile Hub');
    await tapKey(tester, 'shop-service-area-${patanArea.id}');
    await tapKey(tester, 'shop-category-${batteryRepair.id}');
    await tapKey(tester, 'shop-form-submit');

    expect(harness.shop.updateCalls, 1);
    expect(harness.shop.replaceCategoriesCalls, 1);
    expect(harness.shop.replaceServiceAreasCalls, 1);
    expect(harness.shop.lastUpdatedInput?.name, 'Himalaya Mobile Hub');
    expect(harness.shop.lastRepairCategoryIds, [
      screenRepair.id,
      batteryRepair.id,
    ]);
    expect(harness.shop.lastServiceAreaIds, [
      baneshworArea.id,
      thamelArea.id,
      patanArea.id,
    ]);
    expect(find.text('Shop profile saved.'), findsOneWidget);
    await scrollToKey(tester, 'shop-profile-card');
    expect(find.text('Himalaya Mobile Hub'), findsOneWidget);
  });

  testWidgets('onboarding catalogue failure can be retried', (tester) async {
    final catalog = FakeCatalogRepository()
      ..categoriesFailure = const CatalogFailure.network();
    final harness = await pumpAuthApp(
      tester,
      session: buildSession(),
      catalog: catalog,
    );

    await openShop(tester);

    expect(
      find.byKey(const ValueKey('shop-form-catalog-failure')),
      findsOneWidget,
    );
    expect(find.text('Shop options unavailable'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-name-field')), findsNothing);

    catalog.categoriesFailure = null;
    await tapKey(tester, 'shop-form-catalog-retry');

    expect(find.byKey(const ValueKey('shop-name-field')), findsOneWidget);
    expect(harness.catalog.categoryCalls, 2);
  });

  testWidgets('active shop browses eligible requests and private photos', (
    tester,
  ) async {
    final request = buildShopRequest();
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [request],
    );
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);

    expect(find.byKey(const ValueKey('shop-status-active')), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);

    await tapKey(tester, 'shop-open-inbox');

    expect(harness.shop.inboxCalls, 1);
    expect(harness.shop.lastInboxLimit, 50);
    expect(
      find.byKey(const ValueKey('shop-inbox-privacy-note')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Customer names, phone numbers, and exact addresses are hidden.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('shop-request-card-${request.id}')),
      findsOneWidget,
    );
    expect(find.text('Samsung Galaxy A15'), findsOneWidget);
    expect(find.text('Screen replacement'), findsOneWidget);
    expect(find.text('Thamel, Kathmandu'), findsOneWidget);
    expect(find.text('1 photo'), findsOneWidget);
    expect(find.textContaining('Sita Sharma'), findsNothing);
    expect(find.textContaining('sita@example.com'), findsNothing);
    expect(find.textContaining('9812345678'), findsNothing);

    await tapKey(tester, 'shop-request-card-${request.id}');

    expect(harness.shop.requestCalls, 1);
    expect(harness.shop.lastRequestId, request.id);
    expect(find.text('Request details'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('shop-request-privacy-note')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Customer identity is hidden. You see only the device, problem, area, description, and photos.',
      ),
      findsOneWidget,
    );
    expect(find.text('Samsung Galaxy A15'), findsWidgets);
    expect(
      find.text('Cracked screen on the top-right corner.'),
      findsOneWidget,
    );

    final imageKey = ValueKey('shop-request-image-$shopImageId');
    await scrollToKey(tester, 'shop-request-image-$shopImageId');
    expect(harness.shop.loadImageCalls, 1);
    expect(harness.shop.lastImageUrl, contains('/repair-requests/'));
    expect(
      find.descendant(of: find.byKey(imageKey), matching: find.byType(Image)),
      findsOneWidget,
    );
    await scrollToKey(tester, 'shop-request-no-quotes-note');
    expect(
      find.byKey(const ValueKey('shop-request-no-quotes-note')),
      findsOneWidget,
    );
    expect(find.textContaining('Sita Sharma'), findsNothing);
    expect(find.textContaining('sita@example.com'), findsNothing);
    expect(find.textContaining('9812345678'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(harness.shop.inboxCalls, 2);
    expect(find.text('Request inbox'), findsOneWidget);
  });

  for (final status in [BusinessStatus.pending, BusinessStatus.suspended]) {
    testWidgets('${status.name} shop can edit but inbox is locked locally', (
      tester,
    ) async {
      final shop = FakeShopRepository(
        business: buildBusinessProfile(status: status),
        requests: [buildShopRequest()],
      );
      final harness = await pumpHome(tester, shop: shop);

      await openShop(tester);
      await scrollToKey(tester, 'shop-profile-card');

      expect(
        find.byKey(ValueKey('shop-status-${status.name}')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('shop-open-inbox')), findsNothing);
      expect(find.byKey(const ValueKey('shop-edit-profile')), findsOneWidget);

      _router(tester).go(RoutePaths.shopInbox);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('shop-inbox-locked')), findsOneWidget);
      expect(find.text('Inbox locked'), findsOneWidget);
      expect(find.byKey(const ValueKey('shop-inbox-back')), findsOneWidget);
      expect(harness.shop.inboxCalls, 0);
      expect(harness.shop.requestCalls, 0);

      await tapKey(tester, 'shop-inbox-back');
      expect(find.text('Your shop'), findsOneWidget);
    });
  }

  testWidgets('closed shop cannot open inbox or edit', (tester) async {
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.closed),
      requests: [buildShopRequest()],
    );
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);
    await scrollToKey(tester, 'shop-profile-card');

    expect(find.byKey(const ValueKey('shop-status-closed')), findsOneWidget);
    expect(find.text('Shop closed'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-open-inbox')), findsNothing);
    expect(find.byKey(const ValueKey('shop-edit-profile')), findsNothing);

    _router(tester).go(RoutePaths.shopInbox);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-inbox-locked')), findsOneWidget);
    expect(harness.shop.inboxCalls, 0);

    _router(tester).go(RoutePaths.shopEdit);
    await tester.pumpAndSettle();
    expect(find.text('Shop closed'), findsWidgets);
    expect(find.byKey(const ValueKey('shop-form-submit')), findsNothing);
    expect(find.byKey(const ValueKey('shop-edit-back')), findsOneWidget);
    expect(harness.catalog.categoryCalls, 0);

    await tapKey(tester, 'shop-edit-back');
    expect(find.byKey(const ValueKey('shop-status-closed')), findsOneWidget);
  });

  testWidgets('active shop inbox shows a real empty state', (tester) async {
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
    );
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);
    await tapKey(tester, 'shop-open-inbox');

    expect(harness.shop.inboxCalls, 1);
    expect(find.byKey(const ValueKey('shop-inbox-empty')), findsOneWidget);
    expect(find.text('No matching requests'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('shop-inbox-privacy-note')),
      findsOneWidget,
    );
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('inbox failure retries and forbidden state locks the inbox', (
    tester,
  ) async {
    final request = buildShopRequest();
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
    )..inboxFailure = const ShopFailure.network();
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);
    await tapKey(tester, 'shop-open-inbox');

    expect(find.text('Inbox unavailable'), findsOneWidget);
    expect(harness.shop.inboxCalls, 1);

    shop.inboxFailure = null;
    shop.requests.add(request);
    await tapKey(tester, 'shop-inbox-retry');

    expect(harness.shop.inboxCalls, 2);
    expect(
      find.byKey(ValueKey('shop-request-card-${request.id}')),
      findsOneWidget,
    );

    shop.inboxFailure = const ShopFailure.forbidden();
    await tapKey(tester, 'shop-inbox-refresh');

    expect(harness.shop.inboxCalls, 3);
    expect(find.byKey(const ValueKey('shop-inbox-locked')), findsOneWidget);
  });

  testWidgets('missing shop request shows unavailable and returns to inbox', (
    tester,
  ) async {
    final request = buildShopRequest();
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [request],
    )..requestFailure = const ShopFailure.notFound();
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);
    await tapKey(tester, 'shop-open-inbox');
    await tapKey(tester, 'shop-request-card-${request.id}');

    expect(find.text('Request no longer available'), findsOneWidget);
    expect(find.textContaining('outside your service areas'), findsOneWidget);
    expect(harness.shop.requestCalls, 1);

    await tapKey(tester, 'shop-request-back');

    expect(harness.shop.inboxCalls, 2);
    expect(find.text('Request inbox'), findsOneWidget);
  });

  testWidgets('request detail retries failures and private photos', (
    tester,
  ) async {
    final request = buildShopRequest();
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
      requests: [request],
    )..requestFailure = const ShopFailure.network();
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);
    await tapKey(tester, 'shop-open-inbox');
    await tapKey(tester, 'shop-request-card-${request.id}');

    expect(find.text('Request unavailable'), findsOneWidget);
    expect(harness.shop.requestCalls, 1);

    shop.requestFailure = null;
    await tapKey(tester, 'shop-request-retry');

    expect(harness.shop.requestCalls, 2);
    expect(find.text('Request details'), findsOneWidget);

    shop.imageFailure = const ShopFailure.network();
    _router(
      tester,
    ).go(RoutePaths.shopRequestDetail.replaceFirst(':id', request.id));
    await tester.pumpAndSettle();

    await scrollToKey(tester, 'shop-request-image-$shopImageId');
    expect(harness.shop.loadImageCalls, 2);
    final imageFinder = find.byKey(ValueKey('shop-request-image-$shopImageId'));
    expect(
      find.descendant(of: imageFinder, matching: find.text('Try again')),
      findsOneWidget,
    );

    shop.imageFailure = null;
    await tester.tap(
      find.descendant(of: imageFinder, matching: find.text('Try again')),
    );
    await tester.pumpAndSettle();

    expect(harness.shop.loadImageCalls, 3);
    expect(
      find.descendant(of: imageFinder, matching: find.byType(Image)),
      findsOneWidget,
    );
  });

  testWidgets('shop state is cleared when the session signs out', (
    tester,
  ) async {
    final shop = FakeShopRepository(
      business: buildBusinessProfile(status: BusinessStatus.active),
    );
    final harness = await pumpHome(tester, shop: shop);

    await openShop(tester);
    expect(find.byKey(const ValueKey('shop-status-active')), findsOneWidget);
    expect(harness.shop.fetchBusinessCalls, 1);

    await tester.pageBack();
    await tester.pumpAndSettle();

    final signOut = find.widgetWithText(FilledButton, 'Sign out');
    await tester.ensureVisible(signOut);
    await tester.pumpAndSettle();
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sita@example.com');
    await tester.enterText(fields.at(1), 'correct horse battery staple');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Sita Sharma'), findsOneWidget);

    await openShop(tester);
    expect(harness.shop.fetchBusinessCalls, 2);
    expect(find.byKey(const ValueKey('shop-status-active')), findsOneWidget);
  });
}
