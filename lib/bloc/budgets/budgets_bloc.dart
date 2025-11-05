import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/budgets/budgets_event.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/data/repositories/budgets_repository.dart';
import 'package:expense_tracker/data/repositories/transactions_repository.dart';

/// BLoC for managing budgets state
class BudgetsBloc extends Bloc<BudgetsEvent, BudgetsState> {
  final BudgetsRepository _budgetsRepository;
  final TransactionsRepository _transactionsRepository;

  BudgetsBloc(this._budgetsRepository, this._transactionsRepository)
    : super(const BudgetsInitial()) {
    on<LoadBudgets>(_onLoadBudgets);
    on<AddBudget>(_onAddBudget);
    on<UpdateBudget>(_onUpdateBudget);
    on<DeleteBudget>(_onDeleteBudget);
  }

  Future<void> _onLoadBudgets(
    LoadBudgets event,
    Emitter<BudgetsState> emit,
  ) async {
    debugPrint('[BudgetsBloc] Loading budgets...');
    emit(const BudgetsLoading());
    try {
      final now = DateTime.now();
      final budgets = await _budgetsRepository.getBudgetsByMonth(
        now.month,
        now.year,
      );
      debugPrint('[BudgetsBloc] Found ${budgets.length} budgets');

      // Calculate spent amount for each budget
      final budgetsWithSpent = await Future.wait(
        budgets.map((budget) async {
          final spent = await _transactionsRepository.getCategorySpent(
            budget.category.label,
            now.month,
            now.year,
          );
          return BudgetWithSpent(budget: budget, spent: spent);
        }),
      );

      debugPrint(
        '[BudgetsBloc] ✅ Loaded ${budgetsWithSpent.length} budgets with spending data',
      );
      emit(BudgetsLoaded(budgetsWithSpent));
    } catch (e) {
      debugPrint('[BudgetsBloc] ❌ Failed to load budgets: $e');
      emit(BudgetsError('Failed to load budgets: $e'));
    }
  }

  Future<void> _onAddBudget(AddBudget event, Emitter<BudgetsState> emit) async {
    debugPrint(
      '[BudgetsBloc] Adding budget for ${event.budget.category.label}: ${event.budget.monthlyLimit}',
    );
    try {
      await _budgetsRepository.addBudget(event.budget);
      debugPrint('[BudgetsBloc] ✅ Budget added successfully');
      add(const LoadBudgets());
    } catch (e) {
      debugPrint('[BudgetsBloc] ❌ Failed to add budget: $e');
      emit(BudgetsError('Failed to add budget: $e'));
    }
  }

  Future<void> _onUpdateBudget(
    UpdateBudget event,
    Emitter<BudgetsState> emit,
  ) async {
    debugPrint('[BudgetsBloc] Updating budget ID: ${event.budget.id}');
    try {
      await _budgetsRepository.updateBudget(event.budget);
      debugPrint('[BudgetsBloc] ✅ Budget updated successfully');
      add(const LoadBudgets());
    } catch (e) {
      debugPrint('[BudgetsBloc] ❌ Failed to update budget: $e');
      emit(BudgetsError('Failed to update budget: $e'));
    }
  }

  Future<void> _onDeleteBudget(
    DeleteBudget event,
    Emitter<BudgetsState> emit,
  ) async {
    debugPrint('[BudgetsBloc] Deleting budget ID: ${event.id}');
    try {
      await _budgetsRepository.deleteBudget(event.id);
      debugPrint('[BudgetsBloc] ✅ Budget deleted successfully');
      add(const LoadBudgets());
    } catch (e) {
      debugPrint('[BudgetsBloc] ❌ Failed to delete budget: $e');
      emit(BudgetsError('Failed to delete budget: $e'));
    }
  }
}
