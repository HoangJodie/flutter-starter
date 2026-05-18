import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/data/services/models/login_response.dart';
import 'package:flutter_demo/domain/mapper/login/login_data_mapper.dart';

void main() {
  group('LoginDataMapper', () {
    late LoginDataMapper mapper;

    setUp(() {
      mapper = LoginDataMapper();
    });

    test('mapToEntity should map LoginResponse to LoginData correctly', () {
      // Arrange
      final response = LoginResponse(
        status: true,
        token: 'test_token_123',
        errorMessage: null,
      );

      // Act
      final loginData = mapper.mapToEntity(response);

      // Assert
      expect(loginData.success, isTrue);
      expect(loginData.token, equals('test_token_123'));
      expect(loginData.errorMessage, isNull);
    });

    test('mapToEntity should handle failure response', () {
      // Arrange
      final response = LoginResponse(
        status: false,
        token: '',
        errorMessage: 'Invalid credentials',
      );

      // Act
      final loginData = mapper.mapToEntity(response);

      // Assert
      expect(loginData.success, isFalse);
      expect(loginData.token, equals(''));
      expect(loginData.errorMessage, equals('Invalid credentials'));
    });

    test('mapToEntity should handle empty token', () {
      // Arrange
      final response = LoginResponse(
        status: true,
        token: '',
        errorMessage: null,
      );

      // Act
      final loginData = mapper.mapToEntity(response);

      // Assert
      expect(loginData.success, isTrue);
      expect(loginData.token, equals(''));
      expect(loginData.errorMessage, isNull);
    });
  });
}