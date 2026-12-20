import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../quotes/domain/quote_failure.dart';
import '../../../quotes/domain/quote_models.dart';
import '../../../quotes/domain/quote_repository.dart';
import '../../domain/shop_failure.dart';
import '../../domain/shop_repository.dart';
import 'shop_request_detail_state.dart';

class ShopRequestDetailCubit extends Cubit<ShopRequestDetailState> {
  ShopRequestDetailCubit({
    required ShopRepository repository,
    QuoteRepository? quoteRepository,
  }) : _repository = repository,
       _quoteRepository = quoteRepository,
       super(const ShopRequestDetailState());

  final ShopRepository _repository;
  final QuoteRepository? _quoteRepository;

  Future<void> load(String id) async {
    if (isClosed) {
      return;
    }
    emit(const ShopRequestDetailState());
    try {
      final request = await _repository.fetchRequest(id);
      if (isClosed) {
        return;
      }
      var quotes = const <ShopQuote>[];
      final quoteRepository = _quoteRepository;
      if (quoteRepository != null) {
        try {
          final page = await quoteRepository.fetchShopQuotes(limit: 50);
          quotes = page.items
              .where((quote) => quote.repairRequestId == id)
              .toList(growable: false);
        } on QuoteFailure {
          quotes = const <ShopQuote>[];
        } on Object {
          quotes = const <ShopQuote>[];
        }
      }
      if (isClosed) {
        return;
      }
      emit(
        ShopRequestDetailState(
          status: ShopRequestDetailStatus.ready,
          request: request,
          requestQuotes: quotes,
        ),
      );
    } on ShopFailure catch (failure) {
      if (!isClosed) {
        emit(
          ShopRequestDetailState(
            status: ShopRequestDetailStatus.failure,
            failure: failure,
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          const ShopRequestDetailState(
            status: ShopRequestDetailStatus.failure,
            failure: ShopFailure.unknown(),
          ),
        );
      }
    }
  }
}
