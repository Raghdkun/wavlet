import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../main.dart';
import '../../expense/data/expense.dart';
import '../../expense/data/expense_providers.dart';
import 'budget.dart';

final budgetListProvider =
    StateNotifierProvider<BudgetListNotifier, List<Budget>>((ref) {
      return BudgetListNotifier();
    });

class BudgetListNotifier extends StateNotifier<List<Budget>> {
  BudgetListNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final items = await isar.budgets.where().findAllAsync();
    state = items;
  }

  Future<void> add(Budget budget) async {
    await isar.writeAsync((isar) {
      budget.id = isar.budgets.autoIncrement();
      isar.budgets.put(budget);
    });
    await _load();
  }

  Future<void> update(Budget budget) async {
    await isar.writeAsync((isar) {
      isar.budgets.put(budget);
    });
    await _load();
  }

  Future<void> delete(int id) async {
    await isar.writeAsync((isar) {
      isar.budgets.delete(id);
    });
    await _load();
  }
}

/// Returns a map of categoryKey → spent amount for the current budget period.
final budgetSpentProvider = Provider.family<double, Budget>((ref, budget) {
  final expenses = ref.watch(expenseListProvider);
  final now = DateTime.now();

  final DateTime periodStart;
  if (budget.period == BudgetPeriod.weekly) {
    periodStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
  } else {
    periodStart = DateTime(now.year, now.month, 1);
  }

  return expenses
      .where(
        (e) =>
            e.currency == budget.currency &&
            !e.date.isBefore(periodStart) &&
            _categoryKeyFor(e) == budget.categoryKey,
      )
      .fold(0.0, (sum, e) => sum + e.amount);
});

String _categoryKeyFor(Expense e) {
  if (e.customCategory?.trim().isNotEmpty ?? false) return 'custom';
  return e.category.name;
}
