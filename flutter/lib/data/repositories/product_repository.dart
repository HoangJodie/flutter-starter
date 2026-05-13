import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/repositories/product_repository_interface.dart';

class ProductRepository implements IProductRepository {
  final IProductDataSource _productDataSource;
  final ProductMapper _mapper;

  ProductRepository({
    required IProductDataSource productDataSource,
    ProductMapper? mapper,
  }) : _productDataSource = productDataSource,
       _mapper = mapper ?? ProductMapper();

  @override
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  }) async {
    try {
      final response = await _productDataSource.getProducts(
        name: name,
        priceUnit: priceUnit,
      );

      if (!response.status) {
        return Failure(ApiError(response.errorMessage ?? 'Failed to fetch products'));
      }

      final entities = response.data.map((product) => _mapper.mapToEntity(product)).toList();
      return Success(entities);
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }
}
