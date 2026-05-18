import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import '../../fixtures/test_data.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('ProductUseCase', () {
    late MockProductRepository mockRepository;
    late ProductUseCase useCase;

    setUp(() {
      resetMockitoState();
      mockRepository = MockProductRepository();
      useCase = ProductUseCase(repository: mockRepository);
    });

    group('getProducts', () {
      test('should return list of products when repository succeeds', () async {
        // Arrange
        final products = [
          TestData.createTestProductEntity(id: 1, name: 'Product 1'),
          TestData.createTestProductEntity(id: 2, name: 'Product 2'),
        ];
        when( 
          mockRepository.getProducts(),
        ).thenAnswer((_) async => Success(products));

        // Act
        final result = await useCase.getProducts();

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, equals(products));
        expect(successResult.value.length, equals(2));
      });

      test('should pass name filter to repository', () async {
        // Arrange
        final products = [TestData.createTestProductEntity(name: 'Laptop')];
        when( 
          mockRepository.getProducts(name: 'Laptop'),
        ).thenAnswer((_) async => Success(products));

        // Act
        await useCase.getProducts(name: 'Laptop');

        // Assert
        verify( mockRepository.getProducts(name: 'Laptop')).called(1);
      });

      test('should pass priceUnit filter to repository', () async {
        // Arrange
        when( 
          mockRepository.getProducts(priceUnit: 'USD'),
        ).thenAnswer((_) async => Success([]));

        // Act
        await useCase.getProducts(priceUnit: 'USD');

        // Assert
        verify( mockRepository.getProducts(priceUnit: 'USD')).called(1);
      });

      test('should pass both filters to repository', () async {
        // Arrange
        when( 
          mockRepository.getProducts(name: 'Laptop', priceUnit: 'USD'),
        ).thenAnswer((_) async => Success([]));

        // Act
        await useCase.getProducts(name: 'Laptop', priceUnit: 'USD');

        // Assert
        verify( 
          mockRepository.getProducts(name: 'Laptop', priceUnit: 'USD'),
        ).called(1);
      });

      test('should return empty list when no products found', () async {
        // Arrange
        when( mockRepository.getProducts()).thenAnswer((_) async => Success([]));

        // Act
        final result = await useCase.getProducts();

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, isEmpty);
      });

      test('should return Failure when repository fails', () async {
        // Arrange
        final error = ApiError('Network error');
        when( 
          mockRepository.getProducts(),
        ).thenAnswer((_) async => Failure(error));

        // Act
        final result = await useCase.getProducts();

        // Assert
        expect(result, isA<Failure>());
        final failureResult = result as Failure;
        expect(failureResult.exception.errorCode, equals('Network error'));
      });

      test('should call repository only once', () async {
        // Arrange
        when( mockRepository.getProducts()).thenAnswer((_) async => Success([]));

        // Act
        await useCase.getProducts();

        // Assert
        verify( mockRepository.getProducts()).called(1);
        verifyNoMoreInteractions(mockRepository);
      });
    });

    group('getProductById', () {
      test('should return product when repository succeeds', () async {
        // Arrange
        final product = TestData.createTestProductEntity(id: 1);
        when( 
          mockRepository.getProductById(1),
        ).thenAnswer((_) async => Success(product));

        // Act
        final result = await useCase.getProductById(1);

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, equals(product));
      });

      test('should pass correct productId to repository', () async {
        // Arrange
        final product = TestData.createTestProductEntity(id: 5);
        when( 
          mockRepository.getProductById(5),
        ).thenAnswer((_) async => Success(product));

        // Act
        await useCase.getProductById(5);

        // Assert
        verify( mockRepository.getProductById(5)).called(1);
      });

      test('should return Failure when repository fails', () async {
        // Arrange
        final error = ApiError('Product not found');
        when( 
          mockRepository.getProductById(999),
        ).thenAnswer((_) async => Failure(error));

        // Act
        final result = await useCase.getProductById(999);

        // Assert
        expect(result, isA<Failure>());
        final failureResult = result as Failure;
        expect(failureResult.exception.errorCode, equals('Product not found'));
      });

      test('should handle zero productId', () async {
        // Arrange
        final error = ApiError('Invalid product id');
        when( 
          mockRepository.getProductById(0),
        ).thenAnswer((_) async => Failure(error));

        // Act
        final result = await useCase.getProductById(0);

        // Assert
        expect(result, isA<Failure>());
      });

      test('should handle negative productId', () async {
        // Arrange
        final error = ApiError('Invalid product id');
        when( 
          mockRepository.getProductById(-1),
        ).thenAnswer((_) async => Failure(error));

        // Act
        final result = await useCase.getProductById(-1);

        // Assert
        expect(result, isA<Failure>());
      });
    });

    group('getProductReviews', () {
      test('should return reviews when repository succeeds', () async {
        // Arrange
        final reviews = [
          TestData.createTestReviewEntity(id: 1, rating: 5),
          TestData.createTestReviewEntity(id: 2, rating: 4),
        ];
        when( 
          mockRepository.getProductReviews(1),
        ).thenAnswer((_) async => Success(reviews));

        // Act
        final result = await useCase.getProductReviews(1);

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, equals(reviews));
        expect(successResult.value.length, equals(2));
      });

      test('should pass correct productId to repository', () async {
        // Arrange
        when( 
          mockRepository.getProductReviews(5),
        ).thenAnswer((_) async => Success([]));

        // Act
        await useCase.getProductReviews(5);

        // Assert
        verify( mockRepository.getProductReviews(5)).called(1);
      });

      test('should return empty list when no reviews found', () async {
        // Arrange
        when( 
          mockRepository.getProductReviews(1),
        ).thenAnswer((_) async => Success([]));

        // Act
        final result = await useCase.getProductReviews(1);

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, isEmpty);
      });

      test('should return Failure when repository fails', () async {
        // Arrange
        final error = ApiError('Failed to fetch reviews');
        when( 
          mockRepository.getProductReviews(999),
        ).thenAnswer((_) async => Failure(error));

        // Act
        final result = await useCase.getProductReviews(999);

        // Assert
        expect(result, isA<Failure>());
        final failureResult = result as Failure;
        expect(
          failureResult.exception.errorCode,
          equals('Failed to fetch reviews'),
        );
      });

      test('should call repository only once per request', () async {
        // Arrange
        when( 
          mockRepository.getProductReviews(1),
        ).thenAnswer((_) async => Success([]));

        // Act
        await useCase.getProductReviews(1);

        // Assert
        verify( mockRepository.getProductReviews(1)).called(1);
        verifyNoMoreInteractions(mockRepository);
      });
    });

    group('multiple calls', () {
      test('should handle multiple sequential calls', () async {
        // Arrange
        when( mockRepository.getProducts()).thenAnswer((_) async => Success([]));
        when( 
          mockRepository.getProductById(1),
        ).thenAnswer((_) async => Success(TestData.createTestProductEntity()));

        // Act
        await useCase.getProducts();
        await useCase.getProductById(1);

        // Assert
        verify( mockRepository.getProducts()).called(1);
        verify( mockRepository.getProductById(1)).called(1);
      });

      test(
        'should maintain independence between different method calls',
        () async {
          // Arrange
          when( 
            mockRepository.getProducts(),
          ).thenAnswer((_) async => Success([]));
          when( mockRepository.getProductById(1)).thenAnswer(
            (_) async => Success(TestData.createTestProductEntity()),
          );
          when( 
            mockRepository.getProductReviews(1),
          ).thenAnswer((_) async => Success([]));

          // Act
          final products = await useCase.getProducts();
          final product = await useCase.getProductById(1);
          final reviews = await useCase.getProductReviews(1);

          // Assert
          expect(products, isA<Success>());
          expect(product, isA<Success>());
          expect(reviews, isA<Success>());
        },
      );
    });
  });
}

