import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:flutter_demo/domain/mapper/profile/profile_mapper.dart';

void main() {
  group('ProfileMapper', () {
    late ProfileMapper mapper;

    setUp(() {
      mapper = ProfileMapper();
    });

    test('mapToEntity should map ProfileModel to ProfileEntity correctly', () {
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

      // Act
      final profileEntity = mapper.mapToEntity(profileModel);

      // Assert
      expect(profileEntity.id, equals(1));
      expect(profileEntity.username, equals('testuser'));
      expect(profileEntity.email, equals('test@example.com'));
      expect(profileEntity.age, equals(25));
      expect(profileEntity.role, equals('user'));
      expect(profileEntity.firstName, equals('Test'));
      expect(profileEntity.lastName, equals('User'));
    });

    test('mapToEntity should handle all fields mapping', () {
      // Arrange
      final profileModel = ProfileModel(
        id: 100,
        username: 'anotheruser',
        email: 'another@example.com',
        age: 30,
        role: 'admin',
        firstName: 'Another',
        lastName: 'User',
      );

      // Act
      final profileEntity = mapper.mapToEntity(profileModel);

      // Assert
      expect(profileEntity.id, equals(100));
      expect(profileEntity.username, equals('anotheruser'));
      expect(profileEntity.email, equals('another@example.com'));
      expect(profileEntity.age, equals(30));
      expect(profileEntity.role, equals('admin'));
      expect(profileEntity.firstName, equals('Another'));
      expect(profileEntity.lastName, equals('User'));
    });
  });
}