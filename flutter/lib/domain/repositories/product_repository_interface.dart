import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';

abstract class IProductRepository {
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  });

  Future<Result<ProductEntity, ApiError>> getProductById(int productId);

  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(int productId);
}
