import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:expense_tracker/bloc/transactions/transactions_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_event.dart';
import 'package:expense_tracker/bloc/transactions/transactions_state.dart';
import 'package:expense_tracker/data/repositories/transactions_repository.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';

class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}

void main() {
  late MockTransactionsRepository mockRepository;

  setUpAll(() {
    // Register fallback value for Transaction type
    registerFallbackValue(
      Transaction(
        id: 'fallback',
        amount: 0.0,
        description: 'Fallback',
        category: Category.other,
        date: DateTime.now(),
        type: TransactionType.expense,
        fromAccountId: 'fallback-account',
      ),
    );
  });

  setUp(() {
    mockRepository = MockTransactionsRepository();
  });

  final testTransactions = [
    Transaction(
      id: '1',
      amount: 50.0,
      description: 'Test 1',
      category: Category.food,
      date: DateTime(2024, 11, 4),
      type: TransactionType.expense,
      fromAccountId: 'test-account-id',
    ),
    Transaction(
      id: '2',
      amount: 100.0,
      description: 'Test 2',
      category: Category.salary,
      date: DateTime(2024, 11, 3),
      type: TransactionType.income,
      fromAccountId: 'test-account-id',
    ),
  ];

  group('TransactionsBloc', () {
    blocTest<TransactionsBloc, TransactionsState>(
      'emits [TransactionsLoading, TransactionsLoaded] when LoadTransactions succeeds',
      build: () {
        when(() => mockRepository.getAllTransactions())
            .thenAnswer((_) async => testTransactions);
        return TransactionsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const LoadTransactions()),
      expect: () => [
        const TransactionsLoading(),
        TransactionsLoaded(testTransactions),
      ],
      verify: (_) {
        verify(() => mockRepository.getAllTransactions()).called(1);
      },
    );

    blocTest<TransactionsBloc, TransactionsState>(
      'emits [TransactionsError] when LoadTransactions fails',
      build: () {
        when(() => mockRepository.getAllTransactions())
            .thenThrow(Exception('Database error'));
        return TransactionsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const LoadTransactions()),
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsError>(),
      ],
    );

    blocTest<TransactionsBloc, TransactionsState>(
      'emits [TransactionsLoaded] when AddTransaction succeeds',
      build: () {
        when(() => mockRepository.addTransaction(any()))
            .thenAnswer((_) async => Future.value());
        when(() => mockRepository.getAllTransactions())
            .thenAnswer((_) async => testTransactions);
        return TransactionsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(AddTransaction(testTransactions.first)),
      expect: () => [
        TransactionsLoaded(testTransactions),
      ],
    );

    blocTest<TransactionsBloc, TransactionsState>(
      'emits [TransactionsLoaded] when DeleteTransaction succeeds',
      build: () {
        when(() => mockRepository.getTransactionById(any()))
            .thenAnswer((_) async => testTransactions.first);
        when(() => mockRepository.deleteTransaction(any()))
            .thenAnswer((_) async => 1);
        when(() => mockRepository.getAllTransactions())
            .thenAnswer((_) async => [testTransactions.last]);
        return TransactionsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const DeleteTransaction('1')),
      expect: () => [
        TransactionsLoaded([testTransactions.last]),
      ],
    );
  });
}
