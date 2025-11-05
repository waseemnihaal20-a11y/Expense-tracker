import 'package:flutter/services.dart';
import 'package:expense_tracker/utils/currency_formatter.dart';

/// Currency input formatter that shows currency symbol and formats as you type
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove non-digit characters except decimal point
    String text = newValue.text.replaceAll(RegExp(r'[^\d.]'), '');
    
    // Handle empty input
    if (text.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Ensure only one decimal point
    final parts = text.split('.');
    if (parts.length > 2) {
      text = '${parts[0]}.${parts.sublist(1).join('')}';
    }

    // Limit decimal places to 2
    if (parts.length == 2 && parts[1].length > 2) {
      text = '${parts[0]}.${parts[1].substring(0, 2)}';
    }

    // Format with currency symbol
    final formatted = CurrencyFormatter.formatInput(text);
    
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
