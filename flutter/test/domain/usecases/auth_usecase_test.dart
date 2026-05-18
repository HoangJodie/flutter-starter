import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/domain/usecases/auth_usecase.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('AuthUseCase', () {
    late MockAuthRepository mockRepository;
    late AuthUseCase useCase;

    setUp(() {
      resetMockitoState();
      mockRepository = MockAuthRepository();
      useCase = AuthUseCase(mockRepository);
    });

    test('setSecretKey should call repository setSecretKey', () {
      // Arrange
      const secretKey = 'test_secret';

      // Act
      useCase.setSecretKey(secretKey);

      // Assert
      verify(mockRepository.setSecretKey(secretKey)).called(1);
    });

    test('getSecretKey should return value from repository', () async {
      // Arrange
      const secretKey = 'test_secret';
      when(mockRepository.getSecretKey()).thenAnswer((_) async => secretKey);

      // Act
      final result = await useCase.getSecretKey();

      // Assert
      expect(result, equals(secretKey));
      verify(mockRepository.getSecretKey()).called(1);
    });

    test('getSecretKey should return null when repository returns null', () async {
      // Arrange
      when(mockRepository.getSecretKey()).thenAnswer((_) async => null);

      // Act
      final result = await useCase.getSecretKey();

      // Assert
      expect(result, isNull);
      verify(mockRepository.getSecretKey()).called(1);
    });
  });
}