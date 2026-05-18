import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_action_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_content.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_description_section.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_error_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_features_section.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_image.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_reviews_section.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_title_section.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/test_data.dart';

void main() {
  const transparentPixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';
  const base64Image = 'data:image/png;base64,$transparentPixel';

  Widget buildWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('calculateProductRating', () {
    test('returns fallback rating when reviews are empty', () {
      expect(calculateProductRating(const []), 4.5);
    });

    test('returns average rating from reviews', () {
      final reviews = [
        TestData.createTestReviewEntity(rating: 4),
        TestData.createTestReviewEntity(id: 2, rating: 2),
      ];

      expect(calculateProductRating(reviews), 3);
    });
  });

  group('ProductDetailTitleSection', () {
    testWidgets('renders product title, rating, reviews, and price', (
      tester,
    ) async {
      final product = TestData.createTestProductEntity();

      await tester.pumpWidget(
        buildWidget(
          ProductDetailTitleSection(
            product: product,
            rating: 4.25,
            reviewCount: 2,
          ),
        ),
      );

      expect(find.text('NEW ARRIVAL'), findsOneWidget);
      expect(find.text(product.name), findsOneWidget);
      expect(find.text('4.3'), findsOneWidget);
      expect(find.text('(2 reviews)'), findsOneWidget);
      expect(find.text('\$99.99'), findsOneWidget);
      expect(find.text(product.priceUnit), findsOneWidget);
    });
  });

  group('ProductDetailFeaturesSection', () {
    testWidgets('renders all feature tiles', (tester) async {
      await tester.pumpWidget(
        buildWidget(const ProductDetailFeaturesSection()),
      );

      expect(find.text('Battery'), findsOneWidget);
      expect(find.text('48 Hours'), findsOneWidget);
      expect(find.text('Sync'), findsOneWidget);
      expect(find.text('Bluetooth 5.2'), findsOneWidget);
      expect(find.text('Water'), findsOneWidget);
      expect(find.text('5ATM Resist'), findsOneWidget);
      expect(find.text('Warranty'), findsOneWidget);
      expect(find.text('12 Months'), findsOneWidget);
    });
  });

  group('ProductDetailDescriptionSection', () {
    testWidgets('does not show read more for short description', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget(
          const ProductDetailDescriptionSection(description: 'Short detail'),
        ),
      );

      expect(find.text('Product Description'), findsOneWidget);
      expect(find.text('Short detail'), findsOneWidget);
      expect(find.text('Read more...'), findsNothing);
    });

    testWidgets('expands and collapses long description', (tester) async {
      final description = List.filled(25, 'description').join(' ');

      await tester.pumpWidget(
        buildWidget(ProductDetailDescriptionSection(description: description)),
      );

      expect(find.text('Read more...'), findsOneWidget);

      await tester.tap(find.text('Read more...'));
      await tester.pump();

      expect(find.text(description), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);

      await tester.tap(find.text('Show less'));
      await tester.pump();

      expect(find.text('Read more...'), findsOneWidget);
    });
  });

  group('ProductDetailReviewsSection', () {
    testWidgets('renders empty review state', (tester) async {
      await tester.pumpWidget(
        buildWidget(const ProductDetailReviewsSection(reviews: [])),
      );

      expect(find.text('User Reviews'), findsOneWidget);
      expect(find.text('See All'), findsOneWidget);
      expect(
        find.text('No reviews yet. Be the first to share your experience.'),
        findsOneWidget,
      );
    });

    testWidgets('renders first two reviews and star icons', (tester) async {
      final reviews = [
        TestData.createTestReviewEntity(userId: 10, message: 'Excellent'),
        TestData.createTestReviewEntity(id: 2, userId: 11, message: 'Good'),
        TestData.createTestReviewEntity(id: 3, userId: 12, message: 'Hidden'),
      ];

      await tester.pumpWidget(
        buildWidget(ProductDetailReviewsSection(reviews: reviews)),
      );

      expect(find.text('User 10'), findsOneWidget);
      expect(find.text('Excellent'), findsOneWidget);
      expect(find.text('User 11'), findsOneWidget);
      expect(find.text('Good'), findsOneWidget);
      expect(find.text('Hidden'), findsNothing);
      expect(find.byIcon(Icons.star), findsWidgets);
    });
  });

  group('ProductDetailActionBar', () {
    testWidgets('calls action callbacks', (tester) async {
      var addToCart = false;
      var buyNow = false;

      await tester.pumpWidget(
        buildWidget(
          ProductDetailActionBar(
            onAddToCart: () => addToCart = true,
            onBuyNow: () => buyNow = true,
          ),
        ),
      );

      await tester.tap(find.text('Add to Cart'));
      await tester.tap(find.text('Buy Now'));

      expect(addToCart, isTrue);
      expect(buyNow, isTrue);
    });
  });

  group('ProductDetailErrorState', () {
    testWidgets('renders error and calls retry', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        buildWidget(
          ProductDetailErrorState(
            message: 'network failed',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Unable to load product details.'), findsOneWidget);
      expect(find.text('network failed'), findsOneWidget);

      await tester.tap(find.text('Retry'));

      expect(retried, isTrue);
    });
  });

  group('ProductDetailImage', () {
    testWidgets('renders base64 memory image', (tester) async {
      await tester.pumpWidget(
        buildWidget(const ProductDetailImage(imageSource: base64Image)),
      );

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('renders loading placeholder for network image', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget(
          const ProductDetailImage(
            imageSource: 'https://example.com/product.png',
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('ProductDetailContent', () {
    testWidgets('renders composed product detail content', (tester) async {
      final product = TestData.createTestProductEntity(
        image: base64Image,
        description: List.filled(20, 'description').join(' '),
      );
      final reviews = [
        TestData.createTestReviewEntity(rating: 4, message: 'Nice'),
        TestData.createTestReviewEntity(id: 2, rating: 2, message: 'Okay'),
      ];

      await tester.pumpWidget(
        buildWidget(ProductDetailContent(product: product, reviews: reviews)),
      );

      expect(find.text(product.name), findsOneWidget);
      expect(find.text('3.0'), findsOneWidget);
      expect(find.text('(2 reviews)'), findsOneWidget);
      expect(find.text('Key Features'), findsOneWidget);
      expect(find.text('Product Description'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -700),
      );
      await tester.pump();

      expect(find.text('Nice'), findsOneWidget);
      expect(find.text('Okay'), findsOneWidget);
    });
  });
}
