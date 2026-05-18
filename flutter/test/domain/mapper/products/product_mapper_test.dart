import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import '../../../fixtures/test_data.dart';
import 'package:flutter_demo/data/services/models/product_response.dart';

void main() {
  group('ProductMapper', () {
    late ProductMapper mapper;

    setUp(() {
      mapper = ProductMapper();
    });

    test('should map Product to ProductEntity correctly', () {
      // Arrange
      final product = TestData.createTestProduct();

      // Act
      final entity = mapper.mapToEntity(product);

      // Assert
      expect(entity.id, equals(product.id));
      expect(entity.name, equals(product.name));
      expect(entity.description, equals(product.description));
      expect(entity.image, equals(product.image));
      expect(entity.price, equals(product.price));
      expect(entity.priceUnit, equals(product.priceUnit));
    });

    test('should handle empty Product fields', () {
      // Arrange
      final product = Product(
        id: 0,
        name: '',
        description: '',
        image: '',
        price: 0.0,
        priceUnit: '',
      );

      // Act
      final entity = mapper.mapToEntity(product);

      // Assert
      expect(entity.id, equals(0));
      expect(entity.name, equals(''));
      expect(entity.description, equals(''));
      expect(entity.image, equals(''));
      expect(entity.price, equals(0.0));
      expect(entity.priceUnit, equals(''));
    });
  });
}