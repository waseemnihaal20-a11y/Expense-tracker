/// Transaction type: income, expense, or transfer
enum TransactionType {
  income('Income'),
  expense('Expense'),
  transfer('Transfer');

  const TransactionType(this.label);

  final String label;

  /// Parse transaction type from string
  static TransactionType fromString(String value) {
    return TransactionType.values.firstWhere(
      (type) => type.label.toLowerCase() == value.toLowerCase(),
      orElse: () => TransactionType.expense,
    );
  }

  /// Convert to JSON-serializable string
  String toJson() => label;

  /// Parse from JSON
  static TransactionType fromJson(String json) => fromString(json);
}
