import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';

void main() {
  group('Transaction Model', () {
    test('fromJson creates valid Transaction', () {
      final json = {
        'id': '123',
        'amount': 50.5,
        'description': 'Test transaction',
        'category': 'Food',
        'date': '2024-11-04T10:00:00.000Z',
        'type': 'Expense',
        'fromAccountId': 'test-account-id',
        'toAccountId': null,
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.id, '123');
      expect(transaction.amount, 50.5);
      expect(transaction.description, 'Test transaction');
      expect(transaction.category, Category.food);
      expect(transaction.type, TransactionType.expense);
    });

    test('toJson creates valid JSON', () {
      final transaction = Transaction(
        id: '456',
        amount: 100.0,
        description: 'Salary',
        category: Category.salary,
        date: DateTime(2024, 11, 4),
        type: TransactionType.income,
        fromAccountId: 'test-account-id',
      );

      final json = transaction.toJson();

      expect(json['id'], '456');
      expect(json['amount'], 100.0);
      expect(json['description'], 'Salary');
      expect(json['category'], 'Salary');
      expect(json['type'], 'Income');
      expect(json['date'], isA<String>());
    });

    test('copyWith creates modified copy', () {
      final original = Transaction(
        id: '789',
        amount: 75.0,
        description: 'Original',
        category: Category.food,
        date: DateTime(2024, 11, 4),
        type: TransactionType.expense,
        fromAccountId: 'test-account-id',
      );

      final modified = original.copyWith(description: 'Modified', amount: 80.0);

      expect(modified.id, '789');
      expect(modified.amount, 80.0);
      expect(modified.description, 'Modified');
      expect(modified.category, Category.food);
    });

    test('equality works correctly', () {
      final t1 = Transaction(
        id: '1',
        amount: 50.0,
        description: 'Test',
        category: Category.food,
        date: DateTime(2024, 11, 4),
        type: TransactionType.expense,
        fromAccountId: 'test-account-id',
      );

      final t2 = Transaction(
        id: '1',
        amount: 50.0,
        description: 'Test',
        category: Category.food,
        date: DateTime(2024, 11, 4),
        type: TransactionType.expense,
        fromAccountId: 'test-account-id',
      );

      expect(t1, equals(t2));
    });
  });
}
