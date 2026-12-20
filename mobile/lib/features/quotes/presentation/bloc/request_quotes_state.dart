import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';

part 'request_quotes_state.freezed.dart';

enum RequestQuotesStatus { initial, loading, ready, failure }

@freezed
abstract class RequestQuotesState with _$RequestQuotesState {
  const RequestQuotesState._();

  const factory RequestQuotesState({
    @Default(RequestQuotesStatus.initial) RequestQuotesStatus status,
    @Default(<CustomerQuote>[]) List<CustomerQuote> quotes,
    @Default(QuoteSort.newest) QuoteSort sort,
    QuoteFailure? failure,
  }) = _RequestQuotesState;

  bool get isLoading =>
      status == RequestQuotesStatus.loading ||
      status == RequestQuotesStatus.initial;

  bool get isEmpty =>
      status == RequestQuotesStatus.ready && quotes.isEmpty && failure == null;

  /// Quotes ordered by the selected comparison strategy without mutating
  /// the server order stored in [quotes].
  List<CustomerQuote> get sortedQuotes {
    final list = [...quotes];
    int newestFirst(CustomerQuote a, CustomerQuote b) {
      final byDate = b.createdAt.compareTo(a.createdAt);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    }

    int byTotal(CustomerQuote a, CustomerQuote b) {
      final byPrice = a.totalCostNpr.compareTo(b.totalCostNpr);
      return byPrice != 0 ? byPrice : newestFirst(a, b);
    }

    int bySpeed(CustomerQuote a, CustomerQuote b) {
      final byMax = a.estimatedDaysMax.compareTo(b.estimatedDaysMax);
      if (byMax != 0) {
        return byMax;
      }
      final byMin = a.estimatedDaysMin.compareTo(b.estimatedDaysMin);
      return byMin != 0 ? byMin : byTotal(a, b);
    }

    int byExpiry(CustomerQuote a, CustomerQuote b) {
      final byDate = a.expiresAt.compareTo(b.expiresAt);
      return byDate != 0 ? byDate : byTotal(a, b);
    }

    switch (sort) {
      case QuoteSort.newest:
        list.sort(newestFirst);
      case QuoteSort.lowestTotal:
        list.sort(byTotal);
      case QuoteSort.fastest:
        list.sort(bySpeed);
      case QuoteSort.soonestExpiry:
        list.sort(byExpiry);
    }
    return List<CustomerQuote>.unmodifiable(list);
  }

  CustomerQuote? get acceptedQuote {
    for (final quote in quotes) {
      if (quote.isAccepted) {
        return quote;
      }
    }
    return null;
  }

  bool get hasPendingRevision => quotes.any((quote) => quote.isPendingRevision);
}
