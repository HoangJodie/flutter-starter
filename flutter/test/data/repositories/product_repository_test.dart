import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/repositories/product_repository.dart';
import 'package:flutter_demo/data/services/models/product_response.dart';
import 'package:flutter_demo/data/services/models/product_detail_response.dart';
import 'package:flutter_demo/data/services/models/review_response.dart';
import '../../fixtures/test_data.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('ProductRepository', () {
    late MockProductDataSource mockDataSource;
    late MockProductMapper mockMapper;
    late MockReviewMapper mockReviewMapper;
    late ProductRepository repository;

    setUp(() {
      resetMockitoState();
      mockDataSource = MockProductDataSource();
      mockMapper = MockProductMapper();
      mockReviewMapper = MockReviewMapper();
      repository = ProductRepository(
        productDataSource: mockDataSource,
        mapper: mockMapper,
        reviewMapper: mockReviewMapper,
      );
    });

    group('getProducts', () {
      test('should return mapped product entities on success', () async {
        // Arrange
        final mockProducts = [TestData.createTestProduct()];
        final mockResponse = TestData.createTestProductResponse(
          data: mockProducts,
        );
        final mockEntity = TestData.createTestProductEntity();

        when(
          mockDataSource.getProducts(),
        ).thenAnswer((_) async => mockResponse);
        when(mockMapper.mapToEntity(mockProducts[0])).thenReturn(mockEntity);

        // Act
        final result = await repository.getProducts();

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value.length, equals(1));
        expect(successResult.value[0], equals(mockEntity));
      });

      test('should pass filters to data source', () async {
        // Arrange
        when(
          mockDataSource.getProducts(name: 'Laptop', priceUnit: 'USD'),
        ).thenAnswer((_) async => TestData.createTestProductResponse(data: []));

        // Act
        await repository.getProducts(name: 'Laptop', priceUnit: 'USD');

        // Assert
        verify(
          mockDataSource.getProducts(name: 'Laptop', priceUnit: 'USD'),
        ).called(1);
      });

      test('should return Failure when response status is false', () async {
        // Arrange
        final mockResponse = TestData.createTestProductNotFoundResponse();
        when(
          mockDataSource.getProducts(),
        ).thenAnswer((_) async => mockResponse);

        // Act
        final result = await repository.getProducts();

        // Assert
        expect(result, isA<Failure>());
        final failureResult = result as Failure;
        expect(
          failureResult.exception.errorCode,
          contains('Product not found'),
        );
      });

      test(
        'should return error message from response when status is false',
        () async {
          // Arrange
          final mockResponse = ProductResponse(
            status: false,
            data: [],
            errorMessage: 'Custom error message',
          );
          when(
            mockDataSource.getProducts(),
          ).thenAnswer((_) async => mockResponse);

          // Act
          final result = await repository.getProducts();

          // Assert
          expect(result, isA<Failure>());
          final failureResult = result as Failure;
          expect(
            failureResult.exception.errorCode,
            equals('Custom error message'),
          );
        },
      );

      test('should handle data source exception', () async {
        // Arrange
        when(
          mockDataSource.getProducts(),
        ).thenThrow(Exception('Network error'));

        // Act
        final result = await repository.getProducts();

        // Assert
        expect(result, isA<Failure>());
      });

      test('should map all products when multiple products returned', () async {
        // Arrange
        final mockProducts = [
          TestData.createTestProduct(id: 1),
          TestData.createTestProduct(id: 2),
          TestData.createTestProduct(id: 3),
        ];
        final mockResponse = TestData.createTestProductResponse(
          data: mockProducts,
        );
        final mockEntities = [
          TestData.createTestProductEntity(id: 1),
          TestData.createTestProductEntity(id: 2),
          TestData.createTestProductEntity(id: 3),
        ];

        when(
          mockDataSource.getProducts(),
        ).thenAnswer((_) async => mockResponse);
        when(mockMapper.mapToEntity(mockProducts[0])).thenReturn(mockEntities[0]);
        when(mockMapper.mapToEntity(mockProducts[1])).thenReturn(mockEntities[1]);
        when(mockMapper.mapToEntity(mockProducts[2])).thenReturn(mockEntities[2]);

        // Act
        final result = await repository.getProducts();

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value.length, equals(3));
        verify(mockMapper.mapToEntity(mockProducts[0])).called(1);
        verify(mockMapper.mapToEntity(mockProducts[1])).called(1);
        verify(mockMapper.mapToEntity(mockProducts[2])).called(1);
      });
    });

    group('getProductById', () {
      test('should return mapped product entity on success', () async {
        // Arrange
        final mockProduct = TestData.createTestProduct(id: 1);
        final mockResponse = TestData.createTestProductDetailResponse(
          data: mockProduct,
        );
        final mockEntity = TestData.createTestProductEntity(id: 1);

        when(
          mockDataSource.getProductById(1),
        ).thenAnswer((_) async => mockResponse);
        when(mockMapper.mapToEntity(mockProduct)).thenReturn(mockEntity);

        // Act
        final result = await repository.getProductById(1);

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, equals(mockEntity));
      });

      test('should pass correct productId to data source', () async {
        // Arrange
        when(
          mockDataSource.getProductById(5),
        ).thenAnswer((_) async => TestData.createTestProductDetailResponse());

        // Act
        await repository.getProductById(5);

        // Assert
        verify(mockDataSource.getProductById(5)).called(1);
      });

      test('should return Failure when response status is false', () async {
        // Arrange
        when(mockDataSource.getProductById(999)).thenAnswer(
          (_) async => ProductDetailResponse(
            status: false,
            data: TestData.createTestProduct(),
            errorMessage: 'Product not found',
          ),
        );

        // Act
        final result = await repository.getProductById(999);

        // Assert
        expect(result, isA<Failure>());
      });

      test('should handle data source exception', () async {
        // Arrange
        when(
          mockDataSource.getProductById(1),
        ).thenThrow(Exception('Network error'));

        // Act
        final result = await repository.getProductById(1);

        // Assert
        expect(result, isA<Failure>());
      });

      test(
        'should use default error message when response error is null',
        () async {
          // Arrange
          when(mockDataSource.getProductById(1)).thenAnswer(
            (_) async => ProductDetailResponse(
              status: false,
              data: TestData.createTestProduct(),
              errorMessage: null,
            ),
          );

          // Act
          final result = await repository.getProductById(1);

          // Assert
          expect(result, isA<Failure>());
          final failureResult = result as Failure;
          expect(
            failureResult.exception.errorCode,
            equals('Failed to fetch product details'),
          );
        },
      );
    });

    group('getProductReviews', () {
      test('should return mapped review entities on success', () async {
        // Arrange
        final reviews = [TestData.createTestReview()];
        final mockResponse = TestData.createTestReviewResponse(data: reviews);
        final mockReviewEntities = [TestData.createTestReviewEntity()];

        when(
          mockDataSource.getProductReviews(1),
        ).thenAnswer((_) async => mockResponse);
        when(
          mockReviewMapper.mapToEntity(reviews[0]),
        ).thenReturn(mockReviewEntities[0]);

        // Act
        final result = await repository.getProductReviews(1);

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, isNotEmpty);
      });

      test('should pass correct productId to data source', () async {
        // Arrange
        when(
          mockDataSource.getProductReviews(5),
        ).thenAnswer((_) async => TestData.createTestReviewResponse(data: []));

        // Act
        await repository.getProductReviews(5);

        // Assert
        verify(mockDataSource.getProductReviews(5)).called(1);
      });

      test('should return Failure when response status is false', () async {
        // Arrange
        when(mockDataSource.getProductReviews(1)).thenAnswer(
          (_) async => ReviewResponse(
            status: false,
            data: [],
            errorMessage: 'Failed to fetch reviews',
          ),
        );

        // Act
        final result = await repository.getProductReviews(1);

        // Assert
        expect(result, isA<Failure>());
      });

      test('should return empty list when no reviews found', () async {
        // Arrange
        when(
          mockDataSource.getProductReviews(1),
        ).thenAnswer((_) async => TestData.createTestReviewResponse(data: []));

        // Act
        final result = await repository.getProductReviews(1);

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value, isEmpty);
      });

      test('should handle data source exception', () async {
        // Arrange
        when(
          mockDataSource.getProductReviews(1),
        ).thenThrow(Exception('Network error'));

        // Act
        final result = await repository.getProductReviews(1);

        // Assert
        expect(result, isA<Failure>());
      });
    });
  });
}
