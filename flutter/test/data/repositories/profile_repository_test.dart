import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/repositories/profile_repository.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';
import '../../fixtures/test_data.dart';
import '../../helpers/mock_providers.dart';

void main() {
  group('ProfileRepository', () {
    late MockProfileDataSource mockDataSource;
    late MockProfileLocalDataSource mockLocalDataSource;
    late MockProfileMapper mockMapper;
    late ProfileRepository repository;

    setUp(() {
      resetMockitoState();
      mockDataSource = MockProfileDataSource();
      mockLocalDataSource = MockProfileLocalDataSource();
      mockMapper = MockProfileMapper();
      repository = ProfileRepository(
        profileDataSource: mockDataSource,
        profileLocalDataSource: mockLocalDataSource,
        mapper: mockMapper,
      );
    });

    test('getProfile should return success when data source succeeds', () async {
      // Arrange
      final profileModel = ProfileModel(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        age: 25,
        role: 'user',
        firstName: 'Test',
        lastName: 'User',
      );
      final response = ProfileResponse(status: true, data: profileModel);
      final profileEntity = TestData.createTestProfileEntity();

      when(mockDataSource.getCurrentUserProfile()).thenAnswer((_) async => response);
      when(mockMapper.mapToEntity(profileModel)).thenReturn(profileEntity);

      // Act
      final result = await repository.getProfile();

      // Assert
      expect(result, isA<Success>());
      final successResult = result as Success;
      expect(successResult.value, equals(profileEntity));
      verify(mockDataSource.getCurrentUserProfile()).called(1);
      verify(mockLocalDataSource.saveProfile(profileModel)).called(1);
      verify(mockMapper.mapToEntity(profileModel)).called(1);
      verifyNever(mockLocalDataSource.getProfile());
    });

    test('getProfile should return local data when data source fails but local exists', () async {
      // Arrange
      final response = ProfileResponse(status: false, data: null, errorMessage: 'Network error');
      final profileModel = ProfileModel(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        age: 25,
        role: 'user',
        firstName: 'Test',
        lastName: 'User',
      );
      final profileEntity = TestData.createTestProfileEntity();

      when(mockDataSource.getCurrentUserProfile()).thenAnswer((_) async => response);
      when(mockLocalDataSource.getProfile()).thenAnswer((_) async => profileModel);
      when(mockMapper.mapToEntity(profileModel)).thenReturn(profileEntity);

      // Act
      final result = await repository.getProfile();

      // Assert
      expect(result, isA<Success>());
      final successResult = result as Success;
      expect(successResult.value, equals(profileEntity));
      verify(mockDataSource.getCurrentUserProfile()).called(1);
      verify(mockLocalDataSource.getProfile()).called(1);
      verify(mockMapper.mapToEntity(profileModel)).called(1);
    });

    test('getProfile should return failure when data source fails and no local data', () async {
      // Arrange
      final response = ProfileResponse(status: false, data: null, errorMessage: 'Network error');

      when(mockDataSource.getCurrentUserProfile()).thenAnswer((_) async => response);
      when(mockLocalDataSource.getProfile()).thenAnswer((_) async => null);

      // Act
      final result = await repository.getProfile();

      // Assert
      expect(result, isA<Failure>());
      final failureResult = result as Failure;
      expect(failureResult.exception.errorCode, equals('Network error'));
      verify(mockDataSource.getCurrentUserProfile()).called(1);
      verify(mockLocalDataSource.getProfile()).called(1);
    });

    test('getProfile should return local data when exception occurs but local exists', () async {
      // Arrange
      final profileModel = ProfileModel(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        age: 25,
        role: 'user',
        firstName: 'Test',
        lastName: 'User',
      );
      final profileEntity = TestData.createTestProfileEntity();

      when(mockDataSource.getCurrentUserProfile()).thenThrow(Exception('Network error'));
      when(mockLocalDataSource.getProfile()).thenAnswer((_) async => profileModel);
      when(mockMapper.mapToEntity(profileModel)).thenReturn(profileEntity);

      // Act
      final result = await repository.getProfile();

      // Assert
      expect(result, isA<Success>());
      final successResult = result as Success;
      expect(successResult.value, equals(profileEntity));
      verify(mockDataSource.getCurrentUserProfile()).called(1);
      verify(mockLocalDataSource.getProfile()).called(1);
      verify(mockMapper.mapToEntity(profileModel)).called(1);
    });

    test('getProfile should return failure when exception occurs and no local data', () async {
      // Arrange
      when(mockDataSource.getCurrentUserProfile()).thenThrow(Exception('Network error'));
      when(mockLocalDataSource.getProfile()).thenAnswer((_) async => null);

      // Act
      final result = await repository.getProfile();

      // Assert
      expect(result, isA<Failure>());
      final failureResult = result as Failure;
      expect(failureResult.exception.errorCode, equals('Exception: Network error'));
      verify(mockDataSource.getCurrentUserProfile()).called(1);
      verify(mockLocalDataSource.getProfile()).called(1);
    });
  });
}