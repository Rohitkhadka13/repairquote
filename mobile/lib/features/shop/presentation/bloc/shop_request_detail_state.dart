import 'package:freezed_annotation/freezed_annotation.dart';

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
    ShopFailure? failure,
  }) = _ShopRequestDetailState;

  bool get isLoading => status == ShopRequestDetailStatus.loading;
}
