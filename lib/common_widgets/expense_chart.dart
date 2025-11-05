import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_state.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/utils/currency_formatter.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Pie chart widget for expense breakdown by category
class ExpenseChart extends StatelessWidget {
  final List<CategoryExpense> expenses;

  const ExpenseChart({
    super.key,
    required this.expenses,
  });

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return Center(
        child: Text(
          'No expenses to display',
          style: AppTextStyles.bodyText2(context),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 1.3,
      child: PieChart(
        PieChartData(
          sections: _buildSections(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          borderData: FlBorderData(show: false),
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {},
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);

    return expenses.map((expense) {
      final percentage = (expense.amount / total * 100).toStringAsFixed(1);
      final category = Category.fromString(expense.category);

      return PieChartSectionData(
        color: category.color,
        value: expense.amount,
        title: '$percentage%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }
}

/// Legend widget for expense chart
class ExpenseChartLegend extends StatelessWidget {
  final List<CategoryExpense> expenses;

  const ExpenseChartLegend({
    super.key,
    required this.expenses,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: expenses.map((expense) {
        final category = Category.fromString(expense.category);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: category.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${category.label}: ${CurrencyFormatter.format(expense.amount)}',
              style: AppTextStyles.caption(context),
            ),
          ],
        );
      }).toList(),
    );
  }
}
