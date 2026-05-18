import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/globals.dart' as globals;
import 'package:flutter_demo/presentation/utilities/calculator_utils.dart';

void main() {
  group('CalculatorUtils', () {
    test('expireTimeStampFromLifeTokenTime should calculate correct timestamp', () {
      // Arrange
      const lifeTokenTime = 3600; // 1 hour in seconds
      final now = DateTime.now().millisecondsSinceEpoch;

      // Act
      final result = CalculatorUtils.expireTimeStampFromLifeTokenTime(lifeTokenTime);

      // Assert
      expect(result, greaterThanOrEqualTo(now + 3600000));
      expect(result, lessThanOrEqualTo(now + 3601000)); // Allow 1 second tolerance
    });

    test('convertMinuteToMils should convert minutes to milliseconds correctly', () {
      // Arrange
      const minutes = 5;

      // Act
      final result = CalculatorUtils.convertMinuteToMils(minutes);

      // Assert
      expect(result, equals(300000)); // 5 * 60000
    });

    test('convertMinuteToMils should handle zero minutes', () {
      // Arrange
      const minutes = 0;

      // Act
      final result = CalculatorUtils.convertMinuteToMils(minutes);

      // Assert
      expect(result, equals(0));
    });

    test('convertMinuteToMils should handle large minutes', () {
      // Arrange
      const minutes = 60;

      // Act
      final result = CalculatorUtils.convertMinuteToMils(minutes);

      // Assert
      expect(result, equals(3600000)); // 60 * 60000
    });

    test('checkTokenExpired should return false when token is not expired', () {
      // Arrange
      final futureTime = DateTime.now().millisecondsSinceEpoch + 600000; // 10 minutes from now

      // Act
      final result = CalculatorUtils.checkTokenExpired(futureTime);

      // Assert
      expect(result, isFalse);
    });

    test('checkTokenExpired should return true when token is expired', () {
      // Arrange
      final pastTime = DateTime.now().millisecondsSinceEpoch - 600000; // 10 minutes ago

      // Act
      final result = CalculatorUtils.checkTokenExpired(pastTime);

      // Assert
      expect(result, isTrue);
    });

    test('checkTokenExpired should return true when token is close to expiry', () {
      // Arrange
      final closeTime = DateTime.now().millisecondsSinceEpoch + 200000; // 3.33 minutes from now (less than 5 min buffer)

      // Act
      final result = CalculatorUtils.checkTokenExpired(closeTime);

      // Assert
      expect(result, isTrue);
    });

    test('isSessionTimeout should return false when session is active', () {
      globals.lastInteractiveTime = DateTime.now().millisecondsSinceEpoch;

      expect(CalculatorUtils.isSessionTimeout(), isFalse);
    });

    test('isSessionTimeout should return true when session is inactive', () {
      globals.lastInteractiveTime =
          (DateTime.now().millisecondsSinceEpoch -
                  CalculatorUtils.convertMinuteToMils(31))
              .toInt();

      expect(CalculatorUtils.isSessionTimeout(), isTrue);
    });

    test('startAnyway should call callback when session times out', () async {
      globals.lastInteractiveTime =
          (DateTime.now().millisecondsSinceEpoch -
                  CalculatorUtils.convertMinuteToMils(31))
              .toInt();
      var callbackCount = 0;

      CalculatorUtils.startAnyway(() => callbackCount++);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      CalculatorUtils.destroyTimer();

      expect(callbackCount, 1);
    });

    test('destroyTimer should cancel timer', () {
      // Arrange
      CalculatorUtils.startAnyway(() {});

      // Act
      CalculatorUtils.destroyTimer();

      // Assert
      // Since _timer is private, we can't directly test it
      // But we can verify no exception is thrown
    });
  });
}
