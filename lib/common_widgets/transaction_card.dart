import 'package:flutter/material.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/utils/currency_formatter.dart';
import 'package:expense_tracker/utils/date_helpers.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Card widget for displaying a transaction
class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type.label == 'Income';
    final amountColor = isIncome ? Colors.green : Colors.red;

    Widget cardContent = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppBorderRadius.medium,
      ),
      child: Row(
        children: [
          // Category Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: transaction.category.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              transaction.category.icon,
              color: transaction.category.color,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Description and Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description.isEmpty 
                      ? transaction.category.label 
                      : transaction.description,
                  style: AppTextStyles.subtitle1(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      DateHelpers.formatShort(transaction.date),
                      style: AppTextStyles.caption(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateHelpers.formatTime(transaction.date),
                      style: AppTextStyles.caption(context).copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Amount
          Text(
            '${isIncome ? '+' : '-'}${CurrencyFormatter.format(transaction.amount)}',
            style: AppTextStyles.subtitle1(context).copyWith(
              color: amountColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    // Wrap with InkWell first if onTap is provided
    if (onTap != null) {
      cardContent = InkWell(
        onTap: onTap,
        borderRadius: AppBorderRadius.medium,
        child: cardContent,
      );
    }

    // Then wrap with Dismissible if onDelete is provided
    if (onDelete != null) {
      return Dismissible(
        key: Key(transaction.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: AppBorderRadius.medium,
          ),
          child: const Icon(
            Icons.delete,
            color: Colors.white,
          ),
        ),
        onDismissed: (_) => onDelete?.call(),
        child: cardContent,
      );
    }

    return cardContent;
  }
}
