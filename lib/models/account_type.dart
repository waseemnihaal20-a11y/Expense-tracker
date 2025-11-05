import 'package:flutter/material.dart';

/// Types of accounts
enum AccountType {
  cash('Cash', Icons.account_balance_wallet),
  bank('Bank Account', Icons.account_balance),
  creditCard('Credit Card', Icons.credit_card),
  savings('Savings', Icons.savings);

  final String label;
  final IconData icon;

  const AccountType(this.label, this.icon);

  /// Convert string to AccountType
  static AccountType fromString(String value) {
    return AccountType.values.firstWhere(
      (type) => type.label == value,
      orElse: () => AccountType.cash,
    );
  }

  /// Convert to JSON
  String toJson() => label;

  /// Create from JSON
  static AccountType fromJson(String json) => fromString(json);
}
