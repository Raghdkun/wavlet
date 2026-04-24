import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../main.dart';
import '../../expense/data/expense.dart';
import '../../expense/data/expense_providers.dart';
import '../../income/data/income.dart';
import '../../income/data/income_providers.dart';
import 'recurring_rule.dart';

final recurringRuleListProvider =
    StateNotifierProvider<RecurringRuleNotifier, List<RecurringRule>>((ref) {
      return RecurringRuleNotifier(ref);
    });

class RecurringRuleNotifier extends StateNotifier<List<RecurringRule>> {
  final Ref _ref;

  RecurringRuleNotifier(this._ref) : super([]) {
    _load().then((_) => processOverdue());
  }

  Future<void> _load() async {
    final items = await isar.recurringRules.where().findAllAsync();
    state = items;
  }

  Future<void> add(RecurringRule rule) async {
    await isar.writeAsync((isar) {
      rule.id = isar.recurringRules.autoIncrement();
      isar.recurringRules.put(rule);
    });
    await _load();
  }

  Future<void> update(RecurringRule rule) async {
    await isar.writeAsync((isar) {
      isar.recurringRules.put(rule);
    });
    await _load();
  }

  Future<void> delete(int id) async {
    await isar.writeAsync((isar) {
      isar.recurringRules.delete(id);
    });
    await _load();
  }

  /// Generate overdue transactions and advance nextDue
  Future<void> processOverdue() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final rule in state) {
      if (!rule.isActive) continue;

      while (!rule.nextDue.isAfter(today)) {
        // Create the transaction
        if (rule.type == RecurringType.income) {
          final income = Income()
            ..name = rule.name
            ..amount = rule.amount
            ..currency = rule.currency
            ..category = _parseIncomeCategory(rule.categoryKey)
            ..customCategory = rule.customCategory
            ..frequency = _freqToIncomeFreq(rule.frequency)
            ..date = rule.nextDue;
          _ref.read(incomeListProvider.notifier).add(income);
        } else {
          final expense = Expense()
            ..name = rule.name
            ..amount = rule.amount
            ..currency = rule.currency
            ..category = _parseExpenseCategory(rule.categoryKey)
            ..customCategory = rule.customCategory
            ..note = rule.note
            ..date = rule.nextDue;
          _ref.read(expenseListProvider.notifier).add(expense);
        }

        // Advance nextDue
        rule.nextDue = _advanceDate(rule.nextDue, rule.frequency);
      }

      // Persist updated nextDue
      await isar.writeAsync((isar) {
        isar.recurringRules.put(rule);
      });
    }

    await _load();
  }

  DateTime _advanceDate(DateTime date, RecurringFrequency freq) {
    return switch (freq) {
      RecurringFrequency.daily => date.add(const Duration(days: 1)),
      RecurringFrequency.weekly => date.add(const Duration(days: 7)),
      RecurringFrequency.monthly => DateTime(
        date.year,
        date.month + 1,
        date.day,
      ),
    };
  }

  IncomeCategory _parseIncomeCategory(String key) {
    return IncomeCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => IncomeCategory.other,
    );
  }

  ExpenseCategory _parseExpenseCategory(String key) {
    return ExpenseCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => ExpenseCategory.other,
    );
  }

  IncomeFrequency _freqToIncomeFreq(RecurringFrequency freq) {
    return switch (freq) {
      RecurringFrequency.daily => IncomeFrequency.daily,
      RecurringFrequency.weekly => IncomeFrequency.weekly,
      RecurringFrequency.monthly => IncomeFrequency.monthly,
    };
  }
}
