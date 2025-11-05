import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/models/budget.dart';

/// Repository for budget CRUD operations
class BudgetsRepository {
  final AppDatabase _database;

  BudgetsRepository(this._database);

  Future<List<Budget>> getAllBudgets() {
    return _database.budgetsDao.getAllBudgets();
  }

  Future<Budget?> getBudgetById(String id) {
    return _database.budgetsDao.getBudgetById(id);
  }

  Future<List<Budget>> getBudgetsByMonth(int month, int year) {
    return _database.budgetsDao.getBudgetsByMonth(month, year);
  }

  Future<List<Budget>> getCurrentMonthBudgets() {
    return _database.budgetsDao.getCurrentMonthBudgets();
  }

  Future<void> addBudget(Budget budget) {
    return _database.budgetsDao.insertBudget(budget);
  }

  Future<bool> updateBudget(Budget budget) {
    return _database.budgetsDao.updateBudget(budget);
  }

  Future<int> deleteBudget(String id) {
    return _database.budgetsDao.deleteBudget(id);
  }
}
