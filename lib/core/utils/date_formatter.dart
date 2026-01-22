import 'package:intl/intl.dart';

/// Date formatting utilities
class DateFormatter {
  DateFormatter._();

  /// ISO 8601 date format
  static const String iso8601Format = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";

  /// Standard date format
  static const String standardDateFormat = 'MMM dd, yyyy';

  /// Standard time format
  static const String standardTimeFormat = 'HH:mm:ss';

  /// Standard date and time format
  static const String standardDateTimeFormat = 'MMM dd, yyyy HH:mm:ss';

  /// Format date to ISO 8601 string
  static String toIso8601(DateTime date) {
    return DateFormat(iso8601Format).format(date.toUtc());
  }

  /// Parse ISO 8601 string to DateTime
  static DateTime fromIso8601(String dateString) {
    return DateTime.parse(dateString);
  }

  /// Format date to standard date string
  static String toStandardDate(DateTime date) {
    return DateFormat(standardDateFormat).format(date);
  }

  /// Format time to standard time string
  static String toStandardTime(DateTime date) {
    return DateFormat(standardTimeFormat).format(date);
  }

  /// Format date and time to standard string
  static String toStandardDateTime(DateTime date) {
    return DateFormat(standardDateTimeFormat).format(date);
  }

  /// Get relative time string (e.g., "2 hours ago")
  static String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }
}
