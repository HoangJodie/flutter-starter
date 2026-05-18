import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/usecases/login_usecase.dart';
import '../../fixtures/test_data.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('LoginUseCase', () {
    late MockLoginRepository mockRepository;
    late LoginUseCase useCase;

    setUp(() {
      resetMockitoState();
      mockRepository = MockLoginRepository();
      useCase = LoginUseCase(mockRepository);
    });

    group('login', () {
      const testEmail = 'test@example.com';
      const testPassword = 'password123';
      const testProducerId = 'producer1';

      test('should return LoginData when repository succeeds', () async {
        // Arrange
        final loginData = TestData.createTestLoginData(success: true);
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Success<LoginData, ApiError>(loginData)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value.success, isTrue);
        expect(successResult.value.token, equals(TestData.testLoginToken));
      });

      test('should pass correct credentials to repository', () async {
        // Arrange
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Success<LoginData, ApiError>(TestData.createTestLoginData())
                  as Result<LoginData, ApiError>,
        );

        // Act
        await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        verify(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).called(1);
      });

      test('should handle invalid email', () async {
        // Arrange
        const invalidEmail = 'invalid-email';
        final error = ApiError('Invalid email');
        when(
          mockRepository.login(
            email: invalidEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(error)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: invalidEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Failure>());
      });

      test('should handle wrong password', () async {
        // Arrange
        const wrongPassword = 'wrongpassword';
        final error = ApiError('Invalid credentials');
        when(
          mockRepository.login(
            email: testEmail,
            password: wrongPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(error)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: wrongPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Failure>());
        final failureResult = result as Failure;
        expect(
          failureResult.exception.errorCode,
          equals('Invalid credentials'),
        );
      });

      test('should handle empty email', () async {
        // Arrange
        final error = ApiError('Email cannot be empty');
        when(
          mockRepository.login(
            email: '',
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(error)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: '',
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Failure>());
      });

      test('should handle empty password', () async {
        // Arrange
        final error = ApiError('Password cannot be empty');
        when(
          mockRepository.login(
            email: testEmail,
            password: '',
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(error)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: '',
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Failure>());
      });

      test('should handle network error', () async {
        // Arrange
        final error = ApiError('Network error');
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(error)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Failure>());
      });

      test('should handle server error', () async {
        // Arrange
        final error = ApiError('Internal server error');
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(error)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Failure>());
      });

      test('should return token in success response', () async {
        // Arrange
        const customToken = 'custom_token_abc123';
        final loginData = TestData.createTestLoginData(token: customToken);
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Success<LoginData, ApiError>(loginData)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value.token, equals(customToken));
      });

      test('should call repository only once per login', () async {
        // Arrange
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Success<LoginData, ApiError>(TestData.createTestLoginData())
                  as Result<LoginData, ApiError>,
        );

        // Act
        await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        verify(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      });

      test('should handle failed login response', () async {
        // Arrange
        final failedLoginData = TestData.createTestLoginData(
          success: false,
          errorMessage: 'Login failed',
        );
        when(
          mockRepository.login(
            email: testEmail,
            password: testPassword,
            producerId: testProducerId,
          ),
        ).thenAnswer(
          (_) async =>
              Success<LoginData, ApiError>(failedLoginData)
                  as Result<LoginData, ApiError>,
        );

        // Act
        final result = await useCase.login(
          email: testEmail,
          password: testPassword,
          producerId: testProducerId,
        );

        // Assert
        expect(result, isA<Success>());
        final successResult = result as Success;
        expect(successResult.value.success, isFalse);
      });
    });

    group('multiple login attempts', () {
      test('should handle sequential login attempts', () async {
        // Arrange
        when(
          mockRepository.login(
            email: 'user1@example.com',
            password: 'pass1',
            producerId: 'prod1',
          ),
        ).thenAnswer(
          (_) async =>
              Success<LoginData, ApiError>(TestData.createTestLoginData())
                  as Result<LoginData, ApiError>,
        );

        // Act
        final firstResult = await useCase.login(
          email: 'user1@example.com',
          password: 'pass1',
          producerId: 'prod1',
        );

        // Reset and setup for second attempt
        reset(mockRepository);
        when(
          mockRepository.login(
            email: 'user2@example.com',
            password: 'pass2',
            producerId: 'prod2',
          ),
        ).thenAnswer(
          (_) async =>
              Failure<LoginData, ApiError>(ApiError('Invalid'))
                  as Result<LoginData, ApiError>,
        );

        // Act
        final secondResult = await useCase.login(
          email: 'user2@example.com',
          password: 'pass2',
          producerId: 'prod2',
        );

        // Assert
        expect(firstResult, isA<Success>());
        expect(secondResult, isA<Failure>());
      });
    });
  });
}
