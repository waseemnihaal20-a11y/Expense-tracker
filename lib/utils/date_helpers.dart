import 'package:intl/intl.dart';
import 'package:expense_tracker/utils/constants.dart';

/// Date formatting and manipulation helpers
class DateHelpers {
  /// Format date as "MMM dd" (e.g., "Nov 04")
  static String formatShort(DateTime date) {
    return DateFormat(AppConstants.dateFormatShort).format(date);
  }

  /// Format date as "MMMM dd, yyyy" (e.g., "November 04, 2024")
  static String formatLong(DateTime date) {
    return DateFormat(AppConstants.dateFormatLong).format(date);
  }

  /// Format date as "MMMM yyyy" (e.g., "November 2024")
  static String formatMonthYear(DateTime date) {
    return DateFormat(AppConstants.dateFormatMonthYear).format(date);
  }

  /// Check if two dates are the same day
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// Check if date is in current month
  static bool isCurrentMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  /// Get first day of month
  static DateTime getFirstDayOfMonth(int year, int month) {
    return DateTime(year, month, 1);
  }

  /// Get last day of month
  static DateTime getLastDayOfMonth(int year, int month) {
    return DateTime(year, month + 1, 0);
  }

  /// Get month name
  static String getMonthName(int month) {
    return DateFormat.MMMM().format(DateTime(2024, month));
  }

  /// Format time as "hh:mm AM/PM" (e.g., "02:30 PM")
  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }
}
