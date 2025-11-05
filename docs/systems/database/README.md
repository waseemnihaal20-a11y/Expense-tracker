# Database System - Drift

## Overview
Local database implementation using Drift (formerly Moor) for type-safe SQLite operations.

## Architecture

### Tables
**TransactionsTable**
- `id` (TEXT, PRIMARY KEY) - UUID
- `amount` (REAL) - Transaction amount
- `description` (TEXT) - Transaction description
- `category` (TEXT) - Category enum string
- `date` (INTEGER) - Unix timestamp
- `type` (TEXT) - TransactionType (income/expense)

**BudgetsTable**
- `id` (TEXT, PRIMARY KEY) - UUID
- `category` (TEXT) - Category enum string
- `monthlyLimit` (REAL) - Budget limit amount
- `month` (INTEGER) - Month (1-12)
- `year` (INTEGER) - Year

### DAOs
- **TransactionsDao**: CRUD + getByMonth, getByCategory, getRecent(limit)
- **BudgetsDao**: CRUD + getByMonth, getCurrentMonthBudgets

### Database File
**Location**: `lib/data/app_database.dart`
- Database definition with @DriftDatabase annotation
- Table registration
- Database initialization

## Usage

### Domain to Drift Mapping
```dart
// Extension method on domain model
extension TransactionDriftMapper on Transaction {
  TransactionsCompanion toDrift() {
    return TransactionsCompanion.insert(
      id: Value(id),
      amount: amount,
      // ... other fields
    );
  }
}
```

### Querying
```dart
// Via repository
final transactions = await transactionsRepository.getAll();
final recent = await transactionsRepository.getRecent(5);
```

## Migration Strategy
- Drift handles schema changes via `onUpgrade` callback
- Migrations defined in database class
- Schema version tracked in database file

## Testing
- In-memory database for tests: `NativeDatabase.memory()`
- Isolated test database per test case
- See: `test/data/transactions_repository_test.dart`

## Dependencies
- drift: ^2.20.0
- drift_flutter: ^0.2.0
- sqlite3_flutter_libs: ^0.5.24
- drift_dev: ^2.20.0 (build_runner code generation)
