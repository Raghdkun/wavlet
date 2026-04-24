import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../expense/data/expense.dart';
import '../../onboarding/data/user_providers.dart';
import '../data/budget.dart';
import '../data/budget_providers.dart';

class AddBudgetScreen extends ConsumerStatefulWidget {
  const AddBudgetScreen({super.key});

  @override
  ConsumerState<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends ConsumerState<AddBudgetScreen> {
  final _limitController = TextEditingController();
  final _limitFocus = FocusNode();
  String _categoryKey = ExpenseCategory.food.name;
  String _currency = 'USD';
  BudgetPeriod _period = BudgetPeriod.monthly;

  @override
  void dispose() {
    _limitController.dispose();
    _limitFocus.dispose();
    super.dispose();
  }

  void _save() {
    final limit = double.tryParse(_limitController.text.trim());
    if (limit == null || limit <= 0) return;

    final budget = Budget()
      ..categoryKey = _categoryKey
      ..limitAmount = limit
      ..currency = _currency
      ..period = _period;

    ref.read(budgetListProvider.notifier).add(budget);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;

    final categories = [...ExpenseCategory.values.map((c) => c.name), 'custom'];

    return Container(
      color: AppColors.deepNavy,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimens.p24,
          padding.top + AppDimens.p16,
          AppDimens.p24,
          padding.bottom + AppDimens.p24,
        ),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: const Icon(
                          Iconsax.arrow_left,
                          color: AppColors.pureWhite,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'New Budget',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Category
                  _FieldLabel('Category'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((key) {
                      final selected = key == _categoryKey;
                      final label = key[0].toUpperCase() + key.substring(1);
                      return GestureDetector(
                        onTap: () => setState(() => _categoryKey = key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.p12,
                            vertical: AppDimens.p8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.electricIndigo.withValues(
                                    alpha: 0.2,
                                  )
                                : AppColors.cardDark,
                            borderRadius: BorderRadius.circular(AppDimens.r8),
                            border: Border.all(
                              color: selected
                                  ? AppColors.electricIndigo
                                  : AppColors.divider,
                            ),
                          ),
                          child: Text(
                            label,
                            style: AppTypography.labelMedium.copyWith(
                              color: selected
                                  ? AppColors.electricIndigo
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Limit amount
                  _FieldLabel('Limit Amount'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.p16,
                      vertical: AppDimens.p16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardDark,
                      borderRadius: BorderRadius.circular(AppDimens.r12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: EditableText(
                      controller: _limitController,
                      focusNode: _limitFocus,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      cursorColor: AppColors.electricIndigo,
                      backgroundCursorColor: AppColors.cardDark,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Currency
                  _FieldLabel('Currency'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final code in const ['USD', 'SYP'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _currency = code),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.p16,
                                vertical: AppDimens.p12,
                              ),
                              decoration: BoxDecoration(
                                color: _currency == code
                                    ? AppColors.electricIndigo.withValues(
                                        alpha: 0.2,
                                      )
                                    : AppColors.cardDark,
                                borderRadius: BorderRadius.circular(
                                  AppDimens.r12,
                                ),
                                border: Border.all(
                                  color: _currency == code
                                      ? AppColors.electricIndigo
                                      : AppColors.divider,
                                  width: _currency == code ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    currencySymbol(code),
                                    style: AppTypography.labelLarge.copyWith(
                                      color: _currency == code
                                          ? AppColors.electricIndigo
                                          : AppColors.textTertiary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    code,
                                    style: AppTypography.labelMedium.copyWith(
                                      color: _currency == code
                                          ? AppColors.electricIndigo
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Period
                  _FieldLabel('Period'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: BudgetPeriod.values.map((p) {
                      final selected = p == _period;
                      final label = p == BudgetPeriod.weekly
                          ? 'Weekly'
                          : 'Monthly';
                      return GestureDetector(
                        onTap: () => setState(() => _period = p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.p12,
                            vertical: AppDimens.p8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.aquaCyan.withValues(alpha: 0.2)
                                : AppColors.cardDark,
                            borderRadius: BorderRadius.circular(AppDimens.r8),
                            border: Border.all(
                              color: selected
                                  ? AppColors.aquaCyan
                                  : AppColors.divider,
                            ),
                          ),
                          child: Text(
                            label,
                            style: AppTypography.labelMedium.copyWith(
                              color: selected
                                  ? AppColors.aquaCyan
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),
                  WavletButton(label: 'Save Budget', onTap: _save),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary),
    );
  }
}
