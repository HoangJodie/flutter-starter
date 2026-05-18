import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/data/services/models/product_response.dart';
import '../../../fixtures/test_data.dart';

void main() {
  group('ProductResponse', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = {
        'status': true,
        'data': [
          {
            'id': 1,
            'name': 'Test Product',
            'description': 'A test product',
            'image': 'https://example.com/image.jpg',
            'price': 99.99,
            'priceUnit': 'USD',
          }
        ],
        'message': null,
      };

      // Act
      final response = ProductResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.data.length, 1);
      expect(response.data[0].id, 1);
      expect(response.data[0].name, 'Test Product');
      expect(response.data[0].description, 'A test product');
      expect(response.data[0].image, 'https://example.com/image.jpg');
      expect(response.data[0].price, 99.99);
      expect(response.data[0].priceUnit, 'USD');
      expect(response.errorMessage, isNull);
    });

    test('fromJson should handle error message', () {
      // Arrange
      final json = {
        'status': false,
        'data': [],
        'error': {'message': 'Something went wrong'},
      };

      // Act
      final response = ProductResponse.fromJson(json);

      // Assert
      expect(response.status, isFalse);
      expect(response.data, isEmpty);
      expect(response.errorMessage, '{message: Something went wrong}');
    });

    test('fromJson should handle missing fields with defaults', () {
      // Arrange
      final json = {
        'status': true,
        'data': [
          {
            'id': null,
            'name': null,
            'description': null,
            'image': null,
            'price': null,
            'priceUnit': null,
          }
        ],
      };

      // Act
      final response = ProductResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.data.length, 1);
      expect(response.data[0].id, 0);
      expect(response.data[0].name, '');
      expect(response.data[0].description, '');
      expect(response.data[0].image, '');
      expect(response.data[0].price, 0.0);
      expect(response.data[0].priceUnit, 'dollar');
    });
  });

  group('Product', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = {
        'id': 1,
        'name': 'Test Product',
        'description': 'A test product',
        'image': 'https://example.com/image.jpg',
        'price': 99.99,
        'priceUnit': 'USD',
      };

      // Act
      final product = Product.fromJson(json);

      // Assert
      expect(product.id, 1);
      expect(product.name, 'Test Product');
      expect(product.description, 'A test product');
      expect(product.image, 'https://example.com/image.jpg');
      expect(product.price, 99.99);
      expect(product.priceUnit, 'USD');
    });

    test('fromJson should handle null values with defaults', () {
      // Arrange
      final json = {
        'id': null,
        'name': null,
        'description': null,
        'image': null,
        'price': null,
        'priceUnit': null,
      };

      // Act
      final product = Product.fromJson(json);

      // Assert
      expect(product.id, 0);
      expect(product.name, '');
      expect(product.description, '');
      expect(product.image, '');
      expect(product.price, 0.0);
      expect(product.priceUnit, 'dollar');
    });

    test('toJson should serialize product fields', () {
      final product = Product(
        id: 1,
        name: 'Watch',
        description: 'Smart watch',
        image: 'image',
        price: 10,
        priceUnit: 'USD',
      );

      expect(product.toJson(), {
        'id': 1,
        'name': 'Watch',
        'description': 'Smart watch',
        'image': 'image',
        'price': 10.0,
        'priceUnit': 'USD',
      });
    });
  });
}
