import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/domain/mapper/products/review_mapper.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import '../../fixtures/test_data.dart';

void main() {
  group('ReviewMapper', () {
    late ReviewMapper mapper;

    setUp(() {
      mapper = ReviewMapper();
    });

    group('mapToEntity', () {
      test('should map Review to ReviewEntity with correct values', () {
        // Arrange
        final review = TestData.createTestReview(
          id: 1,
          productId: 5,
          userId: 100,
          rating: 5,
          message: 'Excellent product!',
        );

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result.id, equals(1));
        expect(result.productId, equals(5));
        expect(result.userId, equals(100));
        expect(result.rating, equals(5));
        expect(result.message, equals('Excellent product!'));
      });

      test('should map Review with different values correctly', () {
        // Arrange
        final review = TestData.createTestReview(
          id: 10,
          productId: 20,
          userId: 200,
          rating: 2,
          message: 'Not as expected',
        );

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result.id, equals(10));
        expect(result.productId, equals(20));
        expect(result.userId, equals(200));
        expect(result.rating, equals(2));
        expect(result.message, equals('Not as expected'));
      });

      test('should preserve empty message', () {
        // Arrange
        final review = TestData.createTestReview(message: '');

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result.message, isEmpty);
      });

      test('should handle zero ids correctly', () {
        // Arrange
        final review = TestData.createTestReview(
          id: 0,
          productId: 0,
          userId: 0,
        );

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result.id, equals(0));
        expect(result.productId, equals(0));
        expect(result.userId, equals(0));
      });

      test('should handle large numbers correctly', () {
        // Arrange
        final review = TestData.createTestReview(
          id: 999999,
          productId: 999999,
          userId: 999999,
          rating: 10,
        );

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result.id, equals(999999));
        expect(result.productId, equals(999999));
        expect(result.userId, equals(999999));
        expect(result.rating, equals(10));
      });

      test('should map Review with all rating values', () {
        // Arrange
        for (int rating = 0; rating <= 5; rating++) {
          final review = TestData.createTestReview(rating: rating);

          // Act
          final result = mapper.mapToEntity(review);

          // Assert
          expect(result.rating, equals(rating));
        }
      });

      test('should map Review with special characters in message', () {
        // Arrange
        final review = TestData.createTestReview(
          message: 'Great! "Really good" product & <awesome>',
        );

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(
          result.message,
          equals('Great! "Really good" product & <awesome>'),
        );
      });

      test('should map Review with very long message', () {
        // Arrange
        final longMessage = 'x' * 500;
        final review = TestData.createTestReview(message: longMessage);

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result.message.length, equals(500));
        expect(result.message, equals(longMessage));
      });

      test('should create ReviewEntity of correct type', () {
        // Arrange
        final review = TestData.createTestReview();

        // Act
        final result = mapper.mapToEntity(review);

        // Assert
        expect(result, isA<ReviewEntity>());
      });

      test('should maintain data integrity across mapping', () {
        // Arrange
        final review = TestData.createTestReview(
          id: 42,
          productId: 100,
          userId: 999,
          rating: 4,
          message: 'Pretty good',
        );

        // Act
        final result = mapper.mapToEntity(review);

        // Assert - All values should be preserved exactly
        expect(result.id, equals(review.id));
        expect(result.productId, equals(review.productId));
        expect(result.userId, equals(review.userId));
        expect(result.rating, equals(review.rating));
        expect(result.message, equals(review.message));
      });
    });

    group('mapToEntity - consistency', () {
      test('should produce same result for same input', () {
        // Arrange
        final review = TestData.createTestReview();

        // Act
        final result1 = mapper.mapToEntity(review);
        final result2 = mapper.mapToEntity(review);

        // Assert
        expect(result1, equals(result2));
      });

      test('should be idempotent for multiple calls', () {
        // Arrange
        final review = TestData.createTestReview();
        final results = <ReviewEntity>[];

        // Act
        for (int i = 0; i < 5; i++) {
          results.add(mapper.mapToEntity(review));
        }

        // Assert
        for (int i = 1; i < results.length; i++) {
          expect(results[i], equals(results[0]));
        }
      });
    });
  });
}
