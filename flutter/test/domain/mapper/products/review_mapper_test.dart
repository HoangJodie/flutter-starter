import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/domain/mapper/products/review_mapper.dart';
import '../../../fixtures/test_data.dart';
import 'package:flutter_demo/data/services/models/review_response.dart';

void main() {
  group('ReviewMapper', () {
    late ReviewMapper mapper;

    setUp(() {
      mapper = ReviewMapper();
    });

    test('should map Review to ReviewEntity correctly', () {
      // Arrange
      final review = TestData.createTestReview();

      // Act
      final entity = mapper.mapToEntity(review);

      // Assert
      expect(entity.id, equals(review.id));
      expect(entity.productId, equals(review.productId));
      expect(entity.userId, equals(review.userId));
      expect(entity.rating, equals(review.rating));
      expect(entity.message, equals(review.message));
    });

    test('should handle empty Review fields', () {
      // Arrange
      final review = Review(
        id: 0,
        productId: 0,
        userId: 0,
        rating: 0,
        message: '',
      );

      // Act
      final entity = mapper.mapToEntity(review);

      // Assert
      expect(entity.id, equals(0));
      expect(entity.productId, equals(0));
      expect(entity.userId, equals(0));
      expect(entity.rating, equals(0));
      expect(entity.message, equals(''));
    });
  });
}