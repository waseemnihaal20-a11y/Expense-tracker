import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_event.dart';
import 'package:expense_tracker/bloc/transactions/transactions_state.dart';
import 'package:expense_tracker/data/repositories/transactions_repository.dart';
import 'package:expense_tracker/models/transaction.dart';

/// BLoC for managing transactions state
class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  final TransactionsRepository _repository;
  Transaction? _lastDeletedTransaction;

  TransactionsBloc(this._repository) : super(const TransactionsInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<UndoDelete>(_onUndoDelete);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionsState> emit,
  ) async {
    debugPrint('[TransactionsBloc] Loading transactions...');
    emit(const TransactionsLoading());
    try {
      final transactions = await _repository.getAllTransactions();
      debugPrint(
        '[TransactionsBloc] ✅ Loaded ${transactions.length} transactions',
      );
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      debugPrint('[TransactionsBloc] ❌ Failed to load transactions: $e');
      emit(TransactionsError('Failed to load transactions: $e'));
    }
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionsState> emit,
  ) async {
    debugPrint(
      '[TransactionsBloc] Adding transaction: ${event.transaction.description} - ${event.transaction.amount}',
    );
    try {
      await _repository.addTransaction(event.transaction);
      final transactions = await _repository.getAllTransactions();
      debugPrint(
        '[TransactionsBloc] ✅ Transaction added successfully. Total: ${transactions.length}',
      );
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      debugPrint('[TransactionsBloc] ❌ Failed to add transaction: $e');
      emit(TransactionsError('Failed to add transaction: $e'));
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<TransactionsState> emit,
  ) async {
    debugPrint(
      '[TransactionsBloc] Updating transaction ID: ${event.transaction.id}',
    );
    debugPrint(
      '[TransactionsBloc] New values - Amount: ${event.transaction.amount}, Description: ${event.transaction.description}',
    );
    try {
      await _repository.updateTransaction(event.transaction);
      final transactions = await _repository.getAllTransactions();
      debugPrint(
        '[TransactionsBloc] ✅ Transaction updated successfully. Total: ${transactions.length}',
      );
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      debugPrint('[TransactionsBloc] ❌ Failed to update transaction: $e');
      emit(TransactionsError('Failed to update transaction: $e'));
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionsState> emit,
  ) async {
    debugPrint('[TransactionsBloc] Deleting transaction ID: ${event.id}');
    try {
      // Store for undo functionality
      _lastDeletedTransaction = await _repository.getTransactionById(event.id);

      await _repository.deleteTransaction(event.id);
      final transactions = await _repository.getAllTransactions();
      debugPrint(
        '[TransactionsBloc] ✅ Transaction deleted successfully. Total: ${transactions.length}',
      );
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      debugPrint('[TransactionsBloc] ❌ Failed to delete transaction: $e');
      emit(TransactionsError('Failed to delete transaction: $e'));
    }
  }

  Future<void> _onUndoDelete(
    UndoDelete event,
    Emitter<TransactionsState> emit,
  ) async {
    if (_lastDeletedTransaction == null) return;

    try {
      await _repository.addTransaction(_lastDeletedTransaction!);
      _lastDeletedTransaction = null;
      final transactions = await _repository.getAllTransactions();
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      emit(TransactionsError('Failed to undo delete: $e'));
    }
  }
}
