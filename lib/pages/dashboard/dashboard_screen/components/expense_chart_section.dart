import 'package:flutter/material.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_state.dart';
import 'package:expense_tracker/common_widgets/expense_chart.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Section showing expense breakdown chart
class ExpenseChartSection extends StatelessWidget {
  final List<CategoryExpense> expenses;

  const ExpenseChartSection({
    super.key,
    required this.expenses,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Expenses by Category',
          style: AppTextStyles.headline6(context),
        ),
        const AppHeightBox.medium(),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: AppBorderRadius.large,
          ),
          child: Column(
            children: [
              ExpenseChart(expenses: expenses),
              const AppHeightBox.medium(),
              ExpenseChartLegend(expenses: expenses),
            ],
          ),
        ),
      ],
    );
  }
}
