import 'quote_models.dart';

/// Customer quote comparison, acceptance, revision review, public shop
/// profile, and shop quote management operations.
abstract interface class QuoteRepository {
  Future<QuotePage<CustomerQuote>> fetchRequestQuotes(
    String requestId, {
    int limit = 50,
    int offset = 0,
  });

  Future<CustomerQuote> fetchCustomerQuote(String id);

  Future<CustomerQuote> acceptQuote(String id, {required bool sharePhone});

  Future<CustomerQuote> declineQuote(String id, {String? reason});

  /// Shared by customers and owning shops; the API scopes access by caller.
  Future<QuotePage<QuoteHistoryEntry>> fetchQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  });

  Future<PublicBusinessProfile> fetchPublicBusiness(String id);

  Future<ShopQuote> submitQuote({
    required String requestId,
    required QuoteCreateInput input,
  });

  Future<QuotePage<ShopQuote>> fetchShopQuotes({
    int limit = 50,
    int offset = 0,
  });

  Future<ShopQuote> fetchShopQuote(String id);

  Future<ShopQuote> withdrawShopQuote(String id);

  Future<ShopQuote> reviseShopQuote(
    String id, {
    required QuoteCreateInput input,
    required String reason,
  });

  Future<QuotePage<QuoteHistoryEntry>> fetchShopQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  });
}
