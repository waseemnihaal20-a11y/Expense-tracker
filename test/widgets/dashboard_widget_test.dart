import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/components/balance_card.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/components/recent_transactions_section.dart';

void main() {
  group('Dashboard Widget Tests', () {
    final testTransactions = [
      Transaction(
        id: '1',
        amount: 50.0,
        description: 'Groceries',
        category: Category.food,
        date: DateTime(2024, 11, 4),
        type: TransactionType.expense,
        fromAccountId: 'test-account-id',
      ),
      Transaction(
        id: '2',
        amount: 3000.0,
        description: 'Salary',
        category: Category.salary,
        date: DateTime(2024, 11, 1),
        type: TransactionType.income,
        fromAccountId: 'test-account-id',
      ),
    ];

    testWidgets('BalanceCard displays balance correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BalanceCard(balance: 2950.0),
          ),
        ),
      );

      expect(find.text('Current Balance'), findsOneWidget);
      // Currency formatter may add spaces depending on locale
      expect(find.textContaining('2,950'), findsOneWidget);
    });

    testWidgets('RecentTransactionsSection displays transactions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecentTransactionsSection(transactions: testTransactions),
          ),
        ),
      );

      expect(find.text('Recent Transactions'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Salary'), findsOneWidget);
    });

    testWidgets('RecentTransactionsSection shows empty state',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RecentTransactionsSection(transactions: []),
          ),
        ),
      );

      expect(find.text('No transactions yet'), findsOneWidget);
    });
  });
}
