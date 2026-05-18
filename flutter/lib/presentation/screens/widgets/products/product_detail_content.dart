import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_description_section.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_features_section.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_image.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_reviews_section.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_detail_title_section.dart';

class ProductDetailContent extends StatelessWidget {
  final ProductEntity product;
  final List<ReviewEntity> reviews;

  const ProductDetailContent({
    super.key,
    required this.product,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    final rating = calculateProductRating(reviews);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductDetailImage(imageSource: product.image),
            const SizedBox(height: 20),
            ProductDetailTitleSection(
              product: product,
              rating: rating,
              reviewCount: reviews.length,
            ),
            const SizedBox(height: 20),
            const ProductDetailFeaturesSection(),
            const SizedBox(height: 24),
            ProductDetailDescriptionSection(description: product.description),
            const SizedBox(height: 24),
            ProductDetailReviewsSection(reviews: reviews),
          ],
        ),
      ),
    );
  }
}

double calculateProductRating(List<ReviewEntity> reviews) {
  if (reviews.isEmpty) return 4.5;
  final total = reviews.fold<int>(0, (sum, item) => sum + item.rating);
  return total / reviews.length;
}
