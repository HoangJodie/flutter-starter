import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import '../../fixtures/test_data.dart';

void main() {
  group('ProductMapper', () {
    late ProductMapper mapper;

    setUp(() {
      mapper = ProductMapper();
    });

    group('mapToEntity', () {
      test('should map Product to ProductEntity with correct values', () {
        // Arrange
        final product = TestData.createTestProduct(
          id: 1,
          name: 'Laptop',
          description: 'High performance laptop',
          image: 'https://example.com/laptop.jpg',
          price: 999.99,
          priceUnit: 'USD',
        );

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.id, equals(1));
        expect(result.name, equals('Laptop'));
        expect(result.description, equals('High performance laptop'));
        expect(result.image, equals('https://example.com/laptop.jpg'));
        expect(result.price, equals(999.99));
        expect(result.priceUnit, equals('USD'));
      });

      test('should map Product with different values correctly', () {
        // Arrange
        final product = TestData.createTestProduct(
          id: 5,
          name: 'Mouse',
          description: 'Wireless mouse',
          image: 'https://example.com/mouse.jpg',
          price: 29.99,
          priceUnit: 'EUR',
        );

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.id, equals(5));
        expect(result.name, equals('Mouse'));
        expect(result.price, equals(29.99));
        expect(result.priceUnit, equals('EUR'));
      });

      test('should preserve empty string values', () {
        // Arrange
        final product = TestData.createTestProduct(description: '', image: '');

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.description, isEmpty);
        expect(result.image, isEmpty);
      });

      test('should handle zero price correctly', () {
        // Arrange
        final product = TestData.createTestProduct(price: 0.0);

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.price, equals(0.0));
      });

      test('should handle large numbers correctly', () {
        // Arrange
        final product = TestData.createTestProduct(
          id: 999999,
          price: 9999999.99,
        );

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.id, equals(999999));
        expect(result.price, equals(9999999.99));
      });
    });

    group('mapToEntity - edge cases', () {
      test('should map Product with special characters in name', () {
        // Arrange
        final product = TestData.createTestProduct(
          name: 'Product "Special" & <Chars>',
        );

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.name, equals('Product "Special" & <Chars>'));
      });

      test('should map Product with very long descriptions', () {
        // Arrange
        final longDescription = 'x' * 1000;
        final product = TestData.createTestProduct(
          description: longDescription,
        );

        // Act
        final result = mapper.mapToEntity(product);

        // Assert
        expect(result.description, equals(longDescription));
        expect(result.description.length, equals(1000));
      });
    });
  });
}
