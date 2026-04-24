import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../main.dart';
import 'income.dart';

final incomeListProvider =
    StateNotifierProvider<IncomeListNotifier, List<Income>>((ref) {
      return IncomeListNotifier();
    });

class IncomeListNotifier extends StateNotifier<List<Income>> {
  IncomeListNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await isar.incomes.where().findAllAsync();
      state = items;
    } catch (e) {
      // Keep existing state on error — local DB failures are rare
    }
  }

  Future<void> add(Income income) async {
    try {
      await isar.writeAsync((isar) {
        income.id = isar.incomes.autoIncrement();
        isar.incomes.put(income);
      });
      await _load();
    } catch (e) {
      // Silently fail — state stays unchanged
    }
  }

  Future<void> update(Income income) async {
    try {
      await isar.writeAsync((isar) {
        isar.incomes.put(income);
      });
      await _load();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> delete(int id) async {
    try {
      await isar.writeAsync((isar) {
        isar.incomes.delete(id);
      });
      await _load();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> refresh() async => _load();
}

final totalIncomeProvider = Provider<double>((ref) {
  final incomes = ref.watch(incomeListProvider);
  return incomes.fold(0.0, (sum, e) => sum + e.amount);
});

final totalIncomeByCurrencyProvider = Provider<Map<String, double>>((ref) {
  final incomes = ref.watch(incomeListProvider);
  final map = <String, double>{};
  for (final i in incomes) {
    map[i.currency] = (map[i.currency] ?? 0) + i.amount;
  }
  return map;
});
