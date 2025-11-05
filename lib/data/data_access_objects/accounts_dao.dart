import 'package:drift/drift.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/models/account.dart' as domain;
import 'package:expense_tracker/models/account_type.dart';

part 'accounts_dao.g.dart';

@DriftAccessor(tables: [AccountsTable])
class AccountsDao extends DatabaseAccessor<AppDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.db);

  /// Get all accounts
  Future<List<domain.Account>> getAllAccounts() async {
    final entities = await select(accountsTable).get();
    return entities.map((e) => _entityToDomain(e)).toList();
  }

  /// Get account by ID
  Future<domain.Account?> getAccountById(String id) async {
    final entity = await (select(
      accountsTable,
    )..where((a) => a.id.equals(id))).getSingleOrNull();
    return entity != null ? _entityToDomain(entity) : null;
  }

  /// Get primary account
  Future<domain.Account?> getPrimaryAccount() async {
    final entity = await (select(
      accountsTable,
    )..where((a) => a.isPrimary.equals(true))).getSingleOrNull();
    return entity != null ? _entityToDomain(entity) : null;
  }

  /// Get account count
  Future<int> getAccountCount() async {
    final count = await accountsTable.count().getSingle();
    return count;
  }

  /// Insert a new account
  Future<void> insertAccount(domain.Account account) async {
    await into(accountsTable).insert(
      AccountsTableCompanion(
        id: Value(account.id),
        name: Value(account.name),
        type: Value(account.type.label),
        initialBalance: Value(account.initialBalance),
        currentBalance: Value(account.currentBalance),
        isPrimary: Value(account.isPrimary),
        createdAt: Value(account.createdAt),
      ),
    );
  }

  /// Update an existing account
  Future<bool> updateAccount(domain.Account account) async {
    return await update(accountsTable).replace(
      AccountsTableCompanion(
        id: Value(account.id),
        name: Value(account.name),
        type: Value(account.type.label),
        initialBalance: Value(account.initialBalance),
        currentBalance: Value(account.currentBalance),
        isPrimary: Value(account.isPrimary),
        createdAt: Value(account.createdAt),
      ),
    );
  }

  /// Delete an account
  Future<int> deleteAccount(String id) async {
    return await (delete(accountsTable)..where((a) => a.id.equals(id))).go();
  }

  /// Unset all accounts as non-primary
  Future<void> unsetAllPrimary() async {
    await (update(accountsTable)..where((a) => a.isPrimary.equals(true))).write(
      const AccountsTableCompanion(isPrimary: Value(false)),
    );
  }

  /// Update account balance (optimized - only updates balance field)
  Future<void> updateAccountBalance(String accountId, double newBalance) async {
    await (update(accountsTable)..where((a) => a.id.equals(accountId))).write(
      AccountsTableCompanion(currentBalance: Value(newBalance)),
    );
  }

  /// Convert Drift entity to domain model
  domain.Account _entityToDomain(AccountEntity entity) {
    return domain.Account(
      id: entity.id,
      name: entity.name,
      type: AccountType.fromString(entity.type),
      initialBalance: entity.initialBalance,
      currentBalance: entity.currentBalance,
      isPrimary: entity.isPrimary,
      createdAt: entity.createdAt,
    );
  }
}
