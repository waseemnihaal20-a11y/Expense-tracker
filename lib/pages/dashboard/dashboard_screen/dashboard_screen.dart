import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_bloc.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_event.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_state.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/components/balance_card.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/components/budget_alerts_section.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/components/expense_chart_section.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/components/recent_transactions_section.dart';
import 'package:expense_tracker/pages/transactions/transaction_form_screen/transaction_form_screen.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Dashboard screen showing overview of finances
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard', style: AppTextStyles.headline5(context)),
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(AppIcons.circleXmark, size: 48, color: Colors.red),
                  const AppHeightBox.medium(),
                  Text(
                    state.message,
                    style: AppTextStyles.bodyText1(context),
                    textAlign: TextAlign.center,
                  ),
                  const AppHeightBox.medium(),
                  ElevatedButton(
                    onPressed: () {
                      context.read<DashboardBloc>().add(const LoadDashboard());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is DashboardLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<DashboardBloc>().add(const RefreshDashboard());
                await Future.delayed(const Duration(seconds: 1));
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance Card
                    BalanceCard(balance: state.balance),
                    const AppHeightBox.large(),

                    // Budget Alerts
                    if (state.budgetAlerts.isNotEmpty) ...[
                      BudgetAlertsSection(budgetAlerts: state.budgetAlerts),
                      const AppHeightBox.large(),
                    ],

                    // Expense Chart
                    if (state.expensesByCategory.isNotEmpty) ...[
                      ExpenseChartSection(expenses: state.expensesByCategory),
                      const AppHeightBox.large(),
                    ],

                    // Recent Transactions
                    RecentTransactionsSection(
                      transactions: state.recentTransactions,
                    ),
                  ],
                ),
              ),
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
