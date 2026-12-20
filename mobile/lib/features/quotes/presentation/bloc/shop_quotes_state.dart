import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';

part 'shop_quotes_state.freezed.dart';

enum ShopQuotesStatus { initial, loading, ready, failure }

@freezed
abstract class ShopQuotesState with _$ShopQuotesState {
  const ShopQuotesState._();

  const factory ShopQuotesState({
    @Default(ShopQuotesStatus.initial) ShopQuotesStatus status,
    @Default(<ShopQuote>[]) List<ShopQuote> quotes,
    @Default(0) int total,
    QuoteFailure? failure,
  }) = _ShopQuotesState;

  bool get isLoading =>
      status == ShopQuotesStatus.loading || status == ShopQuotesStatus.initial;

  bool get isEmpty =>
      status == ShopQuotesStatus.ready && quotes.isEmpty && failure == null;

  bool get isLimited => total > quotes.length;
}
