import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/transaction.dart' as model;
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';
import 'package:uuid/uuid.dart';

/// Repository for account operations
class AccountsRepository {
  final AppDatabase _database;

  AccountsRepository(this._database);

  /// Get all accounts
  Future<List<Account>> getAllAccounts() async {
    return await _database.accountsDao.getAllAccounts();
  }

  /// Get account by ID
  Future<Account?> getAccountById(String id) async {
    return await _database.accountsDao.getAccountById(id);
  }

  /// Get primary account
  Future<Account?> getPrimaryAccount() async {
    return await _database.accountsDao.getPrimaryAccount();
  }

  /// Get account count
  Future<int> getAccountCount() async {
    return await _database.accountsDao.getAccountCount();
  }

  /// Add new account
  Future<void> addAccount(Account account) async {
    // If this account is primary, unset all others
    if (account.isPrimary) {
      await _database.accountsDao.unsetAllPrimary();
    }

    // Set current balance equal to initial balance
    final accountWithBalance = account.copyWith(
      currentBalance: account.initialBalance,
    );
    await _database.accountsDao.insertAccount(accountWithBalance);

    // Create initial balance transaction if balance > 0
    if (account.initialBalance > 0) {
      final transaction = model.Transaction(
        id: const Uuid().v4(),
        amount: account.initialBalance,
        description: 'Initial Balance',
        category: Category.other,
        date: account.createdAt,
        type: TransactionType.income,
        fromAccountId: account.id,
        toAccountId: null,
      );
      await _database.transactionsDao.insertTransaction(transaction);
    }
  }

  /// Update account
  Future<void> updateAccount(
    Account account, {
    Account? previousAccount,
  }) async {
    // If this account is primary, unset all others
    if (account.isPrimary) {
      await _database.accountsDao.unsetAllPrimary();
    }
    await _database.accountsDao.updateAccount(account);

    // Create balance adjustment transaction if balance increased
    if (previousAccount != null) {
      final balanceDiff =
          account.initialBalance - previousAccount.initialBalance;
      if (balanceDiff > 0) {
        final transaction = model.Transaction(
          id: const Uuid().v4(),
          amount: balanceDiff,
          description: 'Balance Adjustment',
          category: Category.other,
          date: DateTime.now(),
          type: TransactionType.income,
          fromAccountId: account.id,
          toAccountId: null,
        );
        await _database.transactionsDao.insertTransaction(transaction);
      }
    }
  }

  /// Delete account
  Future<void> deleteAccount(String id) async {
    final account = await getAccountById(id);
    if (account == null) return;

    await _database.accountsDao.deleteAccount(id);

    // If deleted account was primary, make another one primary
    if (account.isPrimary) {
      final remainingAccounts = await getAllAccounts();
      if (remainingAccounts.isNotEmpty) {
        final newPrimary = remainingAccounts.first.copyWith(isPrimary: true);
        await updateAccount(newPrimary);
      }
    }
  }

  /// Adjust account balance by amount (positive to add, negative to subtract)
  Future<void> adjustAccountBalance(String accountId, double amount) async {
    final account = await getAccountById(accountId);
    if (account == null) return;

    final newBalance = account.currentBalance + amount;
    await _database.accountsDao.updateAccountBalance(accountId, newBalance);
  }

  /// Recalculate and store account balance (used for migration or data repair)
  /// Note: Initial balance is now tracked as a transaction, so we start from 0
  Future<void> recalculateAccountBalance(String accountId) async {
    final account = await getAccountById(accountId);
    if (account == null) return;

    final transactions = await _database.transactionsDao.getAllTransactions();

    double balance =
        0.0; // Start from zero since initial balance is a transaction

    for (final transaction in transactions) {
      if (transaction.fromAccountId == accountId) {
        // Income: money coming in to this account
        // Expense: money going out from this account
        if (transaction.type == TransactionType.income) {
          balance += transaction.amount;
        } else {
          balance -= transaction.amount;
        }
      }
      if (transaction.toAccountId == accountId) {
        // Transfer: money coming in (transfers)
        balance += transaction.amount;
      }
    }

    await _database.accountsDao.updateAccountBalance(accountId, balance);
  }
}
