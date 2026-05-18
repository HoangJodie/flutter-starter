import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import '../../fixtures/test_data.dart';

void main() {
  group('ReviewEntity', () {
    group('constructor', () {
      test('should create ReviewEntity with all required parameters', () {
        // Act
        final review = TestData.createTestReviewEntity();

        // Assert
        expect(review.id, equals(TestData.testReviewId));
        expect(review.productId, equals(TestData.testReviewProductId));
        expect(review.userId, equals(TestData.testReviewUserId));
        expect(review.rating, equals(TestData.testReviewRating));
        expect(review.message, equals(TestData.testReviewMessage));
      });

      test('should allow custom values during construction', () {
        // Act
        final review = TestData.createTestReviewEntity(
          id: 5,
          productId: 2,
          userId: 200,
          rating: 3,
          message: 'Average product',
        );

        // Assert
        expect(review.id, equals(5));
        expect(review.productId, equals(2));
        expect(review.userId, equals(200));
        expect(review.rating, equals(3));
        expect(review.message, equals('Average product'));
      });
    });

    group('equality', () {
      test('should be equal when all properties are the same', () {
        // Arrange
        final review1 = TestData.createTestReviewEntity(id: 1);
        final review2 = TestData.createTestReviewEntity(id: 1);

        // Assert
        expect(review1, equals(review2));
      });

      test('should not be equal when id differs', () {
        // Arrange
        final review1 = TestData.createTestReviewEntity(id: 1);
        final review2 = TestData.createTestReviewEntity(id: 2);

        // Assert
        expect(review1, isNot(equals(review2)));
      });

      test('should not be equal when rating differs', () {
        // Arrange
        final review1 = TestData.createTestReviewEntity(rating: 5);
        final review2 = TestData.createTestReviewEntity(rating: 1);

        // Assert
        expect(review1, isNot(equals(review2)));
      });

      test('should not be equal when message differs', () {
        // Arrange
        final review1 = TestData.createTestReviewEntity(message: 'Good');
        final review2 = TestData.createTestReviewEntity(message: 'Bad');

        // Assert
        expect(review1, isNot(equals(review2)));
      });

      test('should have consistent hash codes for equal objects', () {
        // Arrange
        final review1 = TestData.createTestReviewEntity(id: 1);
        final review2 = TestData.createTestReviewEntity(id: 1);

        // Assert
        expect(review1.hashCode, equals(review2.hashCode));
      });
    });

    group('props', () {
      test('should include all properties in props list', () {
        // Arrange
        final review = TestData.createTestReviewEntity();

        // Act
        final props = review.props;

        // Assert
        expect(props.length, equals(5));
        expect(props[0], equals(review.id));
        expect(props[1], equals(review.productId));
        expect(props[2], equals(review.userId));
        expect(props[3], equals(review.rating));
        expect(props[4], equals(review.message));
      });
    });

    group('rating validation', () {
      test('should allow rating of 1', () {
        // Act
        final review = TestData.createTestReviewEntity(rating: 1);

        // Assert
        expect(review.rating, equals(1));
      });

      test('should allow rating of 5', () {
        // Act
        final review = TestData.createTestReviewEntity(rating: 5);

        // Assert
        expect(review.rating, equals(5));
      });

      test('should allow rating of 0', () {
        // Act - Note: This tests current behavior, not necessarily correct behavior
        final review = TestData.createTestReviewEntity(rating: 0);

        // Assert
        expect(review.rating, equals(0));
      });

      test('should allow negative rating', () {
        // Act - Note: This tests current behavior, not necessarily correct behavior
        final review = TestData.createTestReviewEntity(rating: -1);

        // Assert
        expect(review.rating, equals(-1));
      });
    });

    group('edge cases', () {
      test('should handle empty message', () {
        // Act
        final review = TestData.createTestReviewEntity(message: '');

        // Assert
        expect(review.message, isEmpty);
      });

      test('should handle very long message', () {
        // Arrange
        final longMessage = 'x' * 1000;

        // Act
        final review = TestData.createTestReviewEntity(message: longMessage);

        // Assert
        expect(review.message.length, equals(1000));
      });

      test('should handle large user and product ids', () {
        // Act
        final review = TestData.createTestReviewEntity(
          userId: 999999999,
          productId: 999999999,
        );

        // Assert
        expect(review.userId, equals(999999999));
        expect(review.productId, equals(999999999));
      });

      test('should be a const entity', () {
        // Act
        const review = ReviewEntity(
          id: 1,
          productId: 1,
          userId: 100,
          rating: 5,
          message: 'Great!',
        );

        // Assert
        expect(review.id, equals(1));
        expect(review.rating, equals(5));
      });
    });
  });
}
