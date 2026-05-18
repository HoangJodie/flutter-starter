import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/test_data.dart';

void main() {
  const transparentPixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';

  Widget buildWidget({
    VoidCallback? onTap,
    VoidCallback? onAddToCart,
    ValueChanged<bool>? onFavoriteChanged,
    String image = 'data:image/png;base64,$transparentPixel',
  }) {
    final product = TestData.createTestProductEntity(image: image);

    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 220,
          height: 320,
          child: ProductCard(
            product: product,
            onTap: onTap,
            onAddToCart: onAddToCart,
            onFavoriteChanged: onFavoriteChanged,
          ),
        ),
      ),
    );
  }

  group('ProductCard', () {
    testWidgets('renders product name, description, price, and unit', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget());

      expect(find.text(TestData.testProductName), findsOneWidget);
      expect(find.text(TestData.testProductDescription), findsOneWidget);
      expect(find.text('\$99.99'), findsOneWidget);
      expect(find.text(TestData.testProductPriceUnit), findsOneWidget);
    });

    testWidgets('calls onTap when card is tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(buildWidget(onTap: () => tapped = true));
      await tester.tap(find.byType(ProductCard));

      expect(tapped, isTrue);
    });

    testWidgets('calls onAddToCart when add button is tapped', (tester) async {
      var added = false;

      await tester.pumpWidget(buildWidget(onAddToCart: () => added = true));
      await tester.tap(find.byIcon(Icons.add));

      expect(added, isTrue);
    });

    testWidgets('toggles favorite icon and reports favorite changes', (
      tester,
    ) async {
      final changes = <bool>[];

      await tester.pumpWidget(
        buildWidget(onFavoriteChanged: changes.add),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(changes, equals([true]));

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pump();

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(changes, equals([true, false]));
    });

    testWidgets('shows fallback icon for malformed base64 image', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget(image: 'data:image/png;base64,???'));

      expect(find.byIcon(Icons.image_not_supported), findsOneWidget);
    });

    testWidgets('builds a memory image for valid base64 image', (tester) async {
      await tester.pumpWidget(buildWidget());

      expect(find.byType(Image), findsOneWidget);
      expect(
        base64Decode(transparentPixel),
        isNotEmpty,
      );
    });
  });
}
