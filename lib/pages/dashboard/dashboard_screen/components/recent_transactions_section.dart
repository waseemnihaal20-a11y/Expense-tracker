import 'package:flutter/material.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/common_widgets/transaction_card.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/pages/transactions/transaction_form_screen/transaction_form_screen.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Section showing recent transactions
class RecentTransactionsSection extends StatelessWidget {
  final List<Transaction> transactions;

  const RecentTransactionsSection({
    super.key,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Transactions',
          style: AppTextStyles.headline6(context),
        ),
        const AppHeightBox.medium(),
        if (transactions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'No transactions yet',
                style: AppTextStyles.bodyText2(context),
              ),
            ),
          )
        else
          ...transactions.map((transaction) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TransactionCard(
                transaction: transaction,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TransactionFormScreen(
                        transaction: transaction,
                      ),
                    ),
                  );
                },
              ),
            );
          }).toList(),
      ],
    );
  }
}
