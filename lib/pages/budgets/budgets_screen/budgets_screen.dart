import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/bloc/budgets/budgets_bloc.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/pages/budgets/budget_form_screen/budget_form_screen.dart';
import 'package:expense_tracker/common_widgets/budget_card.dart';
import 'package:expense_tracker/common_widgets/app_toast.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Screen showing list of budgets
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Budgets',
          style: AppTextStyles.headline5(context),
        ),
      ),
      body: BlocConsumer<BudgetsBloc, BudgetsState>(
        listener: (context, state) {
          if (state is BudgetsError) {
            AppToast.show(
              context,
              type: ToastType.error,
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          if (state is BudgetsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is BudgetsLoaded) {
            if (state.budgets.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AppIcons.wallet,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No budgets set',
                      style: AppTextStyles.bodyText1(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap + to create your first budget',
                      style: AppTextStyles.bodyText2(context),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.budgets.length,
              itemBuilder: (context, index) {
                final budgetWithSpent = state.budgets[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BudgetCard(
                    budgetWithSpent: budgetWithSpent,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BudgetFormScreen(
                            budget: budgetWithSpent.budget,
                          ),
                        ),
                      );
                    },
                  ),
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
            MaterialPageRoute(
              builder: (_) => const BudgetFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
