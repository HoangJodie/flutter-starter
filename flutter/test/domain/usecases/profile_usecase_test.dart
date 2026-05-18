import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/usecases/profile_usecase.dart';
import '../../fixtures/test_data.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('ProfileUseCase', () {
    late MockProfileRepository mockRepository;
    late ProfileUseCase useCase;

    setUp(() {
      resetMockitoState();
      mockRepository = MockProfileRepository();
      useCase = ProfileUseCase(repository: mockRepository);
    });

    test('getProfile should return success when repository succeeds', () async {
      // Arrange
      final profile = TestData.createTestProfileEntity();
      when(mockRepository.getProfile()).thenAnswer((_) async => Success<ProfileEntity, ApiError>(profile));

      // Act
      final result = await useCase.getProfile();

      // Assert
      expect(result, isA<Success>());
      final successResult = result as Success;
      expect(successResult.value, equals(profile));
      verify(mockRepository.getProfile()).called(1);
    });

    test('getProfile should return failure when repository fails', () async {
      // Arrange
      final error = ApiError('Profile not found');
      when(mockRepository.getProfile()).thenAnswer((_) async => Failure<ProfileEntity, ApiError>(error));

      // Act
      final result = await useCase.getProfile();

      // Assert
      expect(result, isA<Failure>());
      final failureResult = result as Failure;
      expect(failureResult.exception.errorCode, equals('Profile not found'));
      verify(mockRepository.getProfile()).called(1);
    });
  });
}