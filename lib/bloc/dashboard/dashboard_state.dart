import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';

/// Model for category expense data
class CategoryExpense extends Equatable {
  final String category;
  final double amount;

  const CategoryExpense({
    required this.category,
    required this.amount,
  });

  @override
  List<Object?> get props => [category, amount];
}

/// Base class for Dashboard states
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any data is loaded
class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// State while loading dashboard data
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// State when dashboard data is successfully loaded
class DashboardLoaded extends DashboardState {
  final double balance;
  final List<Transaction> recentTransactions;
  final List<CategoryExpense> expensesByCategory;
  final List<BudgetWithSpent> budgetAlerts;

  const DashboardLoaded({
    required this.balance,
    required this.recentTransactions,
    required this.expensesByCategory,
    required this.budgetAlerts,
  });

  @override
  List<Object?> get props => [
        balance,
        recentTransactions,
        expensesByCategory,
        budgetAlerts,
      ];
}

/// State when an error occurs
class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
