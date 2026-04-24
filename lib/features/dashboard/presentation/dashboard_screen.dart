import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/changelog_popup.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/painters/wave_painter.dart';
import '../../budget/data/budget_providers.dart';
import '../../income/data/income_providers.dart';
import '../../expense/data/expense_providers.dart';
import '../../onboarding/data/user_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) showChangelogIfNeeded(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userNameProvider).valueOrNull ?? 'Friend';
    final incomeByCurrency = ref.watch(totalIncomeByCurrencyProvider);
    final expenseByCurrency = ref.watch(totalExpenseByCurrencyProvider);
    final incomes = ref.watch(incomeListProvider);
    final expenses = ref.watch(expenseListProvider);
    final padding = MediaQuery.of(context).padding;

    // Compute net per currency
    final allCurrencies = {...incomeByCurrency.keys, ...expenseByCurrency.keys};
    if (allCurrencies.isEmpty) allCurrencies.add('USD');
    final netByCurrency = <String, double>{};
    for (final c in allCurrencies) {
      netByCurrency[c] =
          (incomeByCurrency[c] ?? 0) - (expenseByCurrency[c] ?? 0);
    }

    // Merge and sort recent transactions
    final allTransactions = <_Transaction>[
      ...incomes.map(
        (i) => _Transaction(
          name: i.name,
          amount: i.amount,
          currency: i.currency,
          date: i.date,
          isIncome: true,
        ),
      ),
      ...expenses.map(
        (e) => _Transaction(
          name: e.name,
          amount: e.amount,
          currency: e.currency,
          date: e.date,
          isIncome: false,
        ),
      ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    final recent = allTransactions.take(5).toList();

    // Balance health based on total amounts (USD-biased for simplicity)
    final totalIncome = incomes.fold(0.0, (s, e) => s + e.amount);
    final totalExpense = expenses.fold(0.0, (s, e) => s + e.amount);
    final netBalance = totalIncome - totalExpense;
    final health = totalIncome > 0
        ? (netBalance / totalIncome).clamp(0.0, 1.0)
        : 0.5;

    return Container(
      color: AppColors.deepNavy,
      child: Stack(
        children: [
          // Wave background based on balance health
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300,
            child: _AnimatedHealthWave(health: health),
          ),
          CustomScrollView(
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
                      // Greeting + update button
                      Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hello, $userName',
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Dashboard',
                                    style: AppTypography.h2.copyWith(
                                      color: AppColors.pureWhite,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => context.push('/settings'),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.cardDark,
                                        borderRadius: BorderRadius.circular(
                                          AppDimens.r12,
                                        ),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Iconsax.setting_2,
                                          color: AppColors.textSecondary,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => context.push('/updates'),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.cardDark,
                                        borderRadius: BorderRadius.circular(
                                          AppDimens.r12,
                                        ),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Iconsax.arrow_down,
                                          color: AppColors.textSecondary,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: -0.1, end: 0, duration: 400.ms),
                      const SizedBox(height: 24),

                      // Net Balance card
                      GlassCard(
                            padding: const EdgeInsets.all(AppDimens.p24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Net Balance',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...netByCurrency.entries.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '${currencySymbol(e.key)}${e.value.toStringAsFixed(2)}',
                                      style: AppTypography.amount.copyWith(
                                        color: e.value >= 0
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Per-currency income/expense breakdown
                                ...allCurrencies.map(
                                  (c) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _MetricChip(
                                            label: 'Income ($c)',
                                            value:
                                                '${currencySymbol(c)}${(incomeByCurrency[c] ?? 0).toStringAsFixed(0)}',
                                            color: AppColors.success,
                                            icon: Iconsax.arrow_down,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _MetricChip(
                                            label: 'Expenses ($c)',
                                            value:
                                                '${currencySymbol(c)}${(expenseByCurrency[c] ?? 0).toStringAsFixed(0)}',
                                            color: AppColors.error,
                                            icon: Iconsax.arrow_up_1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 150.ms, duration: 500.ms)
                          .slideY(begin: 0.05, end: 0, duration: 500.ms),
                      const SizedBox(height: 24),

                      // Quick add
                      Row(
                            children: [
                              Expanded(
                                child: _QuickAddButton(
                                  label: 'Add Income',
                                  icon: Iconsax.wallet_add,
                                  color: AppColors.success,
                                  onTap: () => context.push('/income/add'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _QuickAddButton(
                                  label: 'Add Expense',
                                  icon: Iconsax.wallet_minus,
                                  color: AppColors.error,
                                  onTap: () => context.push('/expense/add'),
                                ),
                              ),
                            ],
                          )
                          .animate()
                          .fadeIn(delay: 300.ms, duration: 400.ms)
                          .slideY(begin: 0.1, end: 0, duration: 400.ms),
                      const SizedBox(height: 24),

                      // Budget progress
                      _BudgetProgressSection(),

                      // Recent transactions header
                      Text(
                        'Recent Transactions',
                        style: AppTypography.h4.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ).animate().fadeIn(delay: 450.ms, duration: 400.ms),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (recent.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.p48),
                    child: Center(
                      child: Text(
                        'No transactions yet.\nAdd your first income or expense!',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.p24,
                  ),
                  sliver: SliverList.separated(
                    itemCount: recent.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final tx = recent[index];
                      return Container(
                        padding: const EdgeInsets.all(AppDimens.p16),
                        decoration: BoxDecoration(
                          color: AppColors.cardDark,
                          borderRadius: BorderRadius.circular(AppDimens.r12),
                          border: Border.all(
                            color: AppColors.divider.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                    (tx.isIncome
                                            ? AppColors.success
                                            : AppColors.error)
                                        .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(
                                  AppDimens.r8,
                                ),
                              ),
                              child: Icon(
                                tx.isIncome
                                    ? Iconsax.arrow_down
                                    : Iconsax.arrow_up_1,
                                color: tx.isIncome
                                    ? AppColors.success
                                    : AppColors.error,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.name,
                                    style: AppTypography.labelLarge.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('MMM d').format(tx.date),
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${tx.isIncome ? '+' : '-'}${currencySymbol(tx.currency)}${tx.amount.toStringAsFixed(2)}',
                              style: AppTypography.labelLarge.copyWith(
                                color: tx.isIncome
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetProgressSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetListProvider);
    if (budgets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Budgets',
              style: AppTypography.h4.copyWith(color: AppColors.pureWhite),
            ),
            GestureDetector(
              onTap: () => context.push('/budgets'),
              child: Text(
                'See all',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.electricIndigo,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...budgets.take(3).map((budget) {
          final spent = ref.watch(budgetSpentProvider(budget));
          final progress = budget.limitAmount > 0
              ? (spent / budget.limitAmount).clamp(0.0, 1.0)
              : 0.0;
          final isOver = spent > budget.limitAmount;
          final symbol = currencySymbol(budget.currency);
          final label =
              budget.categoryKey[0].toUpperCase() +
              budget.categoryKey.substring(1);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(AppDimens.p12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '$symbol${spent.toStringAsFixed(0)} / $symbol${budget.limitAmount.toStringAsFixed(0)}',
                        style: AppTypography.labelSmall.copyWith(
                          color: isOver
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.r8),
                    child: SizedBox(
                      height: 4,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              Container(
                                width: constraints.maxWidth,
                                color: AppColors.divider,
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                width: constraints.maxWidth * progress,
                                decoration: BoxDecoration(
                                  color: isOver
                                      ? AppColors.error
                                      : AppColors.aquaCyan,
                                  borderRadius: BorderRadius.circular(
                                    AppDimens.r8,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Transaction {
  final String name;
  final double amount;
  final String currency;
  final DateTime date;
  final bool isIncome;

  _Transaction({
    required this.name,
    required this.amount,
    required this.currency,
    required this.date,
    required this.isIncome,
  });
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.p12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimens.r12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: AppTypography.labelLarge.copyWith(color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAddButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimens.p16,
          horizontal: AppDimens.p12,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimens.r16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedHealthWave extends StatefulWidget {
  final double health;

  const _AnimatedHealthWave({required this.health});

  @override
  State<_AnimatedHealthWave> createState() => _AnimatedHealthWaveState();
}

class _AnimatedHealthWaveState extends State<_AnimatedHealthWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: WaveBackgroundPainter(
            animationValue: _controller.value,
            fillPercent: 0.15 + widget.health * 0.2,
            color1: Color.lerp(
              AppColors.error,
              AppColors.electricIndigo,
              widget.health,
            ),
            color2: Color.lerp(
              AppColors.warning,
              AppColors.aquaCyan,
              widget.health,
            ),
          ),
        );
      },
    );
  }
}
