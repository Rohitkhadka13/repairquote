import 'package:dio/dio.dart';

import '../domain/quote_failure.dart';
import '../domain/quote_models.dart';
import '../domain/quote_repository.dart';
import 'quote_api_client.dart';
import 'quote_failure_mapper.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  QuoteRepositoryImpl({required QuoteApiClient client}) : _client = client;

  final QuoteApiClient _client;

  @override
  Future<QuotePage<CustomerQuote>> fetchRequestQuotes(
    String requestId, {
    int limit = 50,
    int offset = 0,
  }) {
    return _guard(
      () => _client.fetchRequestQuotes(requestId, limit: limit, offset: offset),
    );
  }

  @override
  Future<CustomerQuote> fetchCustomerQuote(String id) {
    return _guard(() => _client.fetchCustomerQuote(id));
  }

  @override
  Future<CustomerQuote> acceptQuote(String id, {required bool sharePhone}) {
    return _guard(() => _client.acceptQuote(id, sharePhone: sharePhone));
  }

  @override
  Future<CustomerQuote> declineQuote(String id, {String? reason}) {
    return _guard(() => _client.declineQuote(id, reason: reason));
  }

  @override
  Future<QuotePage<QuoteHistoryEntry>> fetchQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  }) {
    return _guard(
      () => _client.fetchQuoteHistory(id, limit: limit, offset: offset),
    );
  }

  @override
  Future<PublicBusinessProfile> fetchPublicBusiness(String id) {
    return _guard(() => _client.fetchPublicBusiness(id));
  }

  @override
  Future<ShopQuote> submitQuote({
    required String requestId,
    required QuoteCreateInput input,
  }) {
    return _guard(
      () => _client.submitQuote(requestId: requestId, input: input),
    );
  }

  @override
  Future<QuotePage<ShopQuote>> fetchShopQuotes({
    int limit = 50,
    int offset = 0,
  }) {
    return _guard(() => _client.fetchShopQuotes(limit: limit, offset: offset));
  }

  @override
  Future<ShopQuote> fetchShopQuote(String id) {
    return _guard(() => _client.fetchShopQuote(id));
  }

  @override
  Future<ShopQuote> withdrawShopQuote(String id) {
    return _guard(() => _client.withdrawShopQuote(id));
  }

  @override
  Future<ShopQuote> reviseShopQuote(
    String id, {
    required QuoteCreateInput input,
    required String reason,
  }) {
    return _guard(
      () => _client.reviseShopQuote(id, input: input, reason: reason),
    );
  }

  @override
  Future<QuotePage<QuoteHistoryEntry>> fetchShopQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  }) {
    return _guard(
      () => _client.fetchShopQuoteHistory(id, limit: limit, offset: offset),
    );
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw mapQuoteDioException(exception);
    } on FormatException {
      throw const QuoteFailure.server();
    }
  }
}
