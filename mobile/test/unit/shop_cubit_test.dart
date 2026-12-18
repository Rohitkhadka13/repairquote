import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/catalog/domain/catalog_failure.dart';
import 'package:repairquote/features/shop/domain/shop_failure.dart';
import 'package:repairquote/features/shop/domain/shop_models.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_cubit.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_form_cubit.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_form_state.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_inbox_cubit.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_inbox_state.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_request_detail_cubit.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_request_detail_state.dart';
import 'package:repairquote/features/shop/presentation/bloc/shop_state.dart';

import '../support/catalog_test_data.dart';
import '../support/shop_test_data.dart';

ShopBusinessInput _input({
  String name = 'Himalaya Phone Care',
  String? description = 'Screen repairs in Baneshwor.',
  String phone = '9812345678',
  String areaId = '00000000-0000-0000-0000-000000000502',
}) {
  return ShopBusinessInput(
    name: name,
    description: description,
    phone: phone,
    areaId: areaId,
    addressLine: 'Near Baneshwor Chowk',
    landmark: 'Opposite the bank',
  );
}

void main() {
  group('ShopCubit', () {
    late FakeShopRepository repository;
    late ShopCubit cubit;

    setUp(() {
      repository = FakeShopRepository();
      cubit = ShopCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('load with no business publishes the onboarding state', () async {
      await cubit.load();

      expect(cubit.state.status, ShopLoadStatus.ready);
      expect(cubit.state.business, isNull);
      expect(cubit.state.needsOnboarding, isTrue);
      expect(repository.fetchBusinessCalls, 1);
    });

    test('load publishes the owned business', () async {
      repository.business = buildBusinessProfile(status: BusinessStatus.active);

      await cubit.load();

      expect(cubit.state.status, ShopLoadStatus.ready);
      expect(cubit.state.business?.status, BusinessStatus.active);
      expect(cubit.state.needsOnboarding, isFalse);
      expect(cubit.state.failure, isNull);
    });

    test('load failure without a profile exposes the failure', () async {
      repository.fetchBusinessFailure = const ShopFailure.network();

      await cubit.load();

      expect(cubit.state.status, ShopLoadStatus.failure);
      expect(cubit.state.failure, const ShopFailure.network());
    });

    test('a failed refresh keeps the existing profile', () async {
      repository.business = buildBusinessProfile();
      await cubit.load();
      repository.fetchBusinessFailure = const ShopFailure.server();

      await cubit.load(refresh: true);

      expect(cubit.state.status, ShopLoadStatus.ready);
      expect(cubit.state.business, isNotNull);
      expect(cubit.state.failure, const ShopFailure.server());
    });

    test(
      'createBusiness stores the pending profile and forwards inputs',
      () async {
        await cubit.load();
        final input = _input();

        final ok = await cubit.createBusiness(
          input: input,
          serviceAreaIds: [baneshworShopArea.id, thamelShopArea.id],
          repairCategoryIds: [screenShopCategory.id],
        );

        expect(ok, isTrue);
        expect(cubit.state.business?.status, BusinessStatus.pending);
        expect(cubit.state.business?.name, 'Himalaya Phone Care');
        expect(cubit.state.isSaving, isFalse);
        expect(repository.createCalls, 1);
        expect(repository.lastCreatedInput?.areaId, baneshworShopArea.id);
        expect(repository.lastCreatedServiceAreaIds, [
          baneshworShopArea.id,
          thamelShopArea.id,
        ]);
        expect(repository.lastCreatedRepairCategoryIds, [
          screenShopCategory.id,
        ]);
      },
    );

    test(
      'createBusiness failure keeps onboarding and exposes failure',
      () async {
        await cubit.load();
        repository.createFailure = const ShopFailure.validation(
          fieldErrors: {'name': 'Name is required.'},
        );

        final ok = await cubit.createBusiness(
          input: _input(),
          serviceAreaIds: [baneshworShopArea.id],
          repairCategoryIds: [screenShopCategory.id],
        );

        expect(ok, isFalse);
        expect(cubit.state.business, isNull);
        expect(cubit.state.needsOnboarding, isTrue);
        expect(cubit.state.isSaving, isFalse);
        expect(cubit.state.failure, isA<ShopValidationFailure>());
      },
    );

    test(
      'updateBusiness saves profile, categories, then areas in order',
      () async {
        repository.business = buildBusinessProfile();
        await cubit.load();

        final ok = await cubit.updateBusiness(
          input: _input(name: 'Himalaya Mobile Hub'),
          serviceAreaIds: [baneshworShopArea.id, patanShopArea.id],
          repairCategoryIds: [batteryShopCategory.id],
        );

        expect(ok, isTrue);
        expect(cubit.state.business?.name, 'Himalaya Mobile Hub');
        expect(cubit.state.business?.serviceAreas.map((item) => item.id), [
          baneshworShopArea.id,
          patanShopArea.id,
        ]);
        expect(cubit.state.business?.repairCategories.map((item) => item.id), [
          batteryShopCategory.id,
        ]);
        expect(
          repository.callOrder,
          containsAllInOrder([
            'updateBusiness',
            'replaceCategories',
            'replaceServiceAreas',
          ]),
        );
        expect(cubit.state.isSaving, isFalse);
      },
    );

    test('failed update stops before categories and areas', () async {
      repository.business = buildBusinessProfile();
      await cubit.load();
      repository.updateFailure = const ShopFailure.conflict();

      final ok = await cubit.updateBusiness(
        input: _input(),
        serviceAreaIds: [baneshworShopArea.id],
        repairCategoryIds: [screenShopCategory.id],
      );

      expect(ok, isFalse);
      expect(repository.updateCalls, 1);
      expect(repository.replaceCategoriesCalls, 0);
      expect(repository.replaceServiceAreasCalls, 0);
      expect(cubit.state.failure, const ShopFailure.conflict());
      expect(cubit.state.isSaving, isFalse);
    });

    test('failed category replacement stops before areas', () async {
      repository.business = buildBusinessProfile();
      await cubit.load();
      repository.categoriesFailure = const ShopFailure.server();

      final ok = await cubit.updateBusiness(
        input: _input(),
        serviceAreaIds: [baneshworShopArea.id],
        repairCategoryIds: [screenShopCategory.id],
      );

      expect(ok, isFalse);
      expect(repository.updateCalls, 1);
      expect(repository.replaceCategoriesCalls, 1);
      expect(repository.replaceServiceAreasCalls, 0);
      expect(cubit.state.failure, const ShopFailure.server());
    });

    test('clear resets content and failures after sign-out', () async {
      repository.business = buildBusinessProfile();
      await cubit.load();

      cubit.clear();

      expect(cubit.state.status, ShopLoadStatus.initial);
      expect(cubit.state.business, isNull);
      expect(cubit.state.failure, isNull);
    });
  });

  group('ShopFormCubit', () {
    late FakeCatalogRepository catalog;
    late ShopFormCubit cubit;

    setUp(() {
      catalog = FakeCatalogRepository();
      cubit = ShopFormCubit(repository: catalog);
    });

    tearDown(() => cubit.close());

    test('load publishes categories, districts, and all areas', () async {
      await cubit.load();

      expect(cubit.state.status, ShopFormCatalogStatus.ready);
      expect(cubit.state.categories, hasLength(2));
      expect(cubit.state.districts, hasLength(2));
      expect(cubit.state.areas, hasLength(3));
      expect(catalog.categoryCalls, 1);
      expect(catalog.districtCalls, 1);
      expect(catalog.areaCalls, 2);
      expect(cubit.state.primaryAreaId, isNull);
      expect(cubit.state.serviceAreaIds, isEmpty);
      expect(cubit.state.repairCategoryIds, isEmpty);
    });

    test(
      'existing profile hydrates selections and primary inclusion',
      () async {
        final existing = buildBusinessProfile(
          location: const ShopLocation(
            id: shopLocationId,
            area: baneshworShopArea,
            isPrimary: true,
          ),
          serviceAreas: const [thamelShopArea],
          repairCategories: const [screenShopCategory],
        );

        await cubit.load(existing: existing);

        expect(cubit.state.primaryDistrictId, baneshworShopArea.districtId);
        expect(cubit.state.primaryAreaId, baneshworShopArea.id);
        expect(cubit.state.primaryArea?.name, 'New Baneshwor');
        expect(
          cubit.state.serviceAreaIds,
          containsAll([baneshworShopArea.id, thamelShopArea.id]),
        );
        expect(cubit.state.serviceAreaIds, hasLength(2));
        expect(cubit.state.isCategorySelected(screenShopCategory.id), isTrue);
        expect(cubit.state.isCategorySelected(batteryShopCategory.id), isFalse);
      },
    );

    test('primary area is auto-included and cannot be deselected', () async {
      await cubit.load();
      cubit.selectPrimaryDistrict(kathmanduDistrict.id);
      cubit.selectPrimaryArea(thamelArea.id);

      expect(cubit.state.primaryAreaId, thamelArea.id);
      expect(cubit.state.serviceAreaIds, [thamelArea.id]);

      cubit.toggleServiceArea(thamelArea.id);
      expect(cubit.state.serviceAreaIds, [thamelArea.id]);

      cubit.toggleServiceArea(baneshworArea.id);
      expect(cubit.state.serviceAreaIds, [thamelArea.id, baneshworArea.id]);
      cubit.toggleServiceArea(baneshworArea.id);
      expect(cubit.state.serviceAreaIds, [thamelArea.id]);
    });

    test(
      'changing primary district clears the area until chosen again',
      () async {
        await cubit.load();
        cubit.selectPrimaryDistrict(kathmanduDistrict.id);
        cubit.selectPrimaryArea(thamelArea.id);
        cubit.toggleServiceArea(baneshworArea.id);

        cubit.selectPrimaryDistrict(lalitpurDistrict.id);
        expect(cubit.state.primaryAreaId, isNull);
        expect(cubit.state.primaryAreas.map((area) => area.id), [patanArea.id]);

        cubit.selectPrimaryArea(thamelArea.id);
        expect(cubit.state.primaryAreaId, isNull);

        cubit.selectPrimaryArea(patanArea.id);
        expect(cubit.state.primaryAreaId, patanArea.id);
        expect(
          cubit.state.serviceAreaIds,
          containsAll([thamelArea.id, baneshworArea.id, patanArea.id]),
        );
      },
    );

    test('categories toggle independently', () async {
      await cubit.load();

      cubit.toggleCategory(screenRepair.id);
      expect(cubit.state.isCategorySelected(screenRepair.id), isTrue);
      expect(cubit.state.isCategorySelected(batteryRepair.id), isFalse);

      cubit.toggleCategory(batteryRepair.id);
      expect(cubit.state.repairCategoryIds, [
        screenRepair.id,
        batteryRepair.id,
      ]);

      cubit.toggleCategory(screenRepair.id);
      expect(cubit.state.repairCategoryIds, [batteryRepair.id]);
    });

    test('catalog failures are typed and retryable', () async {
      catalog.categoriesFailure = const CatalogFailure.network();

      await cubit.load();
      expect(cubit.state.status, ShopFormCatalogStatus.failure);
      expect(cubit.state.failure, const CatalogFailure.network());

      catalog.categoriesFailure = null;
      catalog.areasFailure = const CatalogFailure.server();
      await cubit.load();
      expect(cubit.state.status, ShopFormCatalogStatus.failure);
      expect(cubit.state.failure, const CatalogFailure.server());

      catalog.areasFailure = null;
      await cubit.load();
      expect(cubit.state.status, ShopFormCatalogStatus.ready);
    });
  });

  group('ShopInboxCubit', () {
    late FakeShopRepository repository;
    late ShopInboxCubit cubit;

    setUp(() {
      repository = FakeShopRepository(
        business: buildBusinessProfile(status: BusinessStatus.active),
        requests: [buildShopRequest()],
      );
      cubit = ShopInboxCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('load publishes eligible requests with the page size', () async {
      await cubit.load();

      expect(cubit.state.status, ShopInboxStatus.ready);
      expect(cubit.state.requests, hasLength(1));
      expect(cubit.state.isEmpty, isFalse);
      expect(cubit.state.isLimited, isFalse);
      expect(repository.lastInboxLimit, ShopInboxCubit.pageSize);
    });

    test('empty inbox is distinct from loading and failure', () async {
      final empty = FakeShopRepository();
      final emptyCubit = ShopInboxCubit(repository: empty);
      addTearDown(emptyCubit.close);

      await emptyCubit.load();

      expect(emptyCubit.state.status, ShopInboxStatus.ready);
      expect(emptyCubit.state.isEmpty, isTrue);
      expect(emptyCubit.state.failure, isNull);
    });

    test('limited inbox exposes total above loaded requests', () async {
      repository.inboxTotal = 80;

      await cubit.load();

      expect(cubit.state.total, 80);
      expect(cubit.state.isLimited, isTrue);
    });

    test('failed refresh keeps content and exposes failure', () async {
      await cubit.load();
      repository.inboxFailure = const ShopFailure.network();

      await cubit.refresh();

      expect(cubit.state.status, ShopInboxStatus.ready);
      expect(cubit.state.requests, hasLength(1));
      expect(cubit.state.failure, const ShopFailure.network());
    });

    test('forbidden inbox failure is typed for the locked state', () async {
      repository.inboxFailure = const ShopFailure.forbidden();

      await cubit.load();

      expect(cubit.state.status, ShopInboxStatus.failure);
      expect(cubit.state.failure, isA<ShopForbiddenFailure>());
    });
  });

  group('ShopRequestDetailCubit', () {
    late FakeShopRepository repository;
    late ShopRequestDetailCubit cubit;

    setUp(() {
      repository = FakeShopRepository(requests: [buildShopRequest()]);
      cubit = ShopRequestDetailCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('load publishes the privacy-safe request', () async {
      await cubit.load(shopRequestId);

      expect(cubit.state.status, ShopRequestDetailStatus.ready);
      expect(cubit.state.request?.id, shopRequestId);
      expect(cubit.state.request?.deviceLabel, 'Samsung Galaxy A15');
      expect(repository.lastRequestId, shopRequestId);
    });

    test('not found and failures are typed', () async {
      await cubit.load('missing');
      expect(cubit.state.status, ShopRequestDetailStatus.failure);
      expect(cubit.state.failure, isA<ShopNotFoundFailure>());

      repository.requestFailure = const ShopFailure.server();
      await cubit.load(shopRequestId);
      expect(cubit.state.status, ShopRequestDetailStatus.failure);
      expect(cubit.state.failure, const ShopFailure.server());
    });
  });
}
