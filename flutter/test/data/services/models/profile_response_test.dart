import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';

void main() {
  group('ProfileResponse', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = {
        'status': true,
        'data': {
          'id': 1,
          'username': 'testuser',
          'email': 'test@example.com',
          'age': 25,
          'role': 'user',
          'firstName': 'Test',
          'lastName': 'User',
        },
        'message': null,
      };

      // Act
      final response = ProfileResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.data, isNotNull);
      expect(response.data!.id, 1);
      expect(response.data!.username, 'testuser');
      expect(response.data!.email, 'test@example.com');
      expect(response.data!.age, 25);
      expect(response.data!.role, 'user');
      expect(response.data!.firstName, 'Test');
      expect(response.data!.lastName, 'User');
      expect(response.errorMessage, isNull);
    });

    test('fromJson should handle error message', () {
      // Arrange
      final json = {
        'status': false,
        'data': null,
        'error': {'message': 'Profile not found'},
      };

      // Act
      final response = ProfileResponse.fromJson(json);

      // Assert
      expect(response.status, isFalse);
      expect(response.data, isNull);
      expect(response.errorMessage, '{message: Profile not found}');
    });

    test('fromJson should handle missing fields with defaults', () {
      // Arrange
      final json = {
        'status': true,
        'data': {
          'id': null,
          'username': null,
          'email': null,
          'age': null,
          'role': null,
          'firstName': null,
          'lastName': null,
        },
      };

      // Act
      final response = ProfileResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.data, isNotNull);
      expect(response.data!.id, 0);
      expect(response.data!.username, '');
      expect(response.data!.email, '');
      expect(response.data!.age, 0);
      expect(response.data!.role, '');
      expect(response.data!.firstName, '');
      expect(response.data!.lastName, '');
    });
  });

  group('ProfileModel', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = {
        'id': 1,
        'username': 'testuser',
        'email': 'test@example.com',
        'age': 25,
        'role': 'user',
        'firstName': 'Test',
        'lastName': 'User',
      };

      // Act
      final profile = ProfileModel.fromJson(json);

      // Assert
      expect(profile.id, 1);
      expect(profile.username, 'testuser');
      expect(profile.email, 'test@example.com');
      expect(profile.age, 25);
      expect(profile.role, 'user');
      expect(profile.firstName, 'Test');
      expect(profile.lastName, 'User');
    });

    test('fromJson should handle null values with defaults', () {
      // Arrange
      final json = {
        'id': null,
        'username': null,
        'email': null,
        'age': null,
        'role': null,
        'firstName': null,
        'lastName': null,
      };

      // Act
      final profile = ProfileModel.fromJson(json);

      // Assert
      expect(profile.id, 0);
      expect(profile.username, '');
      expect(profile.email, '');
      expect(profile.age, 0);
      expect(profile.role, '');
      expect(profile.firstName, '');
      expect(profile.lastName, '');
    });

    test('toJson and toString should serialize profile fields', () {
      final profile = ProfileModel(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        age: 25,
        role: 'user',
        firstName: 'Test',
        lastName: 'User',
      );

      expect(profile.toJson()['username'], 'testuser');
      expect(profile.toString(), contains('"username":"testuser"'));
    });
  });
}
