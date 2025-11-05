import 'dart:io';
import 'package:csv/csv.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/utils/date_helpers.dart';
import 'package:expense_tracker/utils/currency_formatter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Service for exporting transactions to CSV
class ExportService {
  /// Export transactions to CSV file
  /// Returns file path on mobile
  Future<String> exportTransactionsCsv(List<Transaction> transactions) async {
    try {
      if (kIsWeb) {
        throw Exception('CSV export is not supported on web yet');
      }
      
      final csvData = _generateCsvData(transactions);
      final csvString = const ListToCsvConverter().convert(csvData);
      return await _saveCsvMobile(csvString);
    } catch (e) {
      throw Exception('Failed to export transactions: $e');
    }
  }

  /// Generate CSV data from transactions
  List<List<dynamic>> _generateCsvData(List<Transaction> transactions) {
    final List<List<dynamic>> rows = [
      ['Date', 'Description', 'Category', 'Amount', 'Type'],
    ];

    for (final transaction in transactions) {
      rows.add([
        DateHelpers.formatLong(transaction.date),
        transaction.description,
        transaction.category.label,
        CurrencyFormatter.formatWithoutSymbol(transaction.amount),
        transaction.type.label,
      ]);
    }

    return rows;
  }

  /// Save CSV file on mobile platforms
  Future<String> _saveCsvMobile(String csvString) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final fileName = 'expense_tracker_$timestamp.csv';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(csvString);
      return file.path;
    } catch (e) {
      throw Exception('Failed to save CSV file: $e');
    }
  }

}
