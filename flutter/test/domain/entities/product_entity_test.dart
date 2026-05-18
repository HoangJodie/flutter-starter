import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import '../../fixtures/test_data.dart';

void main() {
  group('ProductEntity', () {
    group('constructor', () {
      test('should create ProductEntity with all required parameters', () {
        // Act
        final product = TestData.createTestProductEntity();

        // Assert
        expect(product.id, equals(TestData.testProductId));
        expect(product.name, equals(TestData.testProductName));
        expect(product.description, equals(TestData.testProductDescription));
        expect(product.image, equals(TestData.testProductImage));
        expect(product.price, equals(TestData.testProductPrice));
        expect(product.priceUnit, equals(TestData.testProductPriceUnit));
      });

      test('should allow custom values during construction', () {
        // Act
        final product = TestData.createTestProductEntity(
          id: 10,
          name: 'Custom Product',
          price: 199.99,
        );

        // Assert
        expect(product.id, equals(10));
        expect(product.name, equals('Custom Product'));
        expect(product.price, equals(199.99));
      });
    });

    group('equality', () {
      test('should be equal when all properties are the same', () {
        // Arrange
        final product1 = TestData.createTestProductEntity(
          id: 1,
          name: 'Product A',
        );
        final product2 = TestData.createTestProductEntity(
          id: 1,
          name: 'Product A',
        );

        // Assert
        expect(product1, equals(product2));
      });

      test('should not be equal when id differs', () {
        // Arrange
        final product1 = TestData.createTestProductEntity(id: 1);
        final product2 = TestData.createTestProductEntity(id: 2);

        // Assert
        expect(product1, isNot(equals(product2)));
      });

      test('should not be equal when name differs', () {
        // Arrange
        final product1 = TestData.createTestProductEntity(name: 'Product A');
        final product2 = TestData.createTestProductEntity(name: 'Product B');

        // Assert
        expect(product1, isNot(equals(product2)));
      });

      test('should not be equal when price differs', () {
        // Arrange
        final product1 = TestData.createTestProductEntity(price: 99.99);
        final product2 = TestData.createTestProductEntity(price: 199.99);

        // Assert
        expect(product1, isNot(equals(product2)));
      });

      test('should have consistent hash codes for equal objects', () {
        // Arrange
        final product1 = TestData.createTestProductEntity(id: 1);
        final product2 = TestData.createTestProductEntity(id: 1);

        // Assert
        expect(product1.hashCode, equals(product2.hashCode));
      });
    });

    group('props', () {
      test('should include all properties in props list', () {
        // Arrange
        final product = TestData.createTestProductEntity();

        // Act
        final props = product.props;

        // Assert
        expect(props.length, equals(6));
        expect(props[0], equals(product.id));
        expect(props[1], equals(product.name));
        expect(props[2], equals(product.description));
        expect(props[3], equals(product.image));
        expect(props[4], equals(product.price));
        expect(props[5], equals(product.priceUnit));
      });
    });

    group('immutability', () {
      test('should have readonly properties', () {
        // Arrange & Act
        final product = TestData.createTestProductEntity();

        // Assert - Properties should exist and be accessible
        expect(product.id, isNotNull);
        expect(product.name, isNotNull);
        expect(product.description, isNotNull);
        expect(product.image, isNotNull);
        expect(product.price, isNotNull);
        expect(product.priceUnit, isNotNull);
      });

      test('should be a const entity', () {
        // Act
        const product = ProductEntity(
          id: 1,
          name: 'Test',
          description: 'Test Description',
          image: 'image.jpg',
          price: 99.99,
          priceUnit: 'USD',
        );

        // Assert
        expect(product.id, equals(1));
        expect(product.name, equals('Test'));
      });
    });

    group('edge cases', () {
      test('should handle zero price', () {
        // Act
        final product = TestData.createTestProductEntity(price: 0.0);

        // Assert
        expect(product.price, equals(0.0));
      });

      test('should handle negative price', () {
        // Act
        final product = TestData.createTestProductEntity(price: -10.0);

        // Assert
        expect(product.price, equals(-10.0));
      });

      test('should handle empty strings', () {
        // Act
        final product = TestData.createTestProductEntity(
          name: '',
          description: '',
          image: '',
          priceUnit: '',
        );

        // Assert
        expect(product.name, isEmpty);
        expect(product.description, isEmpty);
        expect(product.image, isEmpty);
        expect(product.priceUnit, isEmpty);
      });

      test('should handle very large numbers', () {
        // Act
        final product = TestData.createTestProductEntity(
          id: 999999999,
          price: 999999999.99,
        );

        // Assert
        expect(product.id, equals(999999999));
        expect(product.price, equals(999999999.99));
      });
    });
  });
}
