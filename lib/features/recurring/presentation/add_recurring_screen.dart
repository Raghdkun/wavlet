import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../expense/data/expense.dart';
import '../../income/data/income.dart';
import '../../onboarding/data/user_providers.dart';
import '../data/recurring_rule.dart';
import '../data/recurring_providers.dart';

class AddRecurringScreen extends ConsumerStatefulWidget {
  const AddRecurringScreen({super.key});

  @override
  ConsumerState<AddRecurringScreen> createState() => _AddRecurringScreenState();
}

class _AddRecurringScreenState extends ConsumerState<AddRecurringScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _nameFocus = FocusNode();
  final _amountFocus = FocusNode();
  RecurringType _type = RecurringType.expense;
  RecurringFrequency _frequency = RecurringFrequency.monthly;
  String _categoryKey = ExpenseCategory.food.name;
  String _currency = 'USD';

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _nameFocus.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    if (name.isEmpty || amount == null || amount <= 0) return;

    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    final rule = RecurringRule()
      ..name = name
      ..amount = amount
      ..currency = _currency
      ..type = _type
      ..frequency = _frequency
      ..categoryKey = _categoryKey
      ..nextDue = tomorrow;

    ref.read(recurringRuleListProvider.notifier).add(rule);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;

    final categoryOptions = _type == RecurringType.income
        ? IncomeCategory.values.map((c) => c.name).toList()
        : ExpenseCategory.values.map((c) => c.name).toList();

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
                        'New Recurring Rule',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Type toggle
                  _FieldLabel('Type'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final t in RecurringType.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _type = t;
                              _categoryKey = t == RecurringType.income
                                  ? IncomeCategory.salary.name
                                  : ExpenseCategory.food.name;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.p16,
                                vertical: AppDimens.p8,
                              ),
                              decoration: BoxDecoration(
                                color: _type == t
                                    ? AppColors.electricIndigo.withValues(
                                        alpha: 0.2,
                                      )
                                    : AppColors.cardDark,
                                borderRadius: BorderRadius.circular(
                                  AppDimens.r8,
                                ),
                                border: Border.all(
                                  color: _type == t
                                      ? AppColors.electricIndigo
                                      : AppColors.divider,
                                ),
                              ),
                              child: Text(
                                t == RecurringType.income
                                    ? 'Income'
                                    : 'Expense',
                                style: AppTypography.labelMedium.copyWith(
                                  color: _type == t
                                      ? AppColors.electricIndigo
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Name
                  _FieldLabel('Name'),
                  const SizedBox(height: 8),
                  _InputBox(controller: _nameController, focusNode: _nameFocus),
                  const SizedBox(height: 20),

                  // Amount
                  _FieldLabel('Amount'),
                  const SizedBox(height: 8),
                  _InputBox(
                    controller: _amountController,
                    focusNode: _amountFocus,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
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

                  // Category
                  _FieldLabel('Category'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categoryOptions.map((key) {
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

                  // Frequency
                  _FieldLabel('Frequency'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: RecurringFrequency.values.map((f) {
                      final selected = f == _frequency;
                      final label = switch (f) {
                        RecurringFrequency.daily => 'Daily',
                        RecurringFrequency.weekly => 'Weekly',
                        RecurringFrequency.monthly => 'Monthly',
                      };
                      return GestureDetector(
                        onTap: () => setState(() => _frequency = f),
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
                  WavletButton(label: 'Save Rule', onTap: _save),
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

class _InputBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputType? keyboardType;

  const _InputBox({
    required this.controller,
    required this.focusNode,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
        controller: controller,
        focusNode: focusNode,
        style: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary),
        cursorColor: AppColors.electricIndigo,
        backgroundCursorColor: AppColors.cardDark,
        keyboardType: keyboardType,
      ),
    );
  }
}
