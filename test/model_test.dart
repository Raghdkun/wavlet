import 'package:flutter_test/flutter_test.dart';
import 'package:wavlet/features/income/data/income.dart';
import 'package:wavlet/features/expense/data/expense.dart';
import 'package:wavlet/features/onboarding/data/user_providers.dart';

void main() {
  group('Income model', () {
    test('default id is 0 (auto-increment sentinel)', () {
      final income = Income();
      expect(income.id, 0);
    });

    test('fields can be set via cascade', () {
      final now = DateTime.now();
      final income = Income()
        ..name = 'Salary'
        ..amount = 5000.0
        ..currency = 'USD'
        ..category = IncomeCategory.salary
        ..frequency = IncomeFrequency.monthly
        ..date = now;

      expect(income.name, 'Salary');
      expect(income.amount, 5000.0);
      expect(income.currency, 'USD');
      expect(income.category, IncomeCategory.salary);
      expect(income.frequency, IncomeFrequency.monthly);
      expect(income.date, now);
    });

    test('default currency is USD', () {
      final income = Income();
      expect(income.currency, 'USD');
    });

    test('id can be assigned for edits', () {
      final income = Income()..id = 42;
      expect(income.id, 42);
    });
  });

  group('Expense model', () {
    test('default id is 0 (auto-increment sentinel)', () {
      final expense = Expense();
      expect(expense.id, 0);
    });

    test('fields can be set via cascade', () {
      final now = DateTime.now();
      final expense = Expense()
        ..name = 'Groceries'
        ..amount = 120.50
        ..currency = 'SYP'
        ..category = ExpenseCategory.food
        ..date = now
        ..note = 'Weekly shopping';

      expect(expense.name, 'Groceries');
      expect(expense.amount, 120.50);
      expect(expense.currency, 'SYP');
      expect(expense.category, ExpenseCategory.food);
      expect(expense.date, now);
      expect(expense.note, 'Weekly shopping');
    });

    test('note defaults to null', () {
      final expense = Expense();
      expect(expense.note, isNull);
    });

    test('default currency is USD', () {
      final expense = Expense();
      expect(expense.currency, 'USD');
    });
  });

  group('currencySymbol', () {
    test('returns \$ for USD', () {
      expect(currencySymbol('USD'), '\$');
    });

    test('returns £S for SYP', () {
      expect(currencySymbol('SYP'), '£S');
    });

    test('returns \$ for unknown code', () {
      expect(currencySymbol('EUR'), '\$');
    });
  });

  group('IncomeCategory', () {
    test('has expected values', () {
      expect(IncomeCategory.values, hasLength(5));
      expect(IncomeCategory.values, contains(IncomeCategory.salary));
      expect(IncomeCategory.values, contains(IncomeCategory.freelance));
      expect(IncomeCategory.values, contains(IncomeCategory.investment));
      expect(IncomeCategory.values, contains(IncomeCategory.gift));
      expect(IncomeCategory.values, contains(IncomeCategory.other));
    });
  });

  group('IncomeFrequency', () {
    test('has expected values', () {
      expect(IncomeFrequency.values, hasLength(4));
      expect(IncomeFrequency.values, contains(IncomeFrequency.daily));
      expect(IncomeFrequency.values, contains(IncomeFrequency.weekly));
      expect(IncomeFrequency.values, contains(IncomeFrequency.monthly));
      expect(IncomeFrequency.values, contains(IncomeFrequency.oneTime));
    });
  });

  group('ExpenseCategory', () {
    test('has expected values', () {
      expect(ExpenseCategory.values, hasLength(7));
      expect(ExpenseCategory.values, contains(ExpenseCategory.food));
      expect(ExpenseCategory.values, contains(ExpenseCategory.transport));
      expect(ExpenseCategory.values, contains(ExpenseCategory.rent));
      expect(ExpenseCategory.values, contains(ExpenseCategory.health));
      expect(ExpenseCategory.values, contains(ExpenseCategory.entertainment));
      expect(ExpenseCategory.values, contains(ExpenseCategory.shopping));
      expect(ExpenseCategory.values, contains(ExpenseCategory.other));
    });
  });
}
