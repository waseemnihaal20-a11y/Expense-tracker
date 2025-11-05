import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:expense_tracker/bloc/budgets/budgets_bloc.dart';
import 'package:expense_tracker/bloc/budgets/budgets_event.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/data/repositories/budgets_repository.dart';
import 'package:expense_tracker/data/repositories/transactions_repository.dart';
import 'package:expense_tracker/models/budget.dart';
import 'package:expense_tracker/models/category.dart';

class MockBudgetsRepository extends Mock implements BudgetsRepository {}

class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}

void main() {
  late MockBudgetsRepository mockBudgetsRepository;
  late MockTransactionsRepository mockTransactionsRepository;

  setUpAll(() {
    // Register fallback value for Budget type
    registerFallbackValue(
      Budget(
        id: 'fallback',
        category: Category.other,
        monthlyLimit: 0.0,
        month: 1,
        year: 2024,
      ),
    );
  });

  setUp(() {
    mockBudgetsRepository = MockBudgetsRepository();
    mockTransactionsRepository = MockTransactionsRepository();
  });

  final now = DateTime.now();
  final testBudgets = [
    Budget(
      id: '1',
      category: Category.food,
      monthlyLimit: 500.0,
      month: now.month,
      year: now.year,
    ),
    Budget(
      id: '2',
      category: Category.transport,
      monthlyLimit: 200.0,
      month: now.month,
      year: now.year,
    ),
  ];

  group('BudgetsBloc', () {
    blocTest<BudgetsBloc, BudgetsState>(
      'emits [BudgetsLoading, BudgetsLoaded] when LoadBudgets succeeds',
      build: () {
        when(() => mockBudgetsRepository.getBudgetsByMonth(any(), any()))
            .thenAnswer((_) async => testBudgets);
        when(() => mockTransactionsRepository.getCategorySpent(any(), any(), any()))
            .thenAnswer((_) async => 100.0);
        return BudgetsBloc(mockBudgetsRepository, mockTransactionsRepository);
      },
      act: (bloc) => bloc.add(const LoadBudgets()),
      expect: () => [
        const BudgetsLoading(),
        isA<BudgetsLoaded>(),
      ],
      verify: (_) {
        verify(() => mockBudgetsRepository.getBudgetsByMonth(any(), any()))
            .called(1);
      },
    );

    blocTest<BudgetsBloc, BudgetsState>(
      'emits [BudgetsError] when LoadBudgets fails',
      build: () {
        when(() => mockBudgetsRepository.getBudgetsByMonth(any(), any()))
            .thenThrow(Exception('Database error'));
        return BudgetsBloc(mockBudgetsRepository, mockTransactionsRepository);
      },
      act: (bloc) => bloc.add(const LoadBudgets()),
      expect: () => [
        const BudgetsLoading(),
        isA<BudgetsError>(),
      ],
    );

    blocTest<BudgetsBloc, BudgetsState>(
      'reloads budgets when AddBudget succeeds',
      build: () {
        when(() => mockBudgetsRepository.addBudget(any()))
            .thenAnswer((_) async => Future.value());
        when(() => mockBudgetsRepository.getBudgetsByMonth(any(), any()))
            .thenAnswer((_) async => testBudgets);
        when(() => mockTransactionsRepository.getCategorySpent(any(), any(), any()))
            .thenAnswer((_) async => 100.0);
        return BudgetsBloc(mockBudgetsRepository, mockTransactionsRepository);
      },
      act: (bloc) => bloc.add(AddBudget(testBudgets.first)),
      expect: () => [
        const BudgetsLoading(),
        isA<BudgetsLoaded>(),
      ],
    );
  });
}
