import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/transaction_type.dart';
import 'package:expense_tracker/data/repositories/accounts_repository.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Repository for transaction CRUD operations
class TransactionsRepository {
  final AppDatabase _database;
  final AccountsRepository _accountsRepository;

  TransactionsRepository(this._database, this._accountsRepository);

  Future<List<Transaction>> getAllTransactions() {
    return _database.transactionsDao.getAllTransactions();
  }

  Future<Transaction?> getTransactionById(String id) {
    return _database.transactionsDao.getTransactionById(id);
  }

  Future<List<Transaction>> getTransactionsByMonth(int month, int year) {
    return _database.transactionsDao.getTransactionsByMonth(month, year);
  }

  Future<List<Transaction>> getTransactionsByCategory(String category) {
    return _database.transactionsDao.getTransactionsByCategory(category);
  }

  Future<List<Transaction>> getRecentTransactions(int limit) {
    return _database.transactionsDao.getRecentTransactions(limit);
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _database.transactionsDao.insertTransaction(transaction);
    
    // Update account balance
    if (transaction.type == TransactionType.income) {
      // Income: add to account
      await _accountsRepository.adjustAccountBalance(
        transaction.fromAccountId,
        transaction.amount,
      );
    } else if (transaction.type == TransactionType.expense) {
      // Expense: subtract from account
      await _accountsRepository.adjustAccountBalance(
        transaction.fromAccountId,
        -transaction.amount,
      );
    } else if (transaction.type == TransactionType.transfer) {
      // Transfer: subtract from source, add to destination
      await _accountsRepository.adjustAccountBalance(
        transaction.fromAccountId,
        -transaction.amount,
      );
      if (transaction.toAccountId != null) {
        await _accountsRepository.adjustAccountBalance(
          transaction.toAccountId!,
          transaction.amount,
        );
      }
    }
  }

  Future<bool> updateTransaction(Transaction transaction) async {
    // Get old transaction to reverse its balance effects
    final oldTransaction = await getTransactionById(transaction.id);
    
    // Update the transaction
    final result = await _database.transactionsDao.updateTransaction(transaction);
    
    if (result && oldTransaction != null) {
      // Reverse old transaction effects
      if (oldTransaction.type == TransactionType.income) {
        await _accountsRepository.adjustAccountBalance(
          oldTransaction.fromAccountId,
          -oldTransaction.amount,
        );
      } else if (oldTransaction.type == TransactionType.expense) {
        await _accountsRepository.adjustAccountBalance(
          oldTransaction.fromAccountId,
          oldTransaction.amount,
        );
      } else if (oldTransaction.type == TransactionType.transfer) {
        await _accountsRepository.adjustAccountBalance(
          oldTransaction.fromAccountId,
          oldTransaction.amount,
        );
        if (oldTransaction.toAccountId != null) {
          await _accountsRepository.adjustAccountBalance(
            oldTransaction.toAccountId!,
            -oldTransaction.amount,
          );
        }
      }
      
      // Apply new transaction effects
      if (transaction.type == TransactionType.income) {
        await _accountsRepository.adjustAccountBalance(
          transaction.fromAccountId,
          transaction.amount,
        );
      } else if (transaction.type == TransactionType.expense) {
        await _accountsRepository.adjustAccountBalance(
          transaction.fromAccountId,
          -transaction.amount,
        );
      } else if (transaction.type == TransactionType.transfer) {
        await _accountsRepository.adjustAccountBalance(
          transaction.fromAccountId,
          -transaction.amount,
        );
        if (transaction.toAccountId != null) {
          await _accountsRepository.adjustAccountBalance(
            transaction.toAccountId!,
            transaction.amount,
          );
        }
      }
    }
    
    return result;
  }

  Future<int> deleteTransaction(String id) async {
    // Get transaction to reverse its balance effects
    final transaction = await getTransactionById(id);
    
    if (transaction != null) {
      // Reverse transaction effects
      if (transaction.type == TransactionType.income) {
        // Reverse income: subtract from account
        await _accountsRepository.adjustAccountBalance(
          transaction.fromAccountId,
          -transaction.amount,
        );
      } else if (transaction.type == TransactionType.expense) {
        // Reverse expense: add back to account
        await _accountsRepository.adjustAccountBalance(
          transaction.fromAccountId,
          transaction.amount,
        );
      } else if (transaction.type == TransactionType.transfer) {
        // Reverse transfer: add back to source, subtract from destination
        await _accountsRepository.adjustAccountBalance(
          transaction.fromAccountId,
          transaction.amount,
        );
        if (transaction.toAccountId != null) {
          await _accountsRepository.adjustAccountBalance(
            transaction.toAccountId!,
            -transaction.amount,
          );
        }
      }
    }
    
    return await _database.transactionsDao.deleteTransaction(id);
  }

  /// Calculate total balance (income - expenses from transactions only)
  /// Note: Initial balances are now tracked as transactions, so we don't add account.initialBalance
  Future<double> calculateBalance() async {
    debugPrint('[TransactionsRepository] Calculating balance...');

    // Sum all transactions: income (+) and expenses (-)
    final transactions = await getAllTransactions();
    double totalBalance = transactions.fold<double>(0.0, (
      double sum,
      transaction,
    ) {
      return sum +
          (transaction.type == TransactionType.income
              ? transaction.amount
              : -transaction.amount);
    });
    debugPrint(
      '[TransactionsRepository] Total balance from transactions: $totalBalance',
    );

    return totalBalance;
  }

  /// Get expense breakdown by category for a specific month
  Future<Map<String, double>> getExpensesByCategory(int month, int year) async {
    final transactions = await getTransactionsByMonth(month, year);
    final expenses = transactions
        .where((t) => t.type.label == 'Expense')
        .toList();

    final Map<String, double> breakdown = {};
    for (final transaction in expenses) {
      final category = transaction.category.label;
      breakdown[category] = (breakdown[category] ?? 0.0) + transaction.amount;
    }

    return breakdown;
  }

  /// Get total spent in a category for a specific month
  Future<double> getCategorySpent(String category, int month, int year) async {
    final transactions = await getTransactionsByMonth(month, year);
    final expenses = transactions
        .where(
          (t) =>
              t.category.label == category && t.type == TransactionType.expense,
        )
        .toList();

    return expenses.fold<double>(0.0, (double sum, t) => sum + t.amount);
  }
}
