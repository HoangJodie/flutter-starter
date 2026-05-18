import 'package:flutter/material.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/repositories/product_repository.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/widgets/common/page_header.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_action_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_content.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_error_state.dart';

class ProductDetailPage extends StatefulWidget {
  final int productId;
  final IProductUseCase? productUseCase;

  const ProductDetailPage({
    super.key,
    required this.productId,
    this.productUseCase,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final IProductUseCase _productUseCase;
  late Future<_ProductDetailResult> _loadFuture;

  @override
  void initState() {
    super.initState();
    _productUseCase =
        widget.productUseCase ??
        ProductUseCase(
          repository: ProductRepository(
            productDataSource: ProductDataSource(),
            mapper: ProductMapper(),
          ),
        );
    _loadFuture = _loadDetail();
  }

  Future<_ProductDetailResult> _loadDetail() async {
    final productResult = await _productUseCase.getProductById(
      widget.productId,
    );
    if (productResult is Failure<ProductEntity, ApiError>) {
      throw Exception(productResult.exception.errorCode);
    }

    final reviewResult = await _productUseCase.getProductReviews(
      widget.productId,
    );
    final reviews =
        reviewResult is Success<List<ReviewEntity>, ApiError>
            ? reviewResult.value
            : <ReviewEntity>[];

    return _ProductDetailResult(
      product: (productResult as Success<ProductEntity, ApiError>).value,
      reviews: reviews,
    );
  }

  void _retryLoading() {
    setState(() {
      _loadFuture = _loadDetail();
    });
  }

  void _showCartMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: PageHeader(
        title: 'Product Details',
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textColor),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<_ProductDetailResult>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.cyan),
            );
          }

          if (snapshot.hasError) {
            return ProductDetailErrorState(
              message: snapshot.error.toString(),
              onRetry: _retryLoading,
            );
          }

          final detail = snapshot.data!;
          return Stack(
            children: [
              ProductDetailContent(
                product: detail.product,
                reviews: detail.reviews,
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ProductDetailActionBar(
                  onAddToCart: () => _showCartMessage('Added to cart'),
                  onBuyNow: () => _showCartMessage('Buy now tapped'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductDetailResult {
  final ProductEntity product;
  final List<ReviewEntity> reviews;

  _ProductDetailResult({required this.product, required this.reviews});
}
