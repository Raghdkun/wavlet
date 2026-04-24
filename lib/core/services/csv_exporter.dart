import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../features/expense/data/expense.dart';
import '../../features/income/data/income.dart';

class CsvExporter {
  static Future<String> exportTransactions({
    required List<Income> incomes,
    required List<Expense> expenses,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln('Type,Name,Amount,Currency,Category,Date,Note');

    for (final i in incomes) {
      final cat = i.customCategory?.isNotEmpty == true
          ? i.customCategory!
          : i.category.name;
      buffer.writeln(
        'Income,${_escape(i.name)},${i.amount},${i.currency},${_escape(cat)},${i.date.toIso8601String()},',
      );
    }

    for (final e in expenses) {
      final cat = e.customCategory?.isNotEmpty == true
          ? e.customCategory!
          : e.category.name;
      buffer.writeln(
        'Expense,${_escape(e.name)},${e.amount},${e.currency},${_escape(cat)},${e.date.toIso8601String()},${_escape(e.note ?? '')}',
      );
    }

    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/wavlet_export_$timestamp.csv');
    await file.writeAsString(buffer.toString());
    return file.path;
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
