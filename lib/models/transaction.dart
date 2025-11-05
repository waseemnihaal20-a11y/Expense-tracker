import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';

/// Domain model for financial transactions
class Transaction extends Equatable {
  final String id;
  final double amount;
  final String description;
  final Category category;
  final DateTime date;
  final TransactionType type;
  final String fromAccountId;
  final String? toAccountId; // Only for transfers

  const Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
    required this.type,
    required this.fromAccountId,
    this.toAccountId,
  });

  /// Create Transaction from JSON map
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      category: Category.fromJson(json['category'] as String),
      date: DateTime.parse(json['date'] as String),
      type: TransactionType.fromJson(json['type'] as String),
      fromAccountId: json['fromAccountId'] as String,
      toAccountId: json['toAccountId'] as String?,
    );
  }

  /// Convert Transaction to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'category': category.toJson(),
      'date': date.toIso8601String(),
      'type': type.toJson(),
      'fromAccountId': fromAccountId,
      'toAccountId': toAccountId,
    };
  }

  /// Create a copy with modified fields
  Transaction copyWith({
    String? id,
    double? amount,
    String? description,
    Category? category,
    DateTime? date,
    TransactionType? type,
    String? fromAccountId,
    String? toAccountId,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      type: type ?? this.type,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
    );
  }

  @override
  List<Object?> get props => [id, amount, description, category, date, type, fromAccountId, toAccountId];

  @override
  String toString() {
    return 'Transaction(id: $id, amount: $amount, description: $description, '
        'category: ${category.label}, date: $date, type: ${type.label}, '
        'fromAccountId: $fromAccountId, toAccountId: $toAccountId)';
  }
}
