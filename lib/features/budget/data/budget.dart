import 'package:isar/isar.dart';

part 'budget.g.dart';

enum BudgetPeriod { weekly, monthly }

@collection
class Budget {
  int id = 0;

  late String categoryKey; // matches ExpenseCategory.name or 'custom'
  late double limitAmount;
  String currency = 'USD';

  late BudgetPeriod period;
}
