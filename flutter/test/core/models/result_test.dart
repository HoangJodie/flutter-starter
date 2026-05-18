import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/core/models/result.dart';

void main() {
  group('Result', () {
    group('Success', () {
      test('should hold value correctly', () {
        // Arrange
        const value = 'test_value';

        // Act
        final success = Success<String, String>(value);

        // Assert
        expect(success.value, equals('test_value'));
      });

      test('should be equal when values are equal', () {
        // Arrange
        const success1 = Success<String, String>('test');
        const success2 = Success<String, String>('test');

        // Act & Assert
        expect(success1, equals(success2));
      });

      test('should not be equal when values are different', () {
        // Arrange
        const success1 = Success<String, String>('test1');
        const success2 = Success<String, String>('test2');

        // Act & Assert
        expect(success1, isNot(equals(success2)));
      });
    });

    group('Failure', () {
      test('should hold exception correctly', () {
        // Arrange
        const exception = 'error_message';
        const data = 'additional_data';

        // Act
        final failure = Failure<String, String>(exception, data: data);

        // Assert
        expect(failure.exception, equals('error_message'));
        expect(failure.data, equals('additional_data'));
      });

      test('should have null data when not provided', () {
        // Arrange
        const exception = 'error_message';

        // Act
        final failure = Failure<String, String>(exception);

        // Assert
        expect(failure.exception, equals('error_message'));
        expect(failure.data, isNull);
      });

      test('should be equal when exceptions and data are equal', () {
        // Arrange
        const failure1 = Failure<String, String>('error', data: 'data');
        const failure2 = Failure<String, String>('error', data: 'data');

        // Act & Assert
        expect(failure1, equals(failure2));
      });

      test('should not be equal when exceptions are different', () {
        // Arrange
        const failure1 = Failure<String, String>('error1');
        const failure2 = Failure<String, String>('error2');

        // Act & Assert
        expect(failure1, isNot(equals(failure2)));
      });
    });

    group('Result pattern matching', () {
      test('Success should be instance of Result', () {
        // Arrange
        const success = Success<String, String>('value');

        // Act & Assert
        expect(success, isA<Result<String, String>>());
      });

      test('Failure should be instance of Result', () {
        // Arrange
        const failure = Failure<String, String>('error');

        // Act & Assert
        expect(failure, isA<Result<String, String>>());
      });
    });
  });

  group('ApiError', () {
    test('should hold errorCode correctly', () {
      // Arrange
      const errorCode = 'ERROR_404';

      // Act
      final apiError = ApiError(errorCode);

      // Assert
      expect(apiError.errorCode, equals('ERROR_404'));
    });

    test('should be equal when errorCodes are equal', () {
      // Arrange
      const error1 = ApiError('ERROR_404');
      const error2 = ApiError('ERROR_404');

      // Act & Assert
      expect(error1, equals(error2));
    });

    test('should not be equal when errorCodes are different', () {
      // Arrange
      const error1 = ApiError('ERROR_404');
      const error2 = ApiError('ERROR_500');

      // Act & Assert
      expect(error1, isNot(equals(error2)));
    });
  });
}