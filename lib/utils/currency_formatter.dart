import 'package:intl/intl.dart';
import 'package:expense_tracker/utils/constants.dart';

/// Currency formatting utilities
class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  /// Format amount as currency with symbol (e.g., "$123.45")
  static String format(double amount) {
    return _formatter.format(amount);
  }

  /// Format amount as compact currency (e.g., "$1.2K")
  static String formatCompact(double amount) {
    if (amount >= 1000000) {
      return '${AppConstants.currencySymbol}${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${AppConstants.currencySymbol}${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return format(amount);
    }
  }

  /// Format amount without symbol (e.g., "123.45")
  static String formatWithoutSymbol(double amount) {
    return amount.toStringAsFixed(2);
  }

  /// Format input text with currency symbol (e.g., "$123")
  static String formatInput(String text) {
    if (text.isEmpty) return '';
    return '${AppConstants.currencySymbol}$text';
  }
}
