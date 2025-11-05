import 'package:equatable/equatable.dart';
import 'package:expense_tracker/models/transaction.dart';

/// Base class for Transactions events
abstract class TransactionsEvent extends Equatable {
  const TransactionsEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all transactions
class LoadTransactions extends TransactionsEvent {
  const LoadTransactions();
}

/// Event to add a new transaction
class AddTransaction extends TransactionsEvent {
  final Transaction transaction;

  const AddTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

/// Event to update an existing transaction
class UpdateTransaction extends TransactionsEvent {
  final Transaction transaction;

  const UpdateTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

/// Event to delete a transaction
class DeleteTransaction extends TransactionsEvent {
  final String id;

  const DeleteTransaction(this.id);

  @override
  List<Object?> get props => [id];
}

/// Event to undo the last delete operation
class UndoDelete extends TransactionsEvent {
  const UndoDelete();
}
