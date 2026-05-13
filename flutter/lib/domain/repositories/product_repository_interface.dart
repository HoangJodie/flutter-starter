import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';

abstract class IProductRepository {
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  });
}
