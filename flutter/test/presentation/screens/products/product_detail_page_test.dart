import 'package:flutter/material.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/presentation/screens/products/product_detail_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/test_data.dart';

class FakeProductDetailUseCase implements IProductUseCase {
  Result<ProductEntity, ApiError> productResult;
  Result<List<ReviewEntity>, ApiError> reviewsResult;
  int detailCalls = 0;

  FakeProductDetailUseCase({
    required this.productResult,
    required this.reviewsResult,
  });

  @override
  Future<Result<ProductEntity, ApiError>> getProductById(int productId) async {
    detailCalls++;
    return productResult;
  }

  @override
  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(
    int productId,
  ) async {
    return reviewsResult;
  }

  @override
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  }) async {
    return const Success([]);
  }
}

void main() {
  const transparentPixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';
  const base64Image = 'data:image/png;base64,$transparentPixel';

  Widget buildWidget(FakeProductDetailUseCase useCase) {
    return MaterialApp(
      home: ProductDetailPage(productId: 1, productUseCase: useCase),
    );
  }

  group('ProductDetailPage', () {
    testWidgets('renders loaded product detail and add to cart snackbar', (
      tester,
    ) async {
      final useCase = FakeProductDetailUseCase(
        productResult: Success(
          TestData.createTestProductEntity(image: base64Image),
        ),
        reviewsResult: Success([TestData.createTestReviewEntity()]),
      );

      await tester.pumpWidget(buildWidget(useCase));
      await tester.pump();

      expect(find.text('Product Details'), findsOneWidget);
      expect(find.text(TestData.testProductName), findsOneWidget);
      expect(find.text('Add to Cart'), findsOneWidget);

      await tester.tap(find.text('Add to Cart'));
      await tester.pump();

      expect(find.text('Added to cart'), findsOneWidget);
    });

    testWidgets('renders empty reviews when review request fails', (
      tester,
    ) async {
      final useCase = FakeProductDetailUseCase(
        productResult: Success(
          TestData.createTestProductEntity(image: base64Image),
        ),
        reviewsResult: Failure(ApiError('reviews failed')),
      );

      await tester.pumpWidget(buildWidget(useCase));
      await tester.pump();

      expect(
        find.text('No reviews yet. Be the first to share your experience.'),
        findsOneWidget,
      );
    });

    testWidgets('back button calls maybePop without crashing', (tester) async {
      final useCase = FakeProductDetailUseCase(
        productResult: Success(
          TestData.createTestProductEntity(image: base64Image),
        ),
        reviewsResult: const Success([]),
      );

      await tester.pumpWidget(buildWidget(useCase));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();

      expect(find.text('Product Details'), findsOneWidget);
    });
  });
}
