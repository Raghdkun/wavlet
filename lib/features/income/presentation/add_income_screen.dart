import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../../main.dart';
import '../../onboarding/data/user_providers.dart';
import '../data/income.dart';
import '../data/income_providers.dart';

class AddIncomeScreen extends ConsumerStatefulWidget {
  final int? editId;

  const AddIncomeScreen({super.key, this.editId});

  @override
  ConsumerState<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends ConsumerState<AddIncomeScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _nameFocus = FocusNode();
  final _amountFocus = FocusNode();
  final _customCategoryFocus = FocusNode();
  IncomeCategory _category = IncomeCategory.salary;
  IncomeFrequency _frequency = IncomeFrequency.monthly;
  String _currency = 'USD';
  DateTime _date = DateTime.now();

  bool get _isEdit => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final income = isar.incomes.get(widget.editId!);
      if (income != null) {
        _nameController.text = income.name;
        _amountController.text = income.amount.toString();
        _category = income.category;
        _frequency = income.frequency;
        _currency = income.currency;
        _date = income.date;
        _customCategoryController.text = income.customCategory ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _customCategoryController.dispose();
    _nameFocus.dispose();
    _amountFocus.dispose();
    _customCategoryFocus.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final customCategory = _customCategoryController.text.trim();
    if (name.isEmpty || amount == null || amount <= 0) return;

    final income = Income()
      ..name = name
      ..amount = amount
      ..currency = _currency
      ..category = _category
      ..frequency = _frequency
      ..date = _date
      ..customCategory = customCategory.isEmpty ? null : customCategory;

    if (_isEdit) {
      income.id = widget.editId!;
      ref.read(incomeListProvider.notifier).update(income);
    } else {
      ref.read(incomeListProvider.notifier).add(income);
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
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
                  // Header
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
                        _isEdit ? 'Edit Income' : 'Add Income',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Name field
                  _FieldLabel('Name'),
                  const SizedBox(height: 8),
                  _InputBox(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    hint: 'e.g. Monthly salary',
                  ),
                  const SizedBox(height: 20),

                  // Amount field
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

                  // Currency toggle
                  _FieldLabel('Currency'),
                  const SizedBox(height: 8),
                  _CurrencyToggle(
                    selected: _currency,
                    onChanged: (c) => setState(() => _currency = c),
                  ),
                  const SizedBox(height: 20),

                  // Category
                  _FieldLabel('Category'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: IncomeCategory.values.map((cat) {
                      final selected = cat == _category;
                      return GestureDetector(
                        onTap: () => setState(() => _category = cat),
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
                            cat.name[0].toUpperCase() + cat.name.substring(1),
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
                  const SizedBox(height: 12),
                  _InputBox(
                    controller: _customCategoryController,
                    focusNode: _customCategoryFocus,
                    hint: 'Custom category (optional)',
                  ),
                  const SizedBox(height: 20),

                  // Frequency
                  _FieldLabel('Frequency'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: IncomeFrequency.values.map((freq) {
                      final selected = freq == _frequency;
                      final label = switch (freq) {
                        IncomeFrequency.daily => 'Daily',
                        IncomeFrequency.weekly => 'Weekly',
                        IncomeFrequency.monthly => 'Monthly',
                        IncomeFrequency.oneTime => 'One-time',
                      };
                      return GestureDetector(
                        onTap: () => setState(() => _frequency = freq),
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
                  WavletButton(label: 'Save', onTap: _save),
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
  final String? hint;
  final TextInputType? keyboardType;

  const _InputBox({
    required this.controller,
    required this.focusNode,
    this.hint,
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

class _CurrencyToggle extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _CurrencyToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final code in const ['USD', 'SYP'])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.p16,
                  vertical: AppDimens.p12,
                ),
                decoration: BoxDecoration(
                  color: selected == code
                      ? AppColors.electricIndigo.withValues(alpha: 0.2)
                      : AppColors.cardDark,
                  borderRadius: BorderRadius.circular(AppDimens.r12),
                  border: Border.all(
                    color: selected == code
                        ? AppColors.electricIndigo
                        : AppColors.divider,
                    width: selected == code ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currencySymbol(code),
                      style: AppTypography.labelLarge.copyWith(
                        color: selected == code
                            ? AppColors.electricIndigo
                            : AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      code,
                      style: AppTypography.labelMedium.copyWith(
                        color: selected == code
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
    );
  }
}
