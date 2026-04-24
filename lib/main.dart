import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wavlet/routing/app_router.dart';

import 'features/budget/data/budget.dart';
import 'features/expense/data/expense.dart';
import 'features/income/data/income.dart';
import 'features/recurring/data/recurring_rule.dart';

late Isar isar;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  isar = Isar.open(
    schemas: [IncomeSchema, ExpenseSchema, BudgetSchema, RecurringRuleSchema],
    directory: dir.path,
  );

  runApp(const ProviderScope(child: WavletApp()));
}

class WavletApp extends StatelessWidget {
  const WavletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp.router(
      title: 'Wavlet',
      color: const Color(0xFF6C63FF),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
