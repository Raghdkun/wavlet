import 'package:isar/isar.dart';

part 'expense.g.dart';

enum ExpenseCategory {
  food,
  transport,
  rent,
  health,
  entertainment,
  shopping,
  other,
}

@collection
class Expense {
  int id = 0;

  late String name;
  late double amount;
  String currency = 'USD';
  late ExpenseCategory category;
  String? customCategory;
  late DateTime date;
  String? note;
}
