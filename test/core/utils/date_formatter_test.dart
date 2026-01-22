import 'package:flutter_test/flutter_test.dart';
import 'package:guided/core/utils/date_formatter.dart';

void main() {
  group('DateFormatter Tests', () {
    test('should format date to ISO 8601', () {
      final date = DateTime(2024, 1, 15, 10, 30, 45, 123);
      final formatted = DateFormatter.toIso8601(date);
      expect(formatted, isNotEmpty);
      expect(formatted, contains('2024'));
    });

    test('should parse ISO 8601 string', () {
      final dateString = '2024-01-15T10:30:45.123Z';
      final parsed = DateFormatter.fromIso8601(dateString);
      expect(parsed, isA<DateTime>());
      expect(parsed.year, equals(2024));
      expect(parsed.month, equals(1));
      expect(parsed.day, equals(15));
    });

    test('should format date to standard date', () {
      final date = DateTime(2024, 1, 15);
      final formatted = DateFormatter.toStandardDate(date);
      expect(formatted, isNotEmpty);
      expect(formatted, contains('2024'));
      expect(formatted, contains('15'));
    });

    test('should format time to standard time', () {
      final date = DateTime(2024, 1, 15, 14, 30, 45);
      final formatted = DateFormatter.toStandardTime(date);
      expect(formatted, isNotEmpty);
      expect(formatted, contains('14'));
      expect(formatted, contains('30'));
      expect(formatted, contains('45'));
    });

    test('should format date and time to standard datetime', () {
      final date = DateTime(2024, 1, 15, 14, 30, 45);
      final formatted = DateFormatter.toStandardDateTime(date);
      expect(formatted, isNotEmpty);
      expect(formatted, contains('2024'));
      expect(formatted, contains('14'));
    });

    test('should get relative time for seconds ago', () {
      final date = DateTime.now().subtract(const Duration(seconds: 30));
      final relative = DateFormatter.getRelativeTime(date);
      // Could be 'Just now' or contain 'second' depending on implementation
      expect(relative, isNotEmpty);
    });

    test('should get relative time for minutes ago', () {
      final date = DateTime.now().subtract(const Duration(minutes: 5));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('minute'));
    });

    test('should get relative time for hours ago', () {
      final date = DateTime.now().subtract(const Duration(hours: 3));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('hour'));
    });

    test('should get relative time for days ago', () {
      final date = DateTime.now().subtract(const Duration(days: 2));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('day'));
    });

    test('should get relative time for weeks ago', () {
      final date = DateTime.now().subtract(const Duration(days: 10));
      final relative = DateFormatter.getRelativeTime(date);
      // Could be 'days' or 'week' depending on implementation
      expect(relative, anyOf(contains('day'), contains('week')));
    });

    test('should get relative time for months ago', () {
      final date = DateTime.now().subtract(const Duration(days: 45));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('month'));
    });

    test('should get relative time for years ago', () {
      final date = DateTime.now().subtract(const Duration(days: 400));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('year'));
    });

    test('should handle just now', () {
      final date = DateTime.now();
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, isNotEmpty);
    });

    test('should handle edge case of exactly 1 minute', () {
      final date = DateTime.now().subtract(const Duration(minutes: 1));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('minute'));
    });

    test('should handle edge case of exactly 1 hour', () {
      final date = DateTime.now().subtract(const Duration(hours: 1));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('hour'));
    });

    test('should handle edge case of exactly 1 day', () {
      final date = DateTime.now().subtract(const Duration(days: 1));
      final relative = DateFormatter.getRelativeTime(date);
      expect(relative, contains('day'));
    });

    test('should handle UTC dates', () {
      final utcDate = DateTime.utc(2024, 1, 15, 10, 30);
      final formatted = DateFormatter.toIso8601(utcDate);
      expect(formatted, isNotEmpty);
    });

    test('should handle leap year dates', () {
      final leapDay = DateTime(2024, 2, 29);
      final formatted = DateFormatter.toStandardDate(leapDay);
      expect(formatted, contains('29'));
      expect(formatted, contains('Feb'));
    });

    test('should handle end of year dates', () {
      final endOfYear = DateTime(2024, 12, 31);
      final formatted = DateFormatter.toStandardDate(endOfYear);
      expect(formatted, contains('31'));
      expect(formatted, contains('Dec'));
    });

    test('should handle beginning of year dates', () {
      final startOfYear = DateTime(2024, 1, 1);
      final formatted = DateFormatter.toStandardDate(startOfYear);
      expect(formatted, contains('01'));
      expect(formatted, contains('Jan'));
    });

    test('ISO 8601 round trip should preserve date', () {
      final original = DateTime(2024, 1, 15, 10, 30, 45);
      final formatted = DateFormatter.toIso8601(original);
      final parsed = DateFormatter.fromIso8601(formatted);
      
      // Compare UTC times as formatting converts to UTC
      expect(parsed.year, equals(original.toUtc().year));
      expect(parsed.month, equals(original.toUtc().month));
      expect(parsed.day, equals(original.toUtc().day));
    });
  });
}
