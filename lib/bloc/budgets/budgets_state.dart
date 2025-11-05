import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/budget.dart';

/// Model for budget with spent amount
class BudgetWithSpent extends Equatable {
  final Budget budget;
  final double spent;

  const BudgetWithSpent({
    required this.budget,
    required this.spent,
  });

  /// Calculate spending percentage (0.0 to 1.0+)
  double get percentage => budget.monthlyLimit > 0
      ? spent / budget.monthlyLimit
      : 0.0;

  /// Check if budget is safe (< 70%)
  bool get isSafe => percentage < 0.7;

  /// Check if budget is in warning zone (70-100%)
  bool get isWarning => percentage >= 0.7 && percentage < 1.0;

  /// Check if budget is exceeded (> 100%)
  bool get isExceeded => percentage >= 1.0;

  @override
  List<Object?> get props => [budget, spent];
}

/// Base class for Budgets states
abstract class BudgetsState extends Equatable {
  const BudgetsState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any data is loaded
class BudgetsInitial extends BudgetsState {
  const BudgetsInitial();
}

/// State while loading budgets
class BudgetsLoading extends BudgetsState {
  const BudgetsLoading();
}

/// State when budgets are successfully loaded
class BudgetsLoaded extends BudgetsState {
  final List<BudgetWithSpent> budgets;

  const BudgetsLoaded(this.budgets);

  @override
  List<Object?> get props => [budgets];
}

/// State when an error occurs
class BudgetsError extends BudgetsState {
  final String message;

  const BudgetsError(this.message);

  @override
  List<Object?> get props => [message];
}
