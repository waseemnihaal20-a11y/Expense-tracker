import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/theme/theme_cubit.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_bloc.dart';
import 'package:expense_tracker/bloc/budgets/budgets_bloc.dart';
import 'package:expense_tracker/bloc/dashboard/dashboard_event.dart';
import 'package:expense_tracker/bloc/transactions/transactions_event.dart';
import 'package:expense_tracker/bloc/budgets/budgets_event.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/repositories/transactions_repository.dart';
import 'package:expense_tracker/data/repositories/budgets_repository.dart';
import 'package:expense_tracker/data/repositories/accounts_repository.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/styles/app_theme.dart';
import 'package:expense_tracker/pages/home/home_screen.dart';
import 'package:expense_tracker/pages/accounts/account_setup_screen/account_setup_screen.dart';
import 'package:expense_tracker/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  final database = AppDatabase();

  // Create repositories
  final accountsRepository = AccountsRepository(database);
  final transactionsRepository = TransactionsRepository(
    database,
    accountsRepository,
  );
  final budgetsRepository = BudgetsRepository(database);

  // Check if first launch
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool(AppConstants.prefKeyFirstLaunch) ?? true;

  runApp(
    ExpenseTrackerApp(
      transactionsRepository: transactionsRepository,
      budgetsRepository: budgetsRepository,
      accountsRepository: accountsRepository,
      isFirstLaunch: isFirstLaunch,
    ),
  );
}

class ExpenseTrackerApp extends StatelessWidget {
  final TransactionsRepository transactionsRepository;
  final BudgetsRepository budgetsRepository;
  final AccountsRepository accountsRepository;
  final bool isFirstLaunch;

  const ExpenseTrackerApp({
    super.key,
    required this.transactionsRepository,
    required this.budgetsRepository,
    required this.accountsRepository,
    required this.isFirstLaunch,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: accountsRepository),
        RepositoryProvider.value(value: transactionsRepository),
        RepositoryProvider.value(value: budgetsRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          // Theme Cubit
          BlocProvider(create: (_) => ThemeCubit()),

          // Transactions BLoC
          BlocProvider(
            create: (_) =>
                TransactionsBloc(transactionsRepository)
                  ..add(const LoadTransactions()),
          ),

          // Budgets BLoC
          BlocProvider(
            create: (_) =>
                BudgetsBloc(budgetsRepository, transactionsRepository)
                  ..add(const LoadBudgets()),
          ),

          // Dashboard BLoC
          BlocProvider(
            create: (_) =>
                DashboardBloc(transactionsRepository, budgetsRepository)
                  ..add(const LoadDashboard()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme(),
              darkTheme: AppTheme.darkTheme(),
              themeMode: themeMode,
              home: isFirstLaunch
                  ? _FirstLaunchWrapper(
                      accountsRepository: accountsRepository,
                      transactionsRepository: transactionsRepository,
                      budgetsRepository: budgetsRepository,
                    )
                  : const HomeScreen(),
            );
          },
        ),
      ),
    );
  }
}

/// Wrapper widget for first-launch experience
class _FirstLaunchWrapper extends StatefulWidget {
  final AccountsRepository accountsRepository;
  final TransactionsRepository transactionsRepository;
  final BudgetsRepository budgetsRepository;

  const _FirstLaunchWrapper({
    required this.accountsRepository,
    required this.transactionsRepository,
    required this.budgetsRepository,
  });

  @override
  State<_FirstLaunchWrapper> createState() => _FirstLaunchWrapperState();
}

class _FirstLaunchWrapperState extends State<_FirstLaunchWrapper> {
  bool _setupComplete = false;

  @override
  void initState() {
    super.initState();
    // Navigate after build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleFirstLaunch();
    });
  }

  Future<void> _handleFirstLaunch() async {
    if (!mounted) return;

    final account = await Navigator.of(context).push<Account>(
      MaterialPageRoute(builder: (_) => const AccountSetupScreen()),
    );

    if (account != null && mounted) {
      // Save the account (repository creates initial balance transaction)
      await widget.accountsRepository.addAccount(account);

      // Mark first launch as complete
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefKeyFirstLaunch, false);

      if (mounted) {
        setState(() {
          _setupComplete = true;
        });
      }
    } else if (mounted) {
      // User cancelled - still show home screen
      setState(() {
        _setupComplete = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _setupComplete
        ? const HomeScreen()
        : const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
