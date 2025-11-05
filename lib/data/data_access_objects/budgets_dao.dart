import 'package:drift/drift.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/models/budget.dart' as domain;
import 'package:expense_tracker/models/category.dart';

part 'budgets_dao.g.dart';

@DriftAccessor(tables: [BudgetsTable])
class BudgetsDao extends DatabaseAccessor<AppDatabase>
    with _$BudgetsDaoMixin {
  BudgetsDao(super.db);

  /// Get all budgets
  Future<List<domain.Budget>> getAllBudgets() async {
    final entities = await select(budgetsTable).get();
    return entities.map((e) => _entityToDomain(e)).toList();
  }

  /// Get budget by ID
  Future<domain.Budget?> getBudgetById(String id) async {
    final entity =
        await (select(budgetsTable)..where((b) => b.id.equals(id)))
            .getSingleOrNull();
    return entity != null ? _entityToDomain(entity) : null;
  }

  /// Get budgets for a specific month and year
  Future<List<domain.Budget>> getBudgetsByMonth(int month, int year) async {
    final entities = await (select(budgetsTable)
          ..where((b) => b.month.equals(month) & b.year.equals(year)))
        .get();
    return entities.map((e) => _entityToDomain(e)).toList();
  }

  /// Get budgets for current month
  Future<List<domain.Budget>> getCurrentMonthBudgets() async {
    final now = DateTime.now();
    return getBudgetsByMonth(now.month, now.year);
  }

  /// Insert a new budget
  Future<void> insertBudget(domain.Budget budget) async {
    await into(budgetsTable).insert(
      BudgetsTableCompanion(
        id: Value(budget.id),
        category: Value(budget.category.label),
        monthlyLimit: Value(budget.monthlyLimit),
        month: Value(budget.month),
        year: Value(budget.year),
      ),
    );
  }

  /// Update an existing budget
  Future<bool> updateBudget(domain.Budget budget) async {
    return await update(budgetsTable).replace(
      BudgetsTableCompanion(
        id: Value(budget.id),
        category: Value(budget.category.label),
        monthlyLimit: Value(budget.monthlyLimit),
        month: Value(budget.month),
        year: Value(budget.year),
      ),
    );
  }

  /// Delete a budget
  Future<int> deleteBudget(String id) async {
    return await (delete(budgetsTable)..where((b) => b.id.equals(id))).go();
  }

  /// Convert Drift entity to domain model
  domain.Budget _entityToDomain(BudgetEntity entity) {
    return domain.Budget(
      id: entity.id,
      category: Category.fromString(entity.category),
      monthlyLimit: entity.monthlyLimit,
      month: entity.month,
      year: entity.year,
    );
  }
}
