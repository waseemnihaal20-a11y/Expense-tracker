import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/account_type.dart';

/// Account domain model
class Account extends Equatable {
  final String id;
  final String name;
  final AccountType type;
  final double initialBalance;
  final double currentBalance;
  final bool isPrimary;
  final DateTime createdAt;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    this.currentBalance = 0.0,
    required this.isPrimary,
    required this.createdAt,
  });

  /// Create Account from JSON
  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      name: json['name'] as String,
      type: AccountType.fromString(json['type'] as String),
      initialBalance: (json['initialBalance'] as num).toDouble(),
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
      isPrimary: json['isPrimary'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// Convert Account to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.label,
      'initialBalance': initialBalance,
      'currentBalance': currentBalance,
      'isPrimary': isPrimary,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create a copy with modified fields
  Account copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? initialBalance,
    double? currentBalance,
    bool? isPrimary,
    DateTime? createdAt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      isPrimary: isPrimary ?? this.isPrimary,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, type, initialBalance, currentBalance, isPrimary, createdAt];
}
