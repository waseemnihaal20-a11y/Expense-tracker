import 'package:flutter/material.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/utils/currency_formatter.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:expense_tracker/styles/app_colors.dart';

/// Card widget for displaying a budget with progress
class BudgetCard extends StatelessWidget {
  final BudgetWithSpent budgetWithSpent;
  final VoidCallback? onTap;

  const BudgetCard({
    super.key,
    required this.budgetWithSpent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final budget = budgetWithSpent.budget;
    final spent = budgetWithSpent.spent;
    final percentage = budgetWithSpent.percentage;

    Color progressColor;
    if (budgetWithSpent.isSafe) {
      progressColor = AppColors.budgetSafe;
    } else if (budgetWithSpent.isWarning) {
      progressColor = AppColors.budgetWarning;
    } else {
      progressColor = AppColors.budgetExceeded;
    }

    final content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppBorderRadius.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: budget.category.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  budget.category.icon,
                  color: budget.category.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  budget.category.label,
                  style: AppTextStyles.subtitle1(context),
                ),
              ),
              Text(
                '${(percentage * 100).toStringAsFixed(0)}%',
                style: AppTextStyles.subtitle1(context).copyWith(
                  color: progressColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage > 1.0 ? 1.0 : percentage,
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),

          // Spent / Limit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spent: ${CurrencyFormatter.format(spent)}',
                style: AppTextStyles.caption(context),
              ),
              Text(
                'Limit: ${CurrencyFormatter.format(budget.monthlyLimit)}',
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: AppBorderRadius.medium,
        child: content,
      );
    }

    return content;
  }
}
