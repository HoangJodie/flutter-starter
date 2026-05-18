import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/mapper/products/review_mapper.dart';
import 'package:flutter_demo/domain/repositories/product_repository_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IProductRepository)
class ProductRepository implements IProductRepository {
  final IProductDataSource _productDataSource;
  final ProductMapper _mapper;
  final ReviewMapper _reviewMapper;

  ProductRepository({
    required IProductDataSource productDataSource,
    required ProductMapper mapper,
    required ReviewMapper reviewMapper,
  }) : _productDataSource = productDataSource,
       _mapper = mapper,
       _reviewMapper = reviewMapper;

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
        return Failure(
          ApiError(response.errorMessage ?? 'Failed to fetch products'),
        );
      }

      final entities =
          response.data.map((product) => _mapper.mapToEntity(product)).toList();
      return Success(entities);
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }

  @override
  Future<Result<ProductEntity, ApiError>> getProductById(int productId) async {
    try {
      final response = await _productDataSource.getProductById(productId);
      if (!response.status) {
        return Failure(
          ApiError(response.errorMessage ?? 'Failed to fetch product details'),
        );
      }

      return Success(_mapper.mapToEntity(response.data));
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }

  @override
  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(
    int productId,
  ) async {
    try {
      final response = await _productDataSource.getProductReviews(productId);
      if (!response.status) {
        return Failure(
          ApiError(response.errorMessage ?? 'Failed to fetch reviews'),
        );
      }

      final entities =
          response.data
              .map((review) => _reviewMapper.mapToEntity(review))
              .toList();
      return Success(entities);
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }
}
