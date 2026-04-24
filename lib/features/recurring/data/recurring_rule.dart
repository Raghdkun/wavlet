import 'package:isar/isar.dart';

part 'recurring_rule.g.dart';

enum RecurringType { income, expense }

enum RecurringFrequency { daily, weekly, monthly }

@collection
class RecurringRule {
  int id = 0;

  late RecurringType type;

  late RecurringFrequency frequency;

  late String name;
  late double amount;
  String currency = 'USD';

  /// Category stored as string key (e.g. 'food', 'salary')
  late String categoryKey;
  String? customCategory;
  String? note;

  /// The next date this rule should produce a transaction
  late DateTime nextDue;

  bool isActive = true;
}
