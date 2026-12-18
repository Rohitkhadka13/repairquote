import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';

part 'shop_inbox_state.freezed.dart';

enum ShopInboxStatus { initial, loading, ready, failure }

@freezed
abstract class ShopInboxState with _$ShopInboxState {
  const ShopInboxState._();

  const factory ShopInboxState({
    @Default(ShopInboxStatus.initial) ShopInboxStatus status,
    @Default(<ShopRequest>[]) List<ShopRequest> requests,
    @Default(0) int total,
    ShopFailure? failure,
  }) = _ShopInboxState;

  bool get isLoading =>
      status == ShopInboxStatus.loading || status == ShopInboxStatus.initial;

  bool get isEmpty =>
      status == ShopInboxStatus.ready && requests.isEmpty && failure == null;

  bool get isLimited => total > requests.length;
}
