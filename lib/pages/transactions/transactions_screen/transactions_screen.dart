import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_event.dart';
import 'package:expense_tracker/bloc/transactions/transactions_state.dart';
import 'package:expense_tracker/pages/transactions/transaction_form_screen/transaction_form_screen.dart';
import 'package:expense_tracker/common_widgets/transaction_card.dart';
import 'package:expense_tracker/common_widgets/app_toast.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:expense_tracker/utils/date_helpers.dart';

/// Screen showing list of all transactions
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  String _getDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else if (dateOnly.isAfter(today.subtract(const Duration(days: 7)))) {
      return 'This week';
    } else {
      return DateHelpers.formatLong(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Transactions', style: AppTextStyles.headline5(context)),
      ),
      body: BlocConsumer<TransactionsBloc, TransactionsState>(
        listener: (context, state) {
          if (state is TransactionsError) {
            AppToast.show(
              context,
              type: ToastType.error,
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          if (state is TransactionsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionsLoaded) {
            if (state.transactions.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AppIcons.receipt,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No transactions yet',
                      style: AppTextStyles.bodyText1(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap + to add your first transaction',
                      style: AppTextStyles.bodyText2(context),
                    ),
                  ],
                ),
              );
            }

            // Sort transactions by date (newest first)
            final sortedTransactions = List<Transaction>.from(
              state.transactions,
            )..sort((a, b) => b.date.compareTo(a.date));

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedTransactions.length,
              itemBuilder: (context, index) {
                final transaction = sortedTransactions[index];
                final currentHeader = _getDateHeader(transaction.date);

                // Check if we need to show a header
                final showHeader =
                    index == 0 ||
                    currentHeader !=
                        _getDateHeader(sortedTransactions[index - 1].date);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showHeader) ...[
                      if (index > 0) const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12, top: 8),
                        child: Text(
                          currentHeader,
                          style: AppTextStyles.subtitle1(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                    Padding(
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
                        onDelete: () {
                          context.read<TransactionsBloc>().add(
                            DeleteTransaction(transaction.id),
                          );
                          AppToast.show(
                            context,
                            type: ToastType.success,
                            message: 'Transaction deleted',
                            suffixWidget: const Text(
                              'UNDO',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            onTapSuffix: () {
                              context.read<TransactionsBloc>().add(
                                const UndoDelete(),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
          );
        },
        child: const Icon(AppIcons.plus),
      ),
    );
  }
}
