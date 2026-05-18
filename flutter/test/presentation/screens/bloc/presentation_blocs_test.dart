import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/usecases/login_usecase.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/domain/usecases/profile_usecase.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_bloc.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_event.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_state.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_bloc.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_event.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../fixtures/test_data.dart';
import '../../../helpers/mock_providers.dart';

class FakeProductUseCase implements IProductUseCase {
  Result<List<ProductEntity>, ApiError> productsResult;

  FakeProductUseCase(this.productsResult);

  @override
  Future<Result<List<ProductEntity>, ApiError>> getProducts({
    String? name,
    String? priceUnit,
  }) async {
    return productsResult;
  }

  @override
  Future<Result<ProductEntity, ApiError>> getProductById(int productId) async {
    return Success(TestData.createTestProductEntity());
  }

  @override
  Future<Result<List<ReviewEntity>, ApiError>> getProductReviews(
    int productId,
  ) async {
    return const Success([]);
  }
}

class FakeLoginUseCase implements ILoginUseCase {
  Result<LoginData, ApiError> result;

  FakeLoginUseCase(this.result);

  @override
  Future<Result<LoginData, ApiError>> login({
    required String email,
    required String password,
    required String producerId,
  }) async {
    return result;
  }
}

void main() {
  group('ProductBloc', () {
    blocTest<ProductBloc, ProductState>(
      'emits loading and success when products load',
      build:
          () => ProductBloc(
            productUseCase: FakeProductUseCase(
              Success([TestData.createTestProductEntity()]),
            ),
          ),
      act: (bloc) => bloc.add(FetchProductsEvent()),
      expect:
          () => [
            isA<ProductLoadingState>(),
            isA<ProductSuccessState>().having(
              (state) => state.products.length,
              'products length',
              1,
            ),
          ],
    );

    blocTest<ProductBloc, ProductState>(
      'emits loading and failure when products fail',
      build:
          () => ProductBloc(
            productUseCase: FakeProductUseCase(
              Failure(ApiError('network error')),
            ),
          ),
      act: (bloc) => bloc.add(FetchProductsEvent(name: 'watch')),
      expect:
          () => [
            isA<ProductLoadingState>(),
            isA<ProductFailureState>().having(
              (state) => state.errorMessage,
              'errorMessage',
              'network error',
            ),
          ],
    );
  });

  group('ProfileBloc', () {
    blocTest<ProfileBloc, ProfileState>(
      'emits loading and loaded when profile loads',
      build: () {
        final repository = MockProfileRepository();
        when(repository.getProfile()).thenAnswer(
          (_) async => Success(TestData.createTestProfileEntity()),
        );
        return ProfileBloc(
          profileUseCase: ProfileUseCase(repository: repository),
        );
      },
      act: (bloc) => bloc.add(FetchProfileEvent()),
      expect:
          () => [
            isA<ProfileLoadingState>(),
            isA<ProfileLoadedState>().having(
              (state) => state.profile.username,
              'username',
              TestData.testUsername,
            ),
          ],
    );

    blocTest<ProfileBloc, ProfileState>(
      'emits loading and failure when profile fails',
      build: () {
        final repository = MockProfileRepository();
        when(repository.getProfile()).thenAnswer(
          (_) async => Failure(ApiError('profile error')),
        );
        return ProfileBloc(
          profileUseCase: ProfileUseCase(repository: repository),
        );
      },
      act: (bloc) => bloc.add(FetchProfileEvent()),
      expect:
          () => [
            isA<ProfileLoadingState>(),
            isA<ProfileFailureState>().having(
              (state) => state.errorMessage,
              'errorMessage',
              'profile error',
            ),
          ],
    );
  });

  group('LoginBloc', () {
    blocTest<LoginBloc, LoginState>(
      'emits biometric support state',
      build:
          () => LoginBloc(
            loginUseCase: FakeLoginUseCase(
              Success(LoginData(success: true, token: 'token')),
            ),
          ),
      act: (bloc) => bloc.add(CheckBiometricSupportEvent()),
      expect: () => [isA<CheckBiometricSupportState>()],
    );

    blocTest<LoginBloc, LoginState>(
      'emits validation failure when credentials are empty',
      build:
          () => LoginBloc(
            loginUseCase: FakeLoginUseCase(
              Success(LoginData(success: true, token: 'token')),
            ),
          ),
      act:
          (bloc) => bloc.add(
            LoginRequestEvent(username: '', password: '', useBiometrics: false),
          ),
      expect:
          () => [
            isA<ValidationFailedState>()
                .having((state) => state.isEmailError, 'isEmailError', isTrue)
                .having(
                  (state) => state.isPasswordError,
                  'isPasswordError',
                  isTrue,
                ),
          ],
    );

    blocTest<LoginBloc, LoginState>(
      'emits loading and success when login succeeds',
      build:
          () => LoginBloc(
            loginUseCase: FakeLoginUseCase(
              Success(LoginData(success: true, token: 'token')),
            ),
          ),
      act:
          (bloc) => bloc.add(
            LoginRequestEvent(
              username: 'johndoe',
              password: 'secret',
              useBiometrics: false,
            ),
          ),
      expect: () => [isA<LoginLoadingState>(), isA<LoginSuccessfulState>()],
    );

    blocTest<LoginBloc, LoginState>(
      'emits loading and incorrect credentials when login is unsuccessful',
      build:
          () => LoginBloc(
            loginUseCase: FakeLoginUseCase(
              Success(LoginData(success: false, token: '')),
            ),
          ),
      act:
          (bloc) => bloc.add(
            LoginRequestEvent(
              username: 'johndoe',
              password: 'wrong',
              useBiometrics: false,
            ),
          ),
      expect:
          () => [
            isA<LoginLoadingState>(),
            isA<IncorrectLoginCredentialsState>(),
          ],
    );

    blocTest<LoginBloc, LoginState>(
      'emits loading and incorrect credentials when login fails',
      build:
          () => LoginBloc(
            loginUseCase: FakeLoginUseCase(Failure(ApiError('invalid'))),
          ),
      act:
          (bloc) => bloc.add(
            LoginRequestEvent(
              username: 'johndoe',
              password: 'wrong',
              useBiometrics: false,
            ),
          ),
      expect:
          () => [
            isA<LoginLoadingState>(),
            isA<IncorrectLoginCredentialsState>(),
          ],
    );
  });
}
