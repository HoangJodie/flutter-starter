import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/repositories/login_repository.dart';
import 'package:flutter_demo/data/services/models/login_response.dart';
import '../../fixtures/test_data.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('LoginRepository', () {
    late MockLoginDataSource mockDataSource;
    late MockTokenStorageService mockTokenStorage;
    late MockLoginDataMapper mockMapper;
    late LoginRepository repository;

    setUp(() {
      resetMockitoState();
      mockDataSource = MockLoginDataSource();
      mockTokenStorage = MockTokenStorageService();
      mockMapper = MockLoginDataMapper();
      repository = LoginRepository(
        loginDataSource: mockDataSource,
        tokenStorageService: mockTokenStorage,
        mapper: mockMapper,
      );
    });

    test('login should return success when data source succeeds', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';
      const producerId = 'producer1';
      final response = LoginResponse(status: true, token: 'test_token');
      final loginData = TestData.createTestLoginData(
        success: true,
        token: 'test_token',
      );

      when(
        mockDataSource.login(username: email, password: password),
      ).thenAnswer((_) async => response);
      when(mockMapper.mapToEntity(response)).thenReturn(loginData);

      // Act
      final result = await repository.login(
        email: email,
        password: password,
        producerId: producerId,
      );

      // Assert
      expect(result, isA<Success>());
      final successResult = result as Success;
      expect(successResult.value, equals(loginData));
      verify(
        mockDataSource.login(username: email, password: password),
      ).called(1);
      verify(mockTokenStorage.saveToken('test_token')).called(1);
      verify(mockMapper.mapToEntity(response)).called(1);
    });

    test('login should return failure when data source fails', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';
      const producerId = 'producer1';
      final response = LoginResponse(
        status: false,
        token: '',
        errorMessage: 'Invalid credentials',
      );

      when(
        mockDataSource.login(username: email, password: password),
      ).thenAnswer((_) async => response);

      // Act
      final result = await repository.login(
        email: email,
        password: password,
        producerId: producerId,
      );

      // Assert
      expect(result, isA<Failure>());
      verify(
        mockDataSource.login(username: email, password: password),
      ).called(1);
      verifyZeroInteractions(mockTokenStorage);
      verifyZeroInteractions(mockMapper);
    });

    test('login should return failure when exception occurs', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';
      const producerId = 'producer1';

      when(
        mockDataSource.login(username: email, password: password),
      ).thenThrow(Exception('Network error'));

      // Act
      final result = await repository.login(
        email: email,
        password: password,
        producerId: producerId,
      );

      // Assert
      expect(result, isA<Failure>());
      verify(
        mockDataSource.login(username: email, password: password),
      ).called(1);
      verifyZeroInteractions(mockTokenStorage);
      verifyZeroInteractions(mockMapper);
    });

    test('login should not save token when token is empty', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';
      const producerId = 'producer1';
      final response = LoginResponse(status: true, token: '');
      final loginData = TestData.createTestLoginData(success: true, token: '');

      when(
        mockDataSource.login(username: email, password: password),
      ).thenAnswer((_) async => response);
      when(mockMapper.mapToEntity(response)).thenReturn(loginData);

      // Act
      final result = await repository.login(
        email: email,
        password: password,
        producerId: producerId,
      );

      // Assert
      expect(result, isA<Success>());
      verify(
        mockDataSource.login(username: email, password: password),
      ).called(1);
      verify(mockMapper.mapToEntity(response)).called(1);
      verifyZeroInteractions(
        mockTokenStorage,
      );
    });
  });
}
