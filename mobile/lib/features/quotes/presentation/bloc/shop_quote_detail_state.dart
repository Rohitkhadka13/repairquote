import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';

part 'shop_quote_detail_state.freezed.dart';

enum ShopQuoteDetailStatus { loading, ready, failure }

@freezed
abstract class ShopQuoteDetailState with _$ShopQuoteDetailState {
  const ShopQuoteDetailState._();

  const factory ShopQuoteDetailState({
    @Default(ShopQuoteDetailStatus.loading) ShopQuoteDetailStatus status,
    ShopQuote? quote,
    @Default(<QuoteHistoryEntry>[]) List<QuoteHistoryEntry> history,
    QuoteFailure? failure,
    QuoteFailure? actionFailure,
    @Default(false) bool isWithdrawing,
  }) = _ShopQuoteDetailState;

  bool get isLoading => status == ShopQuoteDetailStatus.loading;
}
