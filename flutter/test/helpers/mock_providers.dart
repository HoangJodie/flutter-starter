import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/login_data_source.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/data_sources/profile_local_data_source.dart';
import 'package:flutter_demo/data/services/models/login_response.dart';
import 'package:flutter_demo/data/services/models/product_detail_response.dart';
import 'package:flutter_demo/data/services/models/product_response.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:flutter_demo/data/services/models/review_response.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/mapper/login/login_data_mapper.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/mapper/products/review_mapper.dart';
import 'package:flutter_demo/domain/mapper/profile/profile_mapper.dart';
import 'package:flutter_demo/domain/repositories/auth_repository_interface.dart';
import 'package:flutter_demo/domain/repositories/login_repository_interface.dart';
import 'package:flutter_demo/domain/repositories/product_repository_interface.dart';
import 'package:flutter_demo/domain/repositories/profile_repository_interface.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:mockito/mockito.dart';

// ============ Repository Mocks ============

class MockProductRepository extends Mock implements IProductRepository {
  @override
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  }) => super.noSuchMethod(
        Invocation.method(
          #getProducts,
          [],
          {
            #name: name,
            #priceUnit: priceUnit,
          },
        ),
        returnValue: Future.value(
          Success<List<ProductEntity>, ApiError>(const []),
        ),
        returnValueForMissingStub: Future.value(
          Success<List<ProductEntity>, ApiError>(const []),
        ),
      ) as Future<Result<List<ProductEntity>, ApiError>>;

  @override
  Future<Result<ProductEntity, ApiError>> getProductById(int productId) =>
      super.noSuchMethod(
        Invocation.method(
          #getProductById,
          [productId],
        ),
        returnValue: Future.value(
          Success<ProductEntity, ApiError>(
            const ProductEntity(
              id: 0,
              name: '',
              description: '',
              image: '',
              price: 0.0,
              priceUnit: '',
            ),
          ),
        ),
        returnValueForMissingStub: Future.value(
          Success<ProductEntity, ApiError>(
            const ProductEntity(
              id: 0,
              name: '',
              description: '',
              image: '',
              price: 0.0,
              priceUnit: '',
            ),
          ),
        ),
      ) as Future<Result<ProductEntity, ApiError>>;

  @override
  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(int productId) =>
      super.noSuchMethod(
        Invocation.method(
          #getProductReviews,
          [productId],
        ),
        returnValue: Future.value(
          Success<List<ReviewEntity>, ApiError>(const []),
        ),
        returnValueForMissingStub: Future.value(
          Success<List<ReviewEntity>, ApiError>(const []),
        ),
      ) as Future<Result<List<ReviewEntity>, ApiError>>;
}

class MockAuthRepository extends Mock implements IAuthRepository {
  @override
  void setSecretKey(String secretKey) {
    super.noSuchMethod(Invocation.method(#setSecretKey, [secretKey]));
  }

  @override
  Future<String?> getSecretKey() =>
      super.noSuchMethod(
            Invocation.method(#getSecretKey, []),
            returnValue: Future<String?>.value(null),
            returnValueForMissingStub: Future<String?>.value(null),
          )
          as Future<String?>;
}

class MockLoginRepository extends Mock implements ILoginRepository {
  @override
  Future<Result<LoginData, ApiError>> login({
    required String email,
    required String password,
    required String producerId,
  }) =>
      super.noSuchMethod(
        Invocation.method(
          #login,
          [],
          {
            #email: email,
            #password: password,
            #producerId: producerId,
          },
        ),
        returnValue: Future.value(
          Success<LoginData, ApiError>(
            LoginData(success: false, token: ''),
          ),
        ),
        returnValueForMissingStub: Future.value(
          Success<LoginData, ApiError>(
            LoginData(success: false, token: ''),
          ),
        ),
      ) as Future<Result<LoginData, ApiError>>;
}

// ============ Data Source Mocks ============

class MockProductDataSource extends Mock implements IProductDataSource {
  @override
  Future<ProductResponse> getProducts({
    String? name,
    String? priceUnit,
  }) => super.noSuchMethod(
        Invocation.method(
          #getProducts,
          [],
          {
            #name: name,
            #priceUnit: priceUnit,
          },
        ),
        returnValue: Future.value(
          ProductResponse(status: false, data: []),
        ),
        returnValueForMissingStub: Future.value(
          ProductResponse(status: false, data: []),
        ),
      ) as Future<ProductResponse>;

  @override
  Future<ProductDetailResponse> getProductById(int productId) =>
      super.noSuchMethod(
        Invocation.method(
          #getProductById,
          [productId],
        ),
        returnValue: Future.value(
          ProductDetailResponse(
            status: false,
            data: Product(
              id: 0,
              name: '',
              description: '',
              image: '',
              price: 0.0,
              priceUnit: '',
            ),
          ),
        ),
        returnValueForMissingStub: Future.value(
          ProductDetailResponse(
            status: false,
            data: Product(
              id: 0,
              name: '',
              description: '',
              image: '',
              price: 0.0,
              priceUnit: '',
            ),
          ),
        ),
      ) as Future<ProductDetailResponse>;

  @override
  Future<ReviewResponse> getProductReviews(int productId) =>
      super.noSuchMethod(
        Invocation.method(
          #getProductReviews,
          [productId],
        ),
        returnValue: Future.value(
          ReviewResponse(status: false, data: []),
        ),
        returnValueForMissingStub: Future.value(
          ReviewResponse(status: false, data: []),
        ),
      ) as Future<ReviewResponse>;
}

// ============ Mapper Mocks ============

class MockProductMapper extends Mock implements ProductMapper {
  @override
  ProductEntity mapToEntity(Product data) => super.noSuchMethod(
        Invocation.method(
          #mapToEntity,
          [data],
        ),
        returnValue: const ProductEntity(
          id: 0,
          name: '',
          description: '',
          image: '',
          price: 0.0,
          priceUnit: '',
        ),
        returnValueForMissingStub: const ProductEntity(
          id: 0,
          name: '',
          description: '',
          image: '',
          price: 0.0,
          priceUnit: '',
        ),
      ) as ProductEntity;
}

class MockReviewMapper extends Mock implements ReviewMapper {
  @override
  ReviewEntity mapToEntity(Review data) => super.noSuchMethod(
        Invocation.method(
          #mapToEntity,
          [data],
        ),
        returnValue: const ReviewEntity(
          id: 0,
          productId: 0,
          userId: 0,
          rating: 0,
          message: '',
        ),
        returnValueForMissingStub: const ReviewEntity(
          id: 0,
          productId: 0,
          userId: 0,
          rating: 0,
          message: '',
        ),
      ) as ReviewEntity;
}

class MockProfileRepository extends Mock implements IProfileRepository {
  @override
  Future<Result<ProfileEntity, ApiError>> getProfile() => super.noSuchMethod(
        Invocation.method(#getProfile, []),
        returnValue: Future.value(
          Success<ProfileEntity, ApiError>(
            ProfileEntity(
              id: 0,
              username: '',
              email: '',
              age: 0,
              role: '',
              firstName: '',
              lastName: '',
            ),
          ),
        ),
        returnValueForMissingStub: Future.value(
          Success<ProfileEntity, ApiError>(
            ProfileEntity(
              id: 0,
              username: '',
              email: '',
              age: 0,
              role: '',
              firstName: '',
              lastName: '',
            ),
          ),
        ),
      ) as Future<Result<ProfileEntity, ApiError>>;
}

class MockProfileDataSource extends Mock implements IProfileDataSource {
  @override
  Future<ProfileResponse> getCurrentUserProfile() => super.noSuchMethod(
        Invocation.method(#getCurrentUserProfile, []),
        returnValue: Future.value(
          ProfileResponse(status: false, data: null),
        ),
        returnValueForMissingStub: Future.value(
          ProfileResponse(status: false, data: null),
        ),
      ) as Future<ProfileResponse>;
}

class MockProfileLocalDataSource extends Mock implements IProfileLocalDataSource {
  @override
  Future<void> saveProfile(ProfileModel profile) => super.noSuchMethod(
        Invocation.method(#saveProfile, [profile]),
        returnValue: Future.value(),
        returnValueForMissingStub: Future.value(),
      ) as Future<void>;

  @override
  Future<ProfileModel?> getProfile() => super.noSuchMethod(
        Invocation.method(#getProfile, []),
        returnValue: Future<ProfileModel?>.value(null),
        returnValueForMissingStub: Future<ProfileModel?>.value(null),
      ) as Future<ProfileModel?>;
}

class MockProfileMapper extends Mock implements ProfileMapper {
  @override
  ProfileEntity mapToEntity(ProfileModel data) => super.noSuchMethod(
        Invocation.method(#mapToEntity, [data]),
        returnValue: ProfileEntity(
          id: 0,
          username: '',
          email: '',
          age: 0,
          role: '',
          firstName: '',
          lastName: '',
        ),
        returnValueForMissingStub: ProfileEntity(
          id: 0,
          username: '',
          email: '',
          age: 0,
          role: '',
          firstName: '',
          lastName: '',
        ),
      ) as ProfileEntity;
}

class MockLoginDataSource extends Mock implements ILoginDataSource {
  @override
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) => super.noSuchMethod(
        Invocation.method(
          #login,
          [],
          {
            #username: username,
            #password: password,
          },
        ),
        returnValue: Future.value(
          LoginResponse(status: false, token: ''),
        ),
        returnValueForMissingStub: Future.value(
          LoginResponse(status: false, token: ''),
        ),
      ) as Future<LoginResponse>;
}

class MockTokenStorageService extends Mock implements ITokenStorageService {
  @override
  Future<void> saveToken(String token) => super.noSuchMethod(
        Invocation.method(#saveToken, [token]),
        returnValue: Future.value(),
        returnValueForMissingStub: Future.value(),
      ) as Future<void>;

  @override
  Future<String?> getToken() => super.noSuchMethod(
        Invocation.method(#getToken, []),
        returnValue: Future.value(null),
        returnValueForMissingStub: Future.value(null),
      ) as Future<String?>;

  @override
  Future<void> clearToken() => super.noSuchMethod(
        Invocation.method(#clearToken, []),
        returnValue: Future.value(),
        returnValueForMissingStub: Future.value(),
      ) as Future<void>;
}

class MockLoginDataMapper extends Mock implements LoginDataMapper {
  @override
  LoginData mapToEntity(LoginResponse data) => super.noSuchMethod(
        Invocation.method(#mapToEntity, [data]),
        returnValue: LoginData(success: false, token: ''),
        returnValueForMissingStub: LoginData(success: false, token: ''),
      ) as LoginData;
}

class MockProductBloc extends MockBloc<ProductEvent, ProductState>
    implements ProductBloc {}

// ============ Helper Functions ============

/// Create a mock repository that returns a successful product list
MockProductRepository createMockProductRepository() {
  final repository = MockProductRepository();
  // Implementation will be done per test using when() clauses
  return repository;
}

/// Create a mock data source that returns successful responses
MockProductDataSource createMockProductDataSource() {
  final dataSource = MockProductDataSource();
  // Implementation will be done per test using when() clauses
  return dataSource;
}

/// Create a mock product mapper
MockProductMapper createMockProductMapper() {
  return MockProductMapper();
}

/// Create a mock review mapper
MockReviewMapper createMockReviewMapper() {
  return MockReviewMapper();
}
