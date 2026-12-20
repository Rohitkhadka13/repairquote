import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../quotes/domain/quote_models.dart';
import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';

part 'shop_request_detail_state.freezed.dart';

enum ShopRequestDetailStatus { loading, ready, failure }

@freezed
abstract class ShopRequestDetailState with _$ShopRequestDetailState {
  const ShopRequestDetailState._();

  const factory ShopRequestDetailState({
    @Default(ShopRequestDetailStatus.loading) ShopRequestDetailStatus status,
    ShopRequest? request,
    @Default(<ShopQuote>[]) List<ShopQuote> requestQuotes,
    ShopFailure? failure,
  }) = _ShopRequestDetailState;

  bool get isLoading => status == ShopRequestDetailStatus.loading;

  /// The shop's open estimate for this request, preferring a submitted one
  /// (for example a pending revision) over an older accepted estimate.
  ShopQuote? get currentQuote {
    for (final quote in requestQuotes) {
      if (quote.status == QuoteStatus.submitted) {
        return quote;
      }
    }
    for (final quote in requestQuotes) {
      if (quote.status == QuoteStatus.accepted) {
        return quote;
      }
    }
    return null;
  }
}
