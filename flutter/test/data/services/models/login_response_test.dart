import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/data/services/models/login_response.dart';

void main() {
  group('LoginResponse', () {
    test('fromJson should parse valid json correctly', () {
      // Arrange
      final json = <String, dynamic>{
        'status': true,
        'data': <String, dynamic>{'token': 'test_token_123'},
        'message': null,
      };

      // Act
      final response = LoginResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.token, 'test_token_123');
      expect(response.errorMessage, isNull);
    });

    test('fromJson should handle error message', () {
      // Arrange
      final json = <String, dynamic>{
        'status': false,
        'data': <String, dynamic>{},
        'error': <String, dynamic>{'message': 'Invalid credentials'},
      };

      // Act
      final response = LoginResponse.fromJson(json);

      // Assert
      expect(response.status, isFalse);
      expect(response.token, '');
      expect(response.errorMessage, '{message: Invalid credentials}');
    });

    test('fromJson should handle missing fields with defaults', () {
      // Arrange
      final json = <String, dynamic>{
        'status': true,
        'data': null,
      };

      // Act
      final response = LoginResponse.fromJson(json);

      // Assert
      expect(response.status, isTrue);
      expect(response.token, '');
      expect(response.errorMessage, isNull);
    });
  });
}
