import 'dart:typed_data';

import 'shop_models.dart';

/// Authenticated shop profile and eligible-request operations.
abstract interface class ShopRepository {
  /// Loads the signed-in user's owned business.
  ///
  /// Returns `null` when the user has not set up a shop yet (the API returns
  /// `404` for that expected state).
  Future<BusinessProfile?> fetchBusiness();

  Future<BusinessProfile> createBusiness({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  });

  Future<BusinessProfile> updateBusiness({required ShopBusinessInput input});

  Future<BusinessProfile> replaceRepairCategories(List<String> categoryIds);

  Future<BusinessProfile> replaceServiceAreas(List<String> areaIds);

  Future<ShopRequestPage> fetchInbox({int limit = 50, int offset = 0});

  Future<ShopRequest> fetchRequest(String id);

  /// Loads a private request photo through the authenticated API.
  Future<Uint8List> loadImage(String url);
}
