import 'package:flutter/material.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/common_widgets/budget_card.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Section showing budget alerts (warning/exceeded budgets)
class BudgetAlertsSection extends StatelessWidget {
  final List<BudgetWithSpent> budgetAlerts;

  const BudgetAlertsSection({
    super.key,
    required this.budgetAlerts,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
            const AppWidthBox.small(),
            Text(
              'Budget Alerts',
              style: AppTextStyles.headline6(context),
            ),
          ],
        ),
        const AppHeightBox.medium(),
        ...budgetAlerts.map((budgetWithSpent) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BudgetCard(budgetWithSpent: budgetWithSpent),
          );
        }).toList(),
      ],
    );
  }
}
