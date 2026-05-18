import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/data/services/models/review_response.dart';

void main() {
  group('ReviewResponse', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = {
        'status': true,
        'data': [
          {
            'id': 1,
            'productId': 1,
            'userId': 100,
            'rating': 5,
            'message': 'Great product!',
          }
        ],
        'message': null,
      };

      // Act
      final response = ReviewResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.data.length, 1);
      expect(response.data[0].id, 1);
      expect(response.data[0].productId, 1);
      expect(response.data[0].userId, 100);
      expect(response.data[0].rating, 5);
      expect(response.data[0].message, 'Great product!');
      expect(response.errorMessage, isNull);
    });

    test('fromJson should handle error message', () {
      // Arrange
      final json = {
        'status': false,
        'data': [],
        'error': {'message': 'Error occurred'},
      };

      // Act
      final response = ReviewResponse.fromJson(json);

      // Assert
      expect(response.status, isFalse);
      expect(response.data, isEmpty);
      expect(response.errorMessage, '{message: Error occurred}');
    });

    test('fromJson should handle missing fields with defaults', () {
      // Arrange
      final json = {
        'status': true,
        'data': [
          {
            'id': null,
            'productId': null,
            'userId': null,
            'rating': null,
            'message': null,
          }
        ],
      };

      // Act
      final response = ReviewResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.data.length, 1);
      expect(response.data[0].id, 0);
      expect(response.data[0].productId, 0);
      expect(response.data[0].userId, 0);
      expect(response.data[0].rating, 0);
      expect(response.data[0].message, '');
    });
  });

  group('Review', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = {
        'id': 1,
        'productId': 1,
        'userId': 100,
        'rating': 5,
        'message': 'Great product!',
      };

      // Act
      final review = Review.fromJson(json);

      // Assert
      expect(review.id, 1);
      expect(review.productId, 1);
      expect(review.userId, 100);
      expect(review.rating, 5);
      expect(review.message, 'Great product!');
    });

    test('fromJson should handle null values with defaults', () {
      // Arrange
      final json = {
        'id': null,
        'productId': null,
        'userId': null,
        'rating': null,
        'message': null,
      };

      // Act
      final review = Review.fromJson(json);

      // Assert
      expect(review.id, 0);
      expect(review.productId, 0);
      expect(review.userId, 0);
      expect(review.rating, 0);
      expect(review.message, '');
    });
  });
}