import 'package:isar/isar.dart';

part 'income.g.dart';

enum IncomeFrequency { daily, weekly, monthly, oneTime }

enum IncomeCategory { salary, freelance, investment, gift, other }

@collection
class Income {
  int id = 0;

  late String name;
  late double amount;
  String currency = 'USD';
  late IncomeFrequency frequency;
  late IncomeCategory category;
  String? customCategory;
  late DateTime date;
}
