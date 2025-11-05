import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/budget.dart';

/// Base class for Budgets events
abstract class BudgetsEvent extends Equatable {
  const BudgetsEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load current month budgets
class LoadBudgets extends BudgetsEvent {
  const LoadBudgets();
}

/// Event to add a new budget
class AddBudget extends BudgetsEvent {
  final Budget budget;

  const AddBudget(this.budget);

  @override
  List<Object?> get props => [budget];
}

/// Event to update an existing budget
class UpdateBudget extends BudgetsEvent {
  final Budget budget;

  const UpdateBudget(this.budget);

  @override
  List<Object?> get props => [budget];
}

/// Event to delete a budget
class DeleteBudget extends BudgetsEvent {
  final String id;

  const DeleteBudget(this.id);

  @override
  List<Object?> get props => [id];
}
