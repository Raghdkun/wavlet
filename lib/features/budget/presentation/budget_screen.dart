import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../onboarding/data/user_providers.dart';
import '../data/budget.dart';
import '../data/budget_providers.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetListProvider);
    final padding = MediaQuery.of(context).padding;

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
                AppDimens.p16,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(AppDimens.r12),
                      ),
                      child: const Center(
                        child: Icon(
                          Iconsax.arrow_left,
                          color: AppColors.pureWhite,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Budgets',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showAddBudget(context, ref),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimens.p8),
                      decoration: BoxDecoration(
                        color: AppColors.electricIndigo.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppDimens.r12),
                      ),
                      child: const Icon(
                        Iconsax.add,
                        color: AppColors.electricIndigo,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (budgets.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.chart_1,
                      size: 48,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No budgets yet',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    WavletButton(
                      label: 'Create Budget',
                      isExpanded: false,
                      onTap: () => _showAddBudget(context, ref),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.p24),
              sliver: SliverList.separated(
                itemCount: budgets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final budget = budgets[index];
                  return _BudgetCard(budget: budget)
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 50 * index),
                        duration: 300.ms,
                      )
                      .slideX(begin: 0.1, end: 0);
                },
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  void _showAddBudget(BuildContext context, WidgetRef ref) {
    context.push('/budget/add');
  }
}

class _BudgetCard extends ConsumerWidget {
  final Budget budget;
  const _BudgetCard({required this.budget});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spent = ref.watch(budgetSpentProvider(budget));
    final progress = budget.limitAmount > 0
        ? (spent / budget.limitAmount).clamp(0.0, 1.0)
        : 0.0;
    final isOver = spent > budget.limitAmount;
    final symbol = currencySymbol(budget.currency);
    final periodLabel = budget.period == BudgetPeriod.weekly
        ? 'Weekly'
        : 'Monthly';
    final catLabel = budget.categoryKey == 'custom'
        ? 'Custom'
        : budget.categoryKey[0].toUpperCase() + budget.categoryKey.substring(1);

    return Dismissible(
      key: ValueKey(budget.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showConfirmDialog(
        context,
        title: 'Delete Budget',
        message: 'Remove "$catLabel" budget?',
      ),
      onDismissed: (_) =>
          ref.read(budgetListProvider.notifier).delete(budget.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppDimens.p24),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(AppDimens.r12),
        ),
        child: const Icon(Iconsax.trash, color: AppColors.error),
      ),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    catLabel,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  periodLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '$symbol${spent.toStringAsFixed(0)}',
                  style: AppTypography.labelLarge.copyWith(
                    color: isOver ? AppColors.error : AppColors.success,
                  ),
                ),
                Text(
                  ' / $symbol${budget.limitAmount.toStringAsFixed(0)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.r8),
              child: SizedBox(
                height: 6,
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
                            borderRadius: BorderRadius.circular(AppDimens.r8),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (isOver)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Over budget by $symbol${(spent - budget.limitAmount).toStringAsFixed(0)}',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
