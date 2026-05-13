import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/repositories/product_repository_interface.dart';

abstract class IProductUseCase {
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  });
}

class ProductUseCase implements IProductUseCase {
  final IProductRepository _repository;

  ProductUseCase({required IProductRepository repository})
    : _repository = repository;

  @override
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  }) async {
    return await _repository.getProducts(
      name: name,
      priceUnit: priceUnit,
    );
  }
}
