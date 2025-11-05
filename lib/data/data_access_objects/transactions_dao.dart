import 'package:drift/drift.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/models/transaction.dart' as domain;
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';

part 'transactions_dao.g.dart';

@DriftAccessor(tables: [TransactionsTable])
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(AppDatabase db) : super(db);

  /// Get all transactions ordered by date (newest first)
  Future<List<domain.Transaction>> getAllTransactions() async {
    final entities = await (select(transactionsTable)
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)
          ]))
        .get();
    return entities.map(_entityToDomain).toList();
  }

  /// Get transaction by ID
  Future<domain.Transaction?> getTransactionById(String id) async {
    final entity =
        await (select(transactionsTable)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    return entity != null ? _entityToDomain(entity) : null;
  }

  /// Get transactions for a specific month and year
  Future<List<domain.Transaction>> getTransactionsByMonth(
      int month, int year) async {
    final entities = await (select(transactionsTable)
          ..where((t) {
            return t.date.month.equals(month) & t.date.year.equals(year);
          })
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)
          ]))
        .get();
    return entities.map(_entityToDomain).toList();
  }

  /// Get transactions by category
  Future<List<domain.Transaction>> getTransactionsByCategory(
      String category) async {
    final entities = await (select(transactionsTable)
          ..where((t) => t.category.equals(category))
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)
          ]))
        .get();
    return entities.map(_entityToDomain).toList();
  }

  /// Get recent transactions (limited)
  Future<List<domain.Transaction>> getRecentTransactions(int limit) async {
    final entities = await (select(transactionsTable)
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .get();
    return entities.map(_entityToDomain).toList();
  }

  /// Insert a new transaction
  Future<void> insertTransaction(domain.Transaction transaction) async {
    await into(transactionsTable).insert(
      TransactionsTableCompanion(
        id: Value(transaction.id),
        amount: Value(transaction.amount),
        description: Value(transaction.description),
        category: Value(transaction.category.label),
        date: Value(transaction.date),
        type: Value(transaction.type.label),
        fromAccountId: Value(transaction.fromAccountId),
        toAccountId: Value(transaction.toAccountId),
      ),
    );
  }

  /// Update an existing transaction
  Future<bool> updateTransaction(domain.Transaction transaction) async {
    return await update(transactionsTable).replace(
      TransactionsTableCompanion(
        id: Value(transaction.id),
        amount: Value(transaction.amount),
        description: Value(transaction.description),
        category: Value(transaction.category.label),
        date: Value(transaction.date),
        type: Value(transaction.type.label),
        fromAccountId: Value(transaction.fromAccountId),
        toAccountId: transaction.toAccountId != null 
            ? Value(transaction.toAccountId!) 
            : const Value.absent(),
      ),
    );
  }

  /// Delete a transaction
  Future<int> deleteTransaction(String id) async {
    return await (delete(transactionsTable)..where((t) => t.id.equals(id)))
        .go();
  }

  /// Convert Drift entity to domain model
  domain.Transaction _entityToDomain(TransactionEntity entity) {
    return domain.Transaction(
      id: entity.id,
      amount: entity.amount,
      description: entity.description,
      category: Category.fromString(entity.category),
      date: entity.date,
      type: TransactionType.fromString(entity.type),
      fromAccountId: entity.fromAccountId,
      toAccountId: entity.toAccountId,
    );
  }
}
