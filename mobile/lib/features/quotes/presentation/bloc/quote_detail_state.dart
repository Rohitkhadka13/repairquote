import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';

part 'quote_detail_state.freezed.dart';

enum QuoteDetailStatus { loading, ready, failure }

@freezed
abstract class QuoteDetailState with _$QuoteDetailState {
  const QuoteDetailState._();

  const factory QuoteDetailState({
    @Default(QuoteDetailStatus.loading) QuoteDetailStatus status,
    CustomerQuote? quote,
    @Default(<QuoteHistoryEntry>[]) List<QuoteHistoryEntry> history,
    PublicBusinessProfile? business,
    QuoteFailure? failure,
    QuoteFailure? actionFailure,
    @Default(false) bool isAccepting,
    @Default(false) bool isDeclining,
  }) = _QuoteDetailState;

  bool get isLoading => status == QuoteDetailStatus.loading;

  bool get isBusy => isAccepting || isDeclining;
}
