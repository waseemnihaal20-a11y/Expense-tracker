# Export System

## Overview
CSV export functionality for transactions with platform-specific download handling.

## Service
**Location**: `lib/services/export_service.dart`

### Methods
```dart
Future<String> exportTransactionsCsv(List<Transaction> transactions)
```

Generates CSV file from transaction list and saves/downloads based on platform.

### CSV Format
```csv
Date,Description,Category,Amount,Type
2024-11-01,Grocery Shopping,Food,45.50,Expense
2024-11-01,Salary,Salary,3000.00,Income
```

### Platform Handling

**Mobile (Android/iOS)**:
- Uses `path_provider` to get downloads directory
- Saves file to `Downloads/expense_tracker_YYYYMMDD.csv`
- Returns file path on success

**Web**:
- Generates blob URL
- Triggers browser download via anchor element
- Returns success message

## Usage

### From Settings Page
```dart
final exportService = ExportService();
final transactions = await repository.getAllTransactions();

try {
  final result = await exportService.exportTransactionsCsv(transactions);
  AppToast.show(
    context,
    type: ToastType.success,
    message: 'Exported to $result',
  );
} catch (e) {
  AppToast.show(
    context,
    type: ToastType.error,
    message: 'Export failed: $e',
  );
}
```

## File Naming
Format: `expense_tracker_YYYYMMDD_HHmmss.csv`

Example: `expense_tracker_20241104_143022.csv`

## Error Handling
- Platform detection errors
- File write permission errors
- Invalid data errors
- All errors thrown with descriptive messages

## Testing
**Location**: `test/services/export_service_test.dart`

Tests cover:
- CSV generation with correct format
- Data escaping (commas, quotes)
- Empty transaction list handling
- Date formatting

## Dependencies
- csv: ^6.0.0
- path_provider: ^2.1.4
- path: ^1.9.0
