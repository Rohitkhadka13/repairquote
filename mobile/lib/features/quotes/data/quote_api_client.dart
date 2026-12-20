import 'package:dio/dio.dart';

import '../domain/quote_models.dart';
import 'dto/quote_dtos.dart';

/// Thin HTTP client for customer and shop quote endpoints.
class QuoteApiClient {
  QuoteApiClient({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<QuotePage<CustomerQuote>> fetchRequestQuotes(
    String requestId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get<dynamic>(
      '/repair-requests/$requestId/quotes',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final data = _map(response);
    final dto = CustomerQuoteListDto.fromJson(data);
    return QuotePage<CustomerQuote>(
      items: dto.items.map((item) => item.toEntity()).toList(growable: false),
      total: dto.total,
      limit: dto.limit,
      offset: dto.offset,
    );
  }

  Future<CustomerQuote> fetchCustomerQuote(String id) async {
    final response = await _dio.get<dynamic>('/quotes/$id');
    return CustomerQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<CustomerQuote> acceptQuote(
    String id, {
    required bool sharePhone,
  }) async {
    final response = await _dio.post<dynamic>(
      '/quotes/$id/accept',
      data: {'share_phone': sharePhone},
    );
    return CustomerQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<CustomerQuote> declineQuote(String id, {String? reason}) async {
    final trimmed = reason?.trim();
    final response = await _dio.post<dynamic>(
      '/quotes/$id/decline',
      data: {if (trimmed != null && trimmed.isNotEmpty) 'reason': trimmed},
    );
    return CustomerQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<QuotePage<QuoteHistoryEntry>> fetchQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get<dynamic>(
      '/quotes/$id/history',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    return _historyPage(response);
  }

  Future<PublicBusinessProfile> fetchPublicBusiness(String id) async {
    final response = await _dio.get<dynamic>('/businesses/$id');
    return PublicBusinessProfileDto.fromJson(_map(response)).toEntity();
  }

  Future<ShopQuote> submitQuote({
    required String requestId,
    required QuoteCreateInput input,
  }) async {
    final response = await _dio.post<dynamic>(
      '/shop/repair-requests/$requestId/quotes',
      data: _createPayload(input),
    );
    return ShopQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<QuotePage<ShopQuote>> fetchShopQuotes({
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get<dynamic>(
      '/shop/quotes',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final dto = ShopQuoteListDto.fromJson(_map(response));
    return QuotePage<ShopQuote>(
      items: dto.items.map((item) => item.toEntity()).toList(growable: false),
      total: dto.total,
      limit: dto.limit,
      offset: dto.offset,
    );
  }

  Future<ShopQuote> fetchShopQuote(String id) async {
    final response = await _dio.get<dynamic>('/shop/quotes/$id');
    return ShopQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<ShopQuote> withdrawShopQuote(String id) async {
    final response = await _dio.post<dynamic>('/shop/quotes/$id/withdraw');
    return ShopQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<ShopQuote> reviseShopQuote(
    String id, {
    required QuoteCreateInput input,
    required String reason,
  }) async {
    final response = await _dio.post<dynamic>(
      '/shop/quotes/$id/revisions',
      data: {..._createPayload(input), 'reason': reason.trim()},
    );
    return ShopQuoteDto.fromJson(_map(response)).toEntity();
  }

  Future<QuotePage<QuoteHistoryEntry>> fetchShopQuoteHistory(
    String id, {
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get<dynamic>(
      '/shop/quotes/$id/history',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    return _historyPage(response);
  }

  Map<String, dynamic> _createPayload(QuoteCreateInput input) {
    return {
      'labour_cost_npr': input.labourCostNpr,
      'parts_cost_npr': input.partsCostNpr,
      'part_quality': input.partQuality.apiValue,
      'estimated_days_min': input.estimatedDaysMin,
      'estimated_days_max': input.estimatedDaysMax,
      'expires_in_days': input.expiresInDays,
      if (input.warrantyDays != null) 'warranty_days': input.warrantyDays,
      if (_nonEmpty(input.warrantyText) != null)
        'warranty_text': _nonEmpty(input.warrantyText),
      if (_nonEmpty(input.notes) != null) 'notes': _nonEmpty(input.notes),
      if (_nonEmpty(input.conditions) != null)
        'conditions': _nonEmpty(input.conditions),
    };
  }

  String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  QuotePage<QuoteHistoryEntry> _historyPage(Response<dynamic> response) {
    final dto = QuoteHistoryListDto.fromJson(_map(response));
    return QuotePage<QuoteHistoryEntry>(
      items: dto.items.map((item) => item.toEntity()).toList(growable: false),
      total: dto.total,
      limit: dto.limit,
      offset: dto.offset,
    );
  }

  Map<String, dynamic> _map(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Quote response is not an object.');
    }
    return Map<String, dynamic>.from(data);
  }
}
