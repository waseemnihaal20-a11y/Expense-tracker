import 'package:flutter/material.dart';

/// Expense and income categories with associated icons and colors
enum Category {
  food('Food', Icons.restaurant, Color(0xFFFF9800)),
  transport('Transport', Icons.directions_car, Color(0xFF2196F3)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF9C27B0)),
  entertainment('Entertainment', Icons.movie, Color(0xFFE91E63)),
  health('Health', Icons.medical_services, Color(0xFF4CAF50)),
  bills('Bills', Icons.receipt_long, Color(0xFFF44336)),
  salary('Salary', Icons.account_balance_wallet, Color(0xFF009688)),
  other('Other', Icons.more_horiz, Color(0xFF9E9E9E));

  const Category(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Parse category from string value
  static Category fromString(String value) {
    return Category.values.firstWhere(
      (category) => category.label.toLowerCase() == value.toLowerCase(),
      orElse: () => Category.other,
    );
  }

  /// Convert category to JSON-serializable string
  String toJson() => label;

  /// Parse category from JSON
  static Category fromJson(String json) => fromString(json);
}
