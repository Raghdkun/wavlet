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
import '../data/recurring_rule.dart';
import '../data/recurring_providers.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(recurringRuleListProvider);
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
                      'Recurring',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/recurring/add'),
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
          if (rules.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.repeat,
                      size: 48,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No recurring rules yet',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    WavletButton(
                      label: 'Create Rule',
                      isExpanded: false,
                      onTap: () => context.push('/recurring/add'),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.p24),
              sliver: SliverList.separated(
                itemCount: rules.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final rule = rules[index];
                  final typeLabel = rule.type == RecurringType.income
                      ? 'Income'
                      : 'Expense';
                  final freqLabel = switch (rule.frequency) {
                    RecurringFrequency.daily => 'Daily',
                    RecurringFrequency.weekly => 'Weekly',
                    RecurringFrequency.monthly => 'Monthly',
                  };
                  final symbol = currencySymbol(rule.currency);
                  return Dismissible(
                        key: ValueKey(rule.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => showConfirmDialog(
                          context,
                          title: 'Delete Rule',
                          message: 'Remove "${rule.name}" recurring rule?',
                        ),
                        onDismissed: (_) => ref
                            .read(recurringRuleListProvider.notifier)
                            .delete(rule.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: AppDimens.p24),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppDimens.r12),
                          ),
                          child: const Icon(
                            Iconsax.trash,
                            color: AppColors.error,
                          ),
                        ),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      (rule.type == RecurringType.income
                                              ? AppColors.success
                                              : AppColors.error)
                                          .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(
                                    AppDimens.r8,
                                  ),
                                ),
                                child: Icon(
                                  Iconsax.repeat,
                                  color: rule.type == RecurringType.income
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
                                      rule.name,
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '$typeLabel · $freqLabel',
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$symbol${rule.amount.toStringAsFixed(0)}',
                                style: AppTypography.labelLarge.copyWith(
                                  color: rule.type == RecurringType.income
                                      ? AppColors.success
                                      : AppColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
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
}
