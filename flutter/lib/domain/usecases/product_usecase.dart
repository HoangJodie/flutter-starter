import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/repositories/product_repository_interface.dart';
import 'package:injectable/injectable.dart';

abstract class IProductUseCase {
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  });

  Future<Result<ProductEntity, ApiError>> getProductById(int productId);

  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(int productId);
}

@Injectable(as: IProductUseCase)
class ProductUseCase implements IProductUseCase {
  final IProductRepository _repository;

  ProductUseCase({required IProductRepository repository})
    : _repository = repository;

  @override
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  }) async {
    return await _repository.getProducts(name: name, priceUnit: priceUnit);
  }

  @override
  Future<Result<ProductEntity, ApiError>> getProductById(int productId) async {
    return await _repository.getProductById(productId);
  }

  @override
  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(
    int productId,
  ) async {
    return await _repository.getProductReviews(productId);
  }
}
