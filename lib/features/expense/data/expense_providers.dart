import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../main.dart';
import 'expense.dart';

final expenseListProvider =
    StateNotifierProvider<ExpenseListNotifier, List<Expense>>((ref) {
      return ExpenseListNotifier();
    });

class ExpenseListNotifier extends StateNotifier<List<Expense>> {
  ExpenseListNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await isar.expenses.where().findAllAsync();
      state = items;
    } catch (e) {
      // Keep existing state on error
    }
  }

  Future<void> add(Expense expense) async {
    try {
      await isar.writeAsync((isar) {
        expense.id = isar.expenses.autoIncrement();
        isar.expenses.put(expense);
      });
      await _load();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> update(Expense expense) async {
    try {
      await isar.writeAsync((isar) {
        isar.expenses.put(expense);
      });
      await _load();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> delete(int id) async {
    try {
      await isar.writeAsync((isar) {
        isar.expenses.delete(id);
      });
      await _load();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> refresh() async => _load();
}

final totalExpenseProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseListProvider);
  return expenses.fold(0.0, (sum, e) => sum + e.amount);
});

final totalExpenseByCurrencyProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(expenseListProvider);
  final map = <String, double>{};
  for (final e in expenses) {
    map[e.currency] = (map[e.currency] ?? 0) + e.amount;
  }
  return map;
});
