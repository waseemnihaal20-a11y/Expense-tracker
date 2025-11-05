import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/transaction.dart';

/// Base class for Transactions states
abstract class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any data is loaded
class TransactionsInitial extends TransactionsState {
  const TransactionsInitial();
}

/// State while loading transactions
class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

/// State when transactions are successfully loaded
class TransactionsLoaded extends TransactionsState {
  final List<Transaction> transactions;

  const TransactionsLoaded(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

/// State when an error occurs
class TransactionsError extends TransactionsState {
  final String message;

  const TransactionsError(this.message);

  @override
  List<Object?> get props => [message];
}
