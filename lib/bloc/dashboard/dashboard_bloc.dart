import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_event.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_state.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/data/repositories/budgets_repository.dart';
import 'package:expense_tracker/data/repositories/transactions_repository.dart';
import 'package:expense_tracker/utils/constants.dart';

/// BLoC for managing dashboard state
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final TransactionsRepository _transactionsRepository;
  final BudgetsRepository _budgetsRepository;

  DashboardBloc(this._transactionsRepository, this._budgetsRepository)
    : super(const DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<RefreshDashboard>(_onRefreshDashboard);
  }

  Future<void> _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    await _loadDashboardData(emit);
  }

  Future<void> _onRefreshDashboard(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadDashboardData(emit);
  }

  Future<void> _loadDashboardData(Emitter<DashboardState> emit) async {
    debugPrint('[DashboardBloc] Loading dashboard data...');
    try {
      final now = DateTime.now();

      // Load balance
      final balance = await _transactionsRepository.calculateBalance();
      debugPrint('[DashboardBloc] Balance: $balance');

      // Load recent transactions
      final recentTransactions = await _transactionsRepository
          .getRecentTransactions(AppConstants.recentTransactionsLimit);
      debugPrint(
        '[DashboardBloc] Recent transactions: ${recentTransactions.length}',
      );

      // Load expenses by category (current month)
      final expensesMap = await _transactionsRepository.getExpensesByCategory(
        now.month,
        now.year,
      );
      final expensesByCategory =
          expensesMap.entries
              .map((e) => CategoryExpense(category: e.key, amount: e.value))
              .toList()
            ..sort((a, b) => b.amount.compareTo(a.amount));

      // Load budget alerts (budgets in warning or exceeded state)
      debugPrint('[DashboardBloc] Loading budget alerts...');
      final budgets = await _budgetsRepository.getBudgetsByMonth(
        now.month,
        now.year,
      );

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

      // Filter to show only warning/exceeded budgets
      final budgetAlerts =
          budgetsWithSpent.where((b) => b.isWarning || b.isExceeded).toList()
            ..sort((a, b) => b.percentage.compareTo(a.percentage));

      debugPrint('[DashboardBloc] ✅ Dashboard loaded successfully');
      emit(
        DashboardLoaded(
          balance: balance,
          recentTransactions: recentTransactions,
          expensesByCategory: expensesByCategory,
          budgetAlerts: budgetAlerts,
        ),
      );
    } catch (e) {
      debugPrint('[DashboardBloc] ❌ Failed to load dashboard: $e');
      emit(DashboardError('Failed to load dashboard: $e'));
    }
  }
}
