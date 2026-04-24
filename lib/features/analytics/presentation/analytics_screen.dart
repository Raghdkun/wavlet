import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/glass_card.dart';
import '../../income/data/income.dart';
import '../../income/data/income_providers.dart';
import '../../expense/data/expense.dart';
import '../../expense/data/expense_providers.dart';
import '../../onboarding/data/user_providers.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  bool _isMonthly = true;
  String _selectedCurrency = 'USD';

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomeListProvider);
    final expenses = ref.watch(expenseListProvider);
    final incomeByCurrency = ref.watch(totalIncomeByCurrencyProvider);
    final expenseByCurrency = ref.watch(totalExpenseByCurrencyProvider);
    final padding = MediaQuery.of(context).padding;

    // Filter by selected currency
    final filteredIncomes = incomes
        .where((i) => i.currency == _selectedCurrency)
        .toList();
    final filteredExpenses = expenses
        .where((e) => e.currency == _selectedCurrency)
        .toList();
    final totalIncome = incomeByCurrency[_selectedCurrency] ?? 0.0;
    final totalExpense = expenseByCurrency[_selectedCurrency] ?? 0.0;
    final symbol = currencySymbol(_selectedCurrency);

    return Container(
      color: AppColors.deepNavy,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimens.p24,
                padding.top + AppDimens.p16,
                AppDimens.p24,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analytics',
                    style: AppTypography.h2.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Currency filter
                  Row(
                    children: [
                      for (final code in const ['USD', 'SYP'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCurrency = code),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.p16,
                                vertical: AppDimens.p8,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedCurrency == code
                                    ? AppColors.electricIndigo.withValues(
                                        alpha: 0.2,
                                      )
                                    : AppColors.cardDark,
                                borderRadius: BorderRadius.circular(
                                  AppDimens.r8,
                                ),
                                border: Border.all(
                                  color: _selectedCurrency == code
                                      ? AppColors.electricIndigo
                                      : AppColors.divider,
                                ),
                              ),
                              child: Text(
                                '${currencySymbol(code)} $code',
                                style: AppTypography.labelMedium.copyWith(
                                  color: _selectedCurrency == code
                                      ? AppColors.electricIndigo
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Summary card
                  GlassCard(
                        child: Column(
                          children: [
                            _SummaryRow(
                              label: 'Total Income',
                              value: '$symbol${totalIncome.toStringAsFixed(2)}',
                              color: AppColors.success,
                            ),
                            const SizedBox(height: 12),
                            _SummaryRow(
                              label: 'Total Expenses',
                              value:
                                  '$symbol${totalExpense.toStringAsFixed(2)}',
                              color: AppColors.error,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppDimens.p12,
                              ),
                              child: Container(
                                height: 1,
                                color: AppColors.divider,
                              ),
                            ),
                            _SummaryRow(
                              label: 'Net',
                              value:
                                  '$symbol${(totalIncome - totalExpense).toStringAsFixed(2)}',
                              color: totalIncome >= totalExpense
                                  ? AppColors.success
                                  : AppColors.error,
                              isBold: true,
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.05, end: 0, duration: 400.ms),
                  const SizedBox(height: 24),

                  // Period toggle
                  Row(
                    children: [
                      _PeriodToggle(
                        label: 'Monthly',
                        isActive: _isMonthly,
                        onTap: () => setState(() => _isMonthly = true),
                      ),
                      const SizedBox(width: 8),
                      _PeriodToggle(
                        label: 'Weekly',
                        isActive: !_isMonthly,
                        onTap: () => setState(() => _isMonthly = false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Bar chart
                  Text(
                    'Income vs Expenses',
                    style: AppTypography.h4.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                        height: 220,
                        child: _BarChartWidget(
                          incomes: filteredIncomes,
                          expenses: filteredExpenses,
                          isMonthly: _isMonthly,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 500.ms)
                      .scaleXY(
                        begin: 0.95,
                        end: 1,
                        delay: 200.ms,
                        duration: 500.ms,
                      ),
                  const SizedBox(height: 32),

                  // Expense by category donut
                  Text(
                    'Expense Breakdown',
                    style: AppTypography.h4.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                        height: 220,
                        child: _DonutChartWidget(
                          expenses: filteredExpenses,
                          symbol: symbol,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 500.ms)
                      .scaleXY(
                        begin: 0.95,
                        end: 1,
                        delay: 400.ms,
                        duration: 500.ms,
                      ),
                  const SizedBox(height: 24),

                  // Income by category donut
                  Text(
                    'Income Breakdown',
                    style: AppTypography.h4.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                        height: 220,
                        child: _IncomeDonutChartWidget(
                          incomes: filteredIncomes,
                          symbol: symbol,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 550.ms, duration: 500.ms)
                      .scaleXY(
                        begin: 0.95,
                        end: 1,
                        delay: 550.ms,
                        duration: 500.ms,
                      ),
                  const SizedBox(height: 32),

                  // Trend comparison
                  Text(
                    'Trend Comparison',
                    style: AppTypography.h4.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _TrendComparisonWidget(
                    incomes: filteredIncomes,
                    expenses: filteredExpenses,
                    isMonthly: _isMonthly,
                    symbol: symbol,
                  ).animate().fadeIn(delay: 650.ms, duration: 500.ms),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: (isBold ? AppTypography.labelLarge : AppTypography.bodyMedium)
              .copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: (isBold ? AppTypography.amountSmall : AppTypography.labelLarge)
              .copyWith(color: color),
        ),
      ],
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _PeriodToggle({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.p16,
          vertical: AppDimens.p8,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.electricIndigo.withValues(alpha: 0.2)
              : AppColors.cardDark,
          borderRadius: BorderRadius.circular(AppDimens.r8),
          border: Border.all(
            color: isActive ? AppColors.electricIndigo : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isActive
                ? AppColors.electricIndigo
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _BarChartWidget extends StatelessWidget {
  final List<Income> incomes;
  final List<Expense> expenses;
  final bool isMonthly;

  const _BarChartWidget({
    required this.incomes,
    required this.expenses,
    required this.isMonthly,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final groups = <BarChartGroupData>[];

    if (isMonthly) {
      // Last 6 months
      for (int i = 5; i >= 0; i--) {
        final month = DateTime(now.year, now.month - i, 1);
        final monthEnd = DateTime(month.year, month.month + 1, 0);

        final inc = incomes
            .where(
              (e) =>
                  e.date.isAfter(month.subtract(const Duration(days: 1))) &&
                  e.date.isBefore(monthEnd.add(const Duration(days: 1))),
            )
            .fold(0.0, (s, e) => s + e.amount);

        final exp = expenses
            .where(
              (e) =>
                  e.date.isAfter(month.subtract(const Duration(days: 1))) &&
                  e.date.isBefore(monthEnd.add(const Duration(days: 1))),
            )
            .fold(0.0, (s, e) => s + e.amount);

        groups.add(
          BarChartGroupData(
            x: 5 - i,
            barRods: [
              BarChartRodData(
                toY: inc,
                color: AppColors.success,
                width: 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
              BarChartRodData(
                toY: exp,
                color: AppColors.error,
                width: 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        );
      }
    } else {
      // Last 4 weeks
      for (int i = 3; i >= 0; i--) {
        final weekStart = now.subtract(Duration(days: now.weekday - 1 + i * 7));
        final weekEnd = weekStart.add(const Duration(days: 6));

        final inc = incomes
            .where(
              (e) =>
                  e.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
                  e.date.isBefore(weekEnd.add(const Duration(days: 1))),
            )
            .fold(0.0, (s, e) => s + e.amount);

        final exp = expenses
            .where(
              (e) =>
                  e.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
                  e.date.isBefore(weekEnd.add(const Duration(days: 1))),
            )
            .fold(0.0, (s, e) => s + e.amount);

        groups.add(
          BarChartGroupData(
            x: 3 - i,
            barRods: [
              BarChartRodData(
                toY: inc,
                color: AppColors.success,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
              BarChartRodData(
                toY: exp,
                color: AppColors.error,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        );
      }
    }

    return BarChart(
      BarChartData(
        barGroups: groups,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final style = AppTypography.labelSmall.copyWith(
                  color: AppColors.textTertiary,
                );
                if (isMonthly) {
                  final month = DateTime(
                    now.year,
                    now.month - (5 - value.toInt()),
                    1,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(DateFormat('MMM').format(month), style: style),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('W${value.toInt() + 1}', style: style),
                  );
                }
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(enabled: false),
      ),
    );
  }
}

class _DonutChartWidget extends StatelessWidget {
  final List<Expense> expenses;
  final String symbol;

  const _DonutChartWidget({required this.expenses, required this.symbol});

  static const _categoryColors = <ExpenseCategory, Color>{
    ExpenseCategory.food: Color(0xFFFF6B6B),
    ExpenseCategory.transport: Color(0xFF4ECDC4),
    ExpenseCategory.rent: Color(0xFF45B7D1),
    ExpenseCategory.health: Color(0xFFFF9F43),
    ExpenseCategory.entertainment: Color(0xFFA55EEA),
    ExpenseCategory.shopping: Color(0xFFFD79A8),
    ExpenseCategory.other: Color(0xFF636E72),
  };

  @override
  Widget build(BuildContext context) {
    final byCategory = <ExpenseCategory, double>{};
    for (final e in expenses) {
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
    }

    if (byCategory.isEmpty) {
      return Center(
        child: Text(
          'No expense data',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    final sections = byCategory.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        color: _categoryColors[e.key] ?? AppColors.textTertiary,
        radius: 40,
        title: '',
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 50,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: byCategory.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _categoryColors[e.key],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.key.name[0].toUpperCase() + e.key.name.substring(1),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '$symbol${e.value.toStringAsFixed(0)}',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _IncomeDonutChartWidget extends StatelessWidget {
  final List<Income> incomes;
  final String symbol;

  const _IncomeDonutChartWidget({required this.incomes, required this.symbol});

  static const _categoryColors = <IncomeCategory, Color>{
    IncomeCategory.salary: Color(0xFF2ECC71),
    IncomeCategory.freelance: Color(0xFF00B894),
    IncomeCategory.investment: Color(0xFF0984E3),
    IncomeCategory.gift: Color(0xFFFDCB6E),
    IncomeCategory.other: Color(0xFF6C5CE7),
  };

  @override
  Widget build(BuildContext context) {
    final byCategory = <IncomeCategory, double>{};
    for (final i in incomes) {
      byCategory[i.category] = (byCategory[i.category] ?? 0) + i.amount;
    }

    if (byCategory.isEmpty) {
      return Center(
        child: Text(
          'No income data',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    final sections = byCategory.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        color: _categoryColors[e.key] ?? AppColors.textTertiary,
        radius: 40,
        title: '',
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 50,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: byCategory.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _categoryColors[e.key],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.key.name[0].toUpperCase() + e.key.name.substring(1),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '$symbol${e.value.toStringAsFixed(0)}',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _TrendComparisonWidget extends StatelessWidget {
  final List<Income> incomes;
  final List<Expense> expenses;
  final bool isMonthly;
  final String symbol;

  const _TrendComparisonWidget({
    required this.incomes,
    required this.expenses,
    required this.isMonthly,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    late DateTime currentStart, previousStart;

    if (isMonthly) {
      currentStart = DateTime(now.year, now.month, 1);
      previousStart = DateTime(now.year, now.month - 1, 1);
    } else {
      final weekday = now.weekday;
      currentStart = DateTime(now.year, now.month, now.day - weekday + 1);
      previousStart = currentStart.subtract(const Duration(days: 7));
    }

    final curIncome = incomes
        .where((i) => !i.date.isBefore(currentStart))
        .fold(0.0, (s, i) => s + i.amount);
    final prevIncome = incomes
        .where(
          (i) =>
              !i.date.isBefore(previousStart) && i.date.isBefore(currentStart),
        )
        .fold(0.0, (s, i) => s + i.amount);

    final curExpense = expenses
        .where((e) => !e.date.isBefore(currentStart))
        .fold(0.0, (s, e) => s + e.amount);
    final prevExpense = expenses
        .where(
          (e) =>
              !e.date.isBefore(previousStart) && e.date.isBefore(currentStart),
        )
        .fold(0.0, (s, e) => s + e.amount);

    return Column(
      children: [
        _TrendRow(
          label: 'Income',
          current: curIncome,
          previous: prevIncome,
          symbol: symbol,
          positiveIsGood: true,
        ),
        const SizedBox(height: 8),
        _TrendRow(
          label: 'Expenses',
          current: curExpense,
          previous: prevExpense,
          symbol: symbol,
          positiveIsGood: false,
        ),
        const SizedBox(height: 8),
        _TrendRow(
          label: 'Net',
          current: curIncome - curExpense,
          previous: prevIncome - prevExpense,
          symbol: symbol,
          positiveIsGood: true,
        ),
      ],
    );
  }
}

class _TrendRow extends StatelessWidget {
  final String label;
  final double current;
  final double previous;
  final String symbol;
  final bool positiveIsGood;

  const _TrendRow({
    required this.label,
    required this.current,
    required this.previous,
    required this.symbol,
    required this.positiveIsGood,
  });

  @override
  Widget build(BuildContext context) {
    final delta = previous > 0
        ? ((current - previous) / previous * 100)
        : (current > 0 ? 100.0 : 0.0);
    final isUp = delta > 0;
    final isGood = positiveIsGood ? isUp : !isUp;

    return GlassCard(
      padding: const EdgeInsets.all(AppDimens.p12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$symbol${current.toStringAsFixed(0)}',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.p8,
              vertical: AppDimens.p4,
            ),
            decoration: BoxDecoration(
              color: (isGood ? AppColors.success : AppColors.error).withValues(
                alpha: 0.15,
              ),
              borderRadius: BorderRadius.circular(AppDimens.r8),
            ),
            child: Text(
              '${isUp ? '+' : ''}${delta.toStringAsFixed(1)}%',
              style: AppTypography.labelSmall.copyWith(
                color: isGood ? AppColors.success : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
