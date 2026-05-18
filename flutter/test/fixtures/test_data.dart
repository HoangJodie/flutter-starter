import 'package:flutter_demo/data/services/models/product_response.dart';
import 'package:flutter_demo/data/services/models/product_detail_response.dart';
import 'package:flutter_demo/data/services/models/review_response.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';

/// Test data fixtures shared across unit tests
class TestData {
  // ============ Products ============
  static const testProductId = 1;
  static const testProductName = 'Test Product';
  static const testProductDescription = 'A test product description';
  static const testProductImage = 'https://example.com/product.jpg';
  static const testProductPrice = 99.99;
  static const testProductPriceUnit = 'USD';

  static ProductEntity createTestProductEntity({
    int id = testProductId,
    String name = testProductName,
    String description = testProductDescription,
    String image = testProductImage,
    double price = testProductPrice,
    String priceUnit = testProductPriceUnit,
  }) {
    return ProductEntity(
      id: id,
      name: name,
      description: description,
      image: image,
      price: price,
      priceUnit: priceUnit,
    );
  }

  static Product createTestProduct({
    int id = testProductId,
    String name = testProductName,
    String description = testProductDescription,
    String image = testProductImage,
    double price = testProductPrice,
    String priceUnit = testProductPriceUnit,
  }) {
    return Product(
      id: id,
      name: name,
      description: description,
      image: image,
      price: price,
      priceUnit: priceUnit,
    );
  }

  // ============ Reviews ============
  static const testReviewId = 1;
  static const testReviewProductId = 1;
  static const testReviewUserId = 100;
  static const testReviewRating = 5;
  static const testReviewMessage = 'Great product!';

  static ReviewEntity createTestReviewEntity({
    int id = testReviewId,
    int productId = testReviewProductId,
    int userId = testReviewUserId,
    int rating = testReviewRating,
    String message = testReviewMessage,
  }) {
    return ReviewEntity(
      id: id,
      productId: productId,
      userId: userId,
      rating: rating,
      message: message,
    );
  }

  static Review createTestReview({
    int id = testReviewId,
    int productId = testReviewProductId,
    int userId = testReviewUserId,
    int rating = testReviewRating,
    String message = testReviewMessage,
  }) {
    return Review(
      id: id,
      productId: productId,
      userId: userId,
      rating: rating,
      message: message,
    );
  }

  // ============ Login ============
  static const testLoginToken = 'test_token_123456';
  static const testLoginSuccess = true;
  static const testLoginErrorMessage = 'Invalid credentials';

  static LoginData createTestLoginData({
    bool success = testLoginSuccess,
    String token = testLoginToken,
    String? errorMessage,
  }) {
    return LoginData(
      success: success,
      token: token,
      errorMessage: errorMessage,
    );
  }

  // ============ Profile ============
  static const testProfileId = 1;
  static const testUsername = 'testuser';
  static const testEmail = 'test@example.com';
  static const testAge = 25;
  static const testRole = 'user';
  static const testFirstName = 'Test';
  static const testLastName = 'User';

  static ProfileEntity createTestProfileEntity({
    int id = testProfileId,
    String username = testUsername,
    String email = testEmail,
    int age = testAge,
    String role = testRole,
    String firstName = testFirstName,
    String lastName = testLastName,
  }) {
    return ProfileEntity(
      id: id,
      username: username,
      email: email,
      age: age,
      role: role,
      firstName: firstName,
      lastName: lastName,
    );
  }

  // ============ API Responses ============
  static ProductResponse createTestProductResponse({
    bool status = true,
    List<Product>? data,
    String? errorMessage,
  }) {
    return ProductResponse(
      status: status,
      data: data ?? [createTestProduct()],
      errorMessage: errorMessage,
    );
  }

  static ProductResponse createTestProductNotFoundResponse() {
    return ProductResponse(
      status: false,
      data: [],
      errorMessage: 'Product not found',
    );
  }

  static ReviewResponse createTestReviewResponse({
    bool status = true,
    List<Review>? data,
    String? errorMessage,
  }) {
    return ReviewResponse(
      status: status,
      data: data ?? [createTestReview()],
      errorMessage: errorMessage,
    );
  }

  static ReviewResponse createTestReviewNotFoundResponse() {
    return ReviewResponse(
      status: false,
      data: [],
      errorMessage: 'Reviews not found',
    );
  }

  static ProductDetailResponse createTestProductDetailResponse({
    bool status = true,
    Product? data,
    String? errorMessage,
  }) {
    return ProductDetailResponse(
      status: status,
      data: data ?? createTestProduct(),
      errorMessage: errorMessage,
    );
  }

  static ProductDetailResponse createTestProductDetailNotFoundResponse() {
    return ProductDetailResponse(
      status: false,
      data: TestData.createTestProduct(
        id: 0,
      ), // Dummy product since data is required
      errorMessage: 'Product not found',
    );
  }

  // ============ Error Scenarios ============
  static const testNetworkErrorMessage = 'Network error occurred';
  static const testServerErrorMessage = 'Internal server error';
  static const testUnauthorizedMessage = 'Unauthorized access';
}
