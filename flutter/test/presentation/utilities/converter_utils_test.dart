import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/presentation/utilities/converter_utils.dart';

void main() {
  group('ConverterUtils', () {
    test('getValueFromString should return 0 for null input', () {
      // Arrange
      const String? value = null;

      // Act
      final result = ConverterUtils.getValueFromString(value);

      // Assert
      expect(result, equals(0.0));
    });

    test('getValueFromString should return 0 for empty string', () {
      // Arrange
      const value = '';

      // Act
      final result = ConverterUtils.getValueFromString(value);

      // Assert
      expect(result, equals(0.0));
    });

    test('getValueFromString should parse valid number string', () {
      // Arrange
      const value = '123.45';

      // Act
      final result = ConverterUtils.getValueFromString(value);

      // Assert
      expect(result, equals(123.45));
    });

    test('parseIntOrNullFromString should return null for null input', () {
      // Arrange
      const String? value = null;

      // Act
      final result = ConverterUtils.parseIntOrNullFromString(value);

      // Assert
      expect(result, isNull);
    });

    test('parseIntOrNullFromString should return null for empty string', () {
      // Arrange
      const value = '';

      // Act
      final result = ConverterUtils.parseIntOrNullFromString(value);

      // Assert
      expect(result, isNull);
    });

    test('parseIntOrNullFromString should parse valid integer string', () {
      // Arrange
      const value = '42';

      // Act
      final result = ConverterUtils.parseIntOrNullFromString(value);

      // Assert
      expect(result, equals(42));
    });

    test('parseIntOrNullFromString should return null for invalid string', () {
      // Arrange
      const value = 'not_a_number';

      // Act
      final result = ConverterUtils.parseIntOrNullFromString(value);

      // Assert
      expect(result, isNull);
    });

    test('average should return 0 when count is 0', () {
      // Arrange
      const total = '100';
      const count = '0';

      // Act
      final result = ConverterUtils.average(total, count);

      // Assert
      expect(result, equals('0'));
    });

    test('average should calculate correct average', () {
      // Arrange
      const total = '200';
      const count = '4';

      // Act
      final result = ConverterUtils.average(total, count);

      // Assert
      expect(result, equals('50.00'));
    });

    test('average should handle null inputs as 0', () {
      // Arrange
      const String? total = null;
      const String? count = null;

      // Act
      final result = ConverterUtils.average(total, count);

      // Assert
      expect(result, equals('0'));
    });

    test('getTotalPayment should calculate correct total', () {
      // Arrange
      const sumOfAnimalValue = '1000.50';
      const sumOfLotChargeValue = '200.25';

      // Act
      final result = ConverterUtils.getTotalPayment(sumOfAnimalValue, sumOfLotChargeValue);

      // Assert
      expect(result, equals('800.25'));
    });

    test('getTotalPayment should handle null inputs as 0', () {
      // Arrange
      const String? sumOfAnimalValue = null;
      const String? sumOfLotChargeValue = null;

      // Act
      final result = ConverterUtils.getTotalPayment(sumOfAnimalValue, sumOfLotChargeValue);

      // Assert
      expect(result, equals('0.00'));
    });

    test('decodeJwtManual should decode valid JWT token', () {
      // Arrange
      // Create a simple JWT payload: {"user":"test","role":"admin"}
      const header = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'; // {"alg":"HS256","typ":"JWT"}
      const payload = 'eyJ1c2VyIjoidGVzdCIsInJvbGUiOiJhZG1pbiJ9'; // {"user":"test","role":"admin"}
      const signature = 'signature';
      final token = '$header.$payload.$signature';

      // Act
      final result = ConverterUtils.decodeJwtManual(token);

      // Assert
      expect(result['user'], equals('test'));
      expect(result['role'], equals('admin'));
    });

    test('decodeJwtManual should throw exception for invalid token format', () {
      // Arrange
      const invalidToken = 'invalid.token';

      // Act & Assert
      expect(() => ConverterUtils.decodeJwtManual(invalidToken), throwsException);
    });
  });
}