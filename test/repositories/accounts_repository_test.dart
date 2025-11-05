import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/account_type.dart';

void main() {
  group('Account Model with Current Balance', () {
    test('Account can be created with currentBalance', () {
      final account = Account(
        id: 'test-1',
        name: 'Test Account',
        type: AccountType.cash,
        initialBalance: 1000.0,
        currentBalance: 1000.0,
        isPrimary: true,
        createdAt: DateTime.now(),
      );

      expect(account.id, 'test-1');
      expect(account.name, 'Test Account');
      expect(account.initialBalance, 1000.0);
      expect(account.currentBalance, 1000.0);
    });

    test('Account copyWith updates currentBalance correctly', () {
      final account = Account(
        id: 'test-2',
        name: 'Test Account',
        type: AccountType.bank,
        initialBalance: 5000.0,
        currentBalance: 5000.0,
        isPrimary: false,
        createdAt: DateTime.now(),
      );

      // Simulate adding income
      final updated = account.copyWith(currentBalance: 5500.0);

      expect(updated.currentBalance, 5500.0);
      expect(updated.initialBalance, 5000.0);
      expect(updated.id, account.id);
    });

    test('Account copyWith can reduce currentBalance', () {
      final account = Account(
        id: 'test-3',
        name: 'Test Account',
        type: AccountType.creditCard,
        initialBalance: 1000.0,
        currentBalance: 1000.0,
        isPrimary: false,
        createdAt: DateTime.now(),
      );

      // Simulate expense
      final updated = account.copyWith(currentBalance: 700.0);

      expect(updated.currentBalance, 700.0);
      expect(updated.initialBalance, 1000.0);
    });

    test('Account currentBalance can be negative', () {
      final account = Account(
        id: 'test-4',
        name: 'Credit Card',
        type: AccountType.creditCard,
        initialBalance: 0.0,
        currentBalance: -500.0,
        isPrimary: false,
        createdAt: DateTime.now(),
      );

      expect(account.currentBalance, -500.0);
      expect(account.currentBalance.isNegative, true);
    });

    test('Account equality includes currentBalance', () {
      final account1 = Account(
        id: 'test-5',
        name: 'Test',
        type: AccountType.cash,
        initialBalance: 1000.0,
        currentBalance: 1200.0,
        isPrimary: false,
        createdAt: DateTime(2024, 11, 5),
      );

      final account2 = Account(
        id: 'test-5',
        name: 'Test',
        type: AccountType.cash,
        initialBalance: 1000.0,
        currentBalance: 1200.0,
        isPrimary: false,
        createdAt: DateTime(2024, 11, 5),
      );

      expect(account1, equals(account2));
    });

    test('Account with different currentBalance are not equal', () {
      final account1 = Account(
        id: 'test-6',
        name: 'Test',
        type: AccountType.cash,
        initialBalance: 1000.0,
        currentBalance: 1200.0,
        isPrimary: false,
        createdAt: DateTime(2024, 11, 5),
      );

      final account2 = Account(
        id: 'test-6',
        name: 'Test',
        type: AccountType.cash,
        initialBalance: 1000.0,
        currentBalance: 1500.0,
        isPrimary: false,
        createdAt: DateTime(2024, 11, 5),
      );

      expect(account1, isNot(equals(account2)));
    });

    test('Account toJson includes currentBalance', () {
      final account = Account(
        id: 'test-7',
        name: 'Test Account',
        type: AccountType.bank,
        initialBalance: 5000.0,
        currentBalance: 5234.50,
        isPrimary: true,
        createdAt: DateTime(2024, 11, 5),
      );

      final json = account.toJson();

      expect(json['id'], 'test-7');
      expect(json['name'], 'Test Account');
      expect(json['initialBalance'], 5000.0);
      expect(json['currentBalance'], 5234.50);
    });

    test('Account fromJson includes currentBalance', () {
      final json = {
        'id': 'test-8',
        'name': 'Test Account',
        'type': 'Cash',
        'initialBalance': 1000.0,
        'currentBalance': 850.0,
        'isPrimary': false,
        'createdAt': '2024-11-05T10:00:00.000Z',
      };

      final account = Account.fromJson(json);

      expect(account.id, 'test-8');
      expect(account.name, 'Test Account');
      expect(account.initialBalance, 1000.0);
      expect(account.currentBalance, 850.0);
      expect(account.type, AccountType.cash);
    });
  });

  group('Account Balance Logic', () {
    test('Initial balance equals current balance on creation', () {
      final account = Account(
        id: 'test-9',
        name: 'New Account',
        type: AccountType.cash,
        initialBalance: 5000.0,
        currentBalance: 5000.0,
        isPrimary: false,
        createdAt: DateTime.now(),
      );

      expect(account.currentBalance, account.initialBalance);
    });

    test('Current balance can differ from initial balance', () {
      final account = Account(
        id: 'test-10',
        name: 'Active Account',
        type: AccountType.bank,
        initialBalance: 5000.0,
        currentBalance: 7500.0,
        isPrimary: false,
        createdAt: DateTime.now(),
      );

      expect(account.currentBalance, isNot(account.initialBalance));
      expect(account.currentBalance - account.initialBalance, 2500.0);
    });

    test('Balance adjustment simulation - multiple transactions', () {
      var account = Account(
        id: 'test-11',
        name: 'Wallet',
        type: AccountType.cash,
        initialBalance: 1000.0,
        currentBalance: 1000.0,
        isPrimary: false,
        createdAt: DateTime.now(),
      );

      // Add income
      account = account.copyWith(
        currentBalance: account.currentBalance + 500.0,
      );
      expect(account.currentBalance, 1500.0);

      // Subtract expense
      account = account.copyWith(
        currentBalance: account.currentBalance - 200.0,
      );
      expect(account.currentBalance, 1300.0);

      // Subtract another expense
      account = account.copyWith(
        currentBalance: account.currentBalance - 100.0,
      );
      expect(account.currentBalance, 1200.0);
    });
  });
}
