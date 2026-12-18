import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';

part 'shop_state.freezed.dart';

enum ShopLoadStatus { initial, loading, ready, failure }

@freezed
abstract class ShopState with _$ShopState {
  const ShopState._();

  const factory ShopState({
    @Default(ShopLoadStatus.initial) ShopLoadStatus status,
    BusinessProfile? business,
    @Default(false) bool isSaving,
    ShopFailure? failure,
  }) = _ShopState;

  bool get isInitial => status == ShopLoadStatus.initial;

  bool get isLoading => status == ShopLoadStatus.loading;

  /// Loaded successfully, but the signed-in user has not created a shop yet.
  bool get needsOnboarding =>
      status == ShopLoadStatus.ready && business == null;

  bool get hasBusiness => business != null;
}
