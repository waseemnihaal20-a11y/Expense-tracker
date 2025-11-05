import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/budget.dart';
import 'package:expense_tracker/models/category.dart';

void main() {
  group('Budget Model', () {
    test('fromJson creates valid Budget', () {
      final json = {
        'id': '123',
        'category': 'Food',
        'monthlyLimit': 500.0,
        'month': 11,
        'year': 2024,
      };

      final budget = Budget.fromJson(json);

      expect(budget.id, '123');
      expect(budget.category, Category.food);
      expect(budget.monthlyLimit, 500.0);
      expect(budget.month, 11);
      expect(budget.year, 2024);
    });

    test('toJson creates valid JSON', () {
      final budget = Budget(
        id: '456',
        category: Category.transport,
        monthlyLimit: 300.0,
        month: 12,
        year: 2024,
      );

      final json = budget.toJson();

      expect(json['id'], '456');
      expect(json['category'], 'Transport');
      expect(json['monthlyLimit'], 300.0);
      expect(json['month'], 12);
      expect(json['year'], 2024);
    });

    test('isCurrentMonth returns correct value', () {
      final now = DateTime.now();
      final currentMonthBudget = Budget(
        id: '1',
        category: Category.food,
        monthlyLimit: 500.0,
        month: now.month,
        year: now.year,
      );

      final lastMonthBudget = Budget(
        id: '2',
        category: Category.food,
        monthlyLimit: 500.0,
        month: now.month == 1 ? 12 : now.month - 1,
        year: now.month == 1 ? now.year - 1 : now.year,
      );

      expect(currentMonthBudget.isCurrentMonth(), true);
      expect(lastMonthBudget.isCurrentMonth(), false);
    });

    test('copyWith creates modified copy', () {
      final original = Budget(
        id: '789',
        category: Category.food,
        monthlyLimit: 400.0,
        month: 11,
        year: 2024,
      );

      final modified = original.copyWith(monthlyLimit: 500.0);

      expect(modified.id, '789');
      expect(modified.monthlyLimit, 500.0);
      expect(modified.category, Category.food);
    });
  });
}
