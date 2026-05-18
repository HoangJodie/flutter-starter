import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final IProductUseCase productUseCase;

  ProductBloc({required this.productUseCase}) : super(ProductInitialState()) {
    on<FetchProductsEvent>(_onFetchProductsEvent);
  }

  Future<void> _onFetchProductsEvent(
    FetchProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoadingState());

    final Result<List<ProductEntity>, ApiError> result = await productUseCase
        .getProducts(name: event.name, priceUnit: event.priceUnit);

    if (result is Success<List<ProductEntity>, ApiError>) {
      final products = result.value;
      emit(ProductSuccessState(products: products));
    } else if (result is Failure<List<ProductEntity>, ApiError>) {
      emit(ProductFailureState(errorMessage: result.exception.errorCode));
    }
  }
}
