import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/data_state.dart';
import '../../../core/error/app_exception.dart';
import '../../menu/domain/brand.dart';
import '../domain/product.dart';

final class ProductsRequested {
  const ProductsRequested(this.brand);

  final Brand brand;
}

class ProductsBloc extends Bloc<ProductsRequested, DataState<List<Product>>> {
  ProductsBloc(this._products) : super(const DataState.initial()) {
    // Only the answer for the brand that was tapped last counts.
    on<ProductsRequested>(_onRequested, transformer: restartable());
  }

  final ProductsRepository _products;

  Future<void> _onRequested(
    ProductsRequested event,
    Emitter<DataState<List<Product>>> emit,
  ) async {
    emit(const DataState.loading());
    try {
      emit(DataState.success(await _products.byBrand(event.brand)));
    } on Object catch (error, stackTrace) {
      if (error is! AppException) addError(error, stackTrace);
      emit(DataState.failure(AppException.messageFor(error)));
    }
  }
}
