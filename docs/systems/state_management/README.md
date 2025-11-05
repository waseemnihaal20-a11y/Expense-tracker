# State Management - BLoC Pattern

## Overview
Application state managed using flutter_bloc library following BLoC (Business Logic Component) pattern.

## BLoCs

### TransactionsBloc
**Location**: `lib/bloc/transactions/transactions_bloc.dart`

**Events**:
- `LoadTransactions` - Load all transactions
- `AddTransaction` - Add new transaction
- `UpdateTransaction` - Update existing transaction
- `DeleteTransaction` - Delete transaction
- `UndoDelete` - Restore last deleted transaction

**States**:
- `TransactionsInitial` - Initial state
- `TransactionsLoading` - Loading data
- `TransactionsLoaded` - Data loaded successfully
- `TransactionsError` - Error occurred

**Features**:
- Maintains deleted transaction for undo functionality
- Automatic reload after CRUD operations
- Error handling with descriptive messages

### BudgetsBloc
**Location**: `lib/bloc/budgets/budgets_bloc.dart`

**Events**:
- `LoadBudgets` - Load budgets for current month
- `AddBudget` - Add new budget
- `UpdateBudget` - Update existing budget
- `DeleteBudget` - Delete budget

**States**:
- `BudgetsInitial`
- `BudgetsLoading`
- `BudgetsLoaded` - Includes calculated spent amounts
- `BudgetsError`

### DashboardBloc
**Location**: `lib/bloc/dashboard/dashboard_bloc.dart`

**Events**:
- `LoadDashboard` - Load dashboard data
- `RefreshDashboard` - Refresh all dashboard data

**States**:
- `DashboardInitial`
- `DashboardLoading`
- `DashboardLoaded` - Contains:
  - Current balance
  - Recent transactions (5)
  - Expense by category
  - Budget alerts with color coding
- `DashboardError`

### ThemeCubit
**Location**: `lib/bloc/theme/theme_cubit.dart`

Simple Cubit managing ThemeMode (light/dark/system).
Persists selection to SharedPreferences.

## Usage Pattern

### Screen Integration
```dart
BlocProvider(
  create: (context) => TransactionsBloc(repository: repo)
    ..add(LoadTransactions()),
  child: BlocBuilder<TransactionsBloc, TransactionsState>(
    builder: (context, state) {
      if (state is TransactionsLoaded) {
        return TransactionsList(transactions: state.transactions);
      }
      // ... handle other states
    },
  ),
)
```

### Event Dispatching
```dart
context.read<TransactionsBloc>().add(
  AddTransaction(transaction: newTransaction),
);
```

### State Listening
```dart
BlocListener<TransactionsBloc, TransactionsState>(
  listener: (context, state) {
    if (state is TransactionsError) {
      AppToast.show(context, type: ToastType.error, message: state.message);
    }
  },
  child: // ... child widget
)
```

## Testing
- Unit tests using bloc_test package
- Mock repositories using mocktail
- Test files: `test/bloc/*_bloc_test.dart`

## Dependencies
- flutter_bloc: ^8.1.6
- equatable: ^2.0.5
- bloc_test: ^9.1.7 (dev)
- mocktail: ^1.0.4 (dev)
