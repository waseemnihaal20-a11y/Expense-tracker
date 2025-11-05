import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/category.dart';

/// Domain model for monthly category budgets
class Budget extends Equatable {
  final String id;
  final Category category;
  final double monthlyLimit;
  final int month; // 1-12
  final int year;

  const Budget({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    required this.month,
    required this.year,
  });

  /// Create Budget from JSON map
  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      category: Category.fromJson(json['category'] as String),
      monthlyLimit: (json['monthlyLimit'] as num).toDouble(),
      month: json['month'] as int,
      year: json['year'] as int,
    );
  }

  /// Convert Budget to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.toJson(),
      'monthlyLimit': monthlyLimit,
      'month': month,
      'year': year,
    };
  }

  /// Create a copy with modified fields
  Budget copyWith({
    String? id,
    Category? category,
    double? monthlyLimit,
    int? month,
    int? year,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  /// Check if this budget is for the current month
  bool isCurrentMonth() {
    final now = DateTime.now();
    return month == now.month && year == now.year;
  }

  @override
  List<Object?> get props => [id, category, monthlyLimit, month, year];

  @override
  String toString() {
    return 'Budget(id: $id, category: ${category.label}, '
        'limit: $monthlyLimit, month: $month, year: $year)';
  }
}
