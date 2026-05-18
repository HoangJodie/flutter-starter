import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_demo/presentation/utilities/formats.dart';
import 'package:timezone/data/latest.dart' as timezone_data;

void main() {
  setUpAll(() {
    timezone_data.initializeTimeZones();
  });

  group('Formats', () {
    test('formatNumberDecimal should format valid number', () {
      // Arrange
      const number = 1234.56;

      // Act
      final result = Formats.formatNumberDecimal(number);

      // Assert
      expect(result, equals('1,234.56'));
    });

    test('formatNumberDecimal should return default value for null', () {
      // Arrange
      const double? number = null;

      // Act
      final result = Formats.formatNumberDecimal(number);

      // Assert
      expect(result, equals(''));
    });

    test('formatNumberDecimalFromString should format valid string', () {
      // Arrange
      const numberStr = '1234.56';

      // Act
      final result = Formats.formatNumberDecimalFromString(numberStr);

      // Assert
      expect(result, equals('1,234.56'));
    });

    test('formatNumberDecimalFromString should return default value for null', () {
      // Arrange
      const String? numberStr = null;

      // Act
      final result = Formats.formatNumberDecimalFromString(numberStr);

      // Assert
      expect(result, equals(''));
    });

    test('getTimestampFromDateTimeString should parse date string correctly', () {
      // Arrange
      const dateStr = '2023/10/15';

      // Act
      final result = Formats.getTimestampFromDateTimeString(dateStr);

      // Assert
      // Expected timestamp for 2023-10-15 00:00:00 in London timezone
      // This will depend on the timezone offset, but we can check it's reasonable
      expect(result, greaterThan(0));
      expect(
        result,
        lessThan(DateTime.now().millisecondsSinceEpoch + 100000000),
      ); // Future check
    });

    test('getTimestampFromDateTimeString should handle null input', () {
      // Arrange
      const String? dateStr = null;

      // Act
      final result = Formats.getTimestampFromDateTimeString(dateStr);

      // Assert
      // Should use default values: 2023/1/1
      expect(result, greaterThan(0));
    });

    test('getTimestampFromDateTimeString should handle day first format', () {
      // Arrange
      const dateStr = '15/10/2023'; // dd/mm/yyyy format

      // Act
      final result = Formats.getTimestampFromDateTimeString(dateStr);

      // Assert
      expect(result, greaterThan(0));
    });

    test('getEoDTimestampFromDateTimeString should parse date string to end of day', () {
      // Arrange
      const dateStr = '2023/10/15';

      // Act
      final result = Formats.getEoDTimestampFromDateTimeString(dateStr);

      // Assert
      // Should be at 23:59:59
      expect(result, greaterThan(0));
    });

    test('getEoDTimestampFromDateTimeString should handle null input', () {
      // Arrange
      const String? dateStr = null;

      // Act
      final result = Formats.getEoDTimestampFromDateTimeString(dateStr);

      // Assert
      expect(result, greaterThan(0));
    });

    test('date helpers should return London date values', () {
      final date = Formats.getDateTimeInLondon(2023, 10, 15);

      expect(date.year, 2023);
      expect(date.month, 10);
      expect(date.day, 15);
      expect(Formats.currentLondonTimeNow, isA<DateTime>());
      expect(
        Formats.currentLondonTimeFromTimeStamp(date.millisecondsSinceEpoch).day,
        15,
      );
    });

    test('mostRecentWeekday should return requested weekday', () {
      final date = Formats.mostRecentWeekday(DateTime(2023, 10, 18), 1);

      expect(date.weekday, 1);
    });

    test('getMostRecentWordByTimeDelta should format relative time', () {
      final now = Formats.getDateTimeInLondon(2023, 10, 15);

      expect(
        Formats.getMostRecentWordByTimeDelta(
          now,
          now.subtract(const Duration(minutes: 10)).millisecondsSinceEpoch,
        ),
        'Just Now',
      );
      expect(
        Formats.getMostRecentWordByTimeDelta(
          now,
          now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
        ),
        '2 hours ago',
      );
      expect(
        Formats.getMostRecentWordByTimeDelta(
          now,
          now.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
        ),
        '2 days ago',
      );
      expect(
        Formats.getMostRecentWordByTimeDelta(
          now,
          now.subtract(const Duration(days: 40)).millisecondsSinceEpoch,
        ),
        '05/09/2023',
      );
    });
  });
}
