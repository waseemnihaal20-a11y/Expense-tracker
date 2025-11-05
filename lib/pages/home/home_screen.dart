import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/bloc/transactions/transactions_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_state.dart';
import 'package:expense_tracker/bloc/budgets/budgets_bloc.dart';
import 'package:expense_tracker/bloc/budgets/budgets_state.dart';
import 'package:expense_tracker/bloc/budgets/budgets_event.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_bloc.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_event.dart';
import 'package:expense_tracker/pages/dashboard/dashboard_screen/dashboard_screen.dart';
import 'package:expense_tracker/pages/transactions/transactions_screen/transactions_screen.dart';
import 'package:expense_tracker/pages/budgets/budgets_screen/budgets_screen.dart';
import 'package:expense_tracker/pages/accounts/accounts_list_screen/accounts_list_screen.dart';
import 'package:expense_tracker/pages/settings/settings_screen/settings_screen.dart';

/// Home screen with bottom navigation
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    DashboardScreen(),
    TransactionsScreen(),
    BudgetsScreen(),
    AccountsListScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TransactionsBloc, TransactionsState>(
          listener: (context, state) {
            // Refresh dashboard and budgets when transactions change
            if (state is TransactionsLoaded) {
              debugPrint(
                '[HomeScreen] Transactions changed, refreshing dashboard and budgets',
              );
              context.read<DashboardBloc>().add(const RefreshDashboard());
              context.read<BudgetsBloc>().add(const LoadBudgets());
            }
          },
        ),
        BlocListener<BudgetsBloc, BudgetsState>(
          listener: (context, state) {
            // Refresh dashboard when budgets change
            if (state is BudgetsLoaded) {
              debugPrint('[HomeScreen] Budgets changed, refreshing dashboard');
              context.read<DashboardBloc>().add(const RefreshDashboard());
            }
          },
        ),
      ],
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _pages[_selectedIndex],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(AppIcons.home),
              selectedIcon: Icon(AppIcons.home),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(AppIcons.receipt),
              selectedIcon: Icon(AppIcons.receipt),
              label: 'Transactions',
            ),
            NavigationDestination(
              icon: Icon(AppIcons.wallet),
              selectedIcon: Icon(AppIcons.wallet),
              label: 'Budgets',
            ),
            NavigationDestination(
              icon: Icon(AppIcons.buildingColumns),
              selectedIcon: Icon(AppIcons.buildingColumns),
              label: 'Accounts',
            ),
            NavigationDestination(
              icon: Icon(AppIcons.gear),
              selectedIcon: Icon(AppIcons.gear),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
