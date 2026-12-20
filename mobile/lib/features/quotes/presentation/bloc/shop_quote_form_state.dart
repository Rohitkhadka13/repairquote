import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/quote_failure.dart';

part 'shop_quote_form_state.freezed.dart';

@freezed
abstract class ShopQuoteFormState with _$ShopQuoteFormState {
  const factory ShopQuoteFormState({
    @Default(false) bool isSaving,
    QuoteFailure? failure,
  }) = _ShopQuoteFormState;
}
