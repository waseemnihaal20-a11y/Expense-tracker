import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:expense_tracker/data/data_access_objects/accounts_dao.dart';
import 'package:expense_tracker/data/data_access_objects/budgets_dao.dart';
import 'package:expense_tracker/data/data_access_objects/transactions_dao.dart';

part 'app_database.g.dart';

/// Drift table for accounts
@DataClassName('AccountEntity')
class AccountsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  RealColumn get initialBalance => real()();
  RealColumn get currentBalance => real().withDefault(const Constant(0.0))();
  BoolColumn get isPrimary => boolean()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for transactions
@DataClassName('TransactionEntity')
class TransactionsTable extends Table {
  TextColumn get id => text()();
  RealColumn get amount => real()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get type => text()();
  TextColumn get fromAccountId => text()();
  TextColumn get toAccountId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for budgets
@DataClassName('BudgetEntity')
class BudgetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  RealColumn get monthlyLimit => real()();
  IntColumn get month => integer()();
  IntColumn get year => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [AccountsTable, TransactionsTable, BudgetsTable],
  daos: [AccountsDao, TransactionsDao, BudgetsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 3) {
        // Add currentBalance column to existing accounts
        await migrator.addColumn(
          accountsTable,
          accountsTable.currentBalance as GeneratedColumn,
        );
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'expense_tracker_db');
  }
}
