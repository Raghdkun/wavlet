import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../../main.dart';
import '../../budget/data/budget.dart';
import '../../budget/data/budget_providers.dart';
import '../../onboarding/data/user_providers.dart';
import '../data/expense.dart';
import '../data/expense_providers.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final int? editId;

  const AddExpenseScreen({super.key, this.editId});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _nameFocus = FocusNode();
  final _amountFocus = FocusNode();
  final _noteFocus = FocusNode();
  final _customCategoryFocus = FocusNode();
  ExpenseCategory _category = ExpenseCategory.food;
  String _currency = 'USD';
  DateTime _date = DateTime.now();

  bool get _isEdit => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final expense = isar.expenses.get(widget.editId!);
      if (expense != null) {
        _nameController.text = expense.name;
        _amountController.text = expense.amount.toString();
        _noteController.text = expense.note ?? '';
        _category = expense.category;
        _currency = expense.currency;
        _date = expense.date;
        _customCategoryController.text = expense.customCategory ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _customCategoryController.dispose();
    _nameFocus.dispose();
    _amountFocus.dispose();
    _noteFocus.dispose();
    _customCategoryFocus.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final customCategory = _customCategoryController.text.trim();
    if (name.isEmpty || amount == null || amount <= 0) return;

    final expense = Expense()
      ..name = name
      ..amount = amount
      ..currency = _currency
      ..category = _category
      ..date = _date
      ..customCategory = customCategory.isEmpty ? null : customCategory
      ..note = _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim();

    if (_isEdit) {
      expense.id = widget.editId!;
      ref.read(expenseListProvider.notifier).update(expense);
    } else {
      ref.read(expenseListProvider.notifier).add(expense);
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
                        _isEdit ? 'Edit Expense' : 'Add Expense',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  _FieldLabel('Name'),
                  const SizedBox(height: 8),
                  _InputBox(controller: _nameController, focusNode: _nameFocus),
                  const SizedBox(height: 20),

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

                  _FieldLabel('Currency'),
                  const SizedBox(height: 8),
                  _CurrencyToggle(
                    selected: _currency,
                    onChanged: (c) => setState(() => _currency = c),
                  ),
                  const SizedBox(height: 20),

                  _FieldLabel('Category'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ExpenseCategory.values.map((cat) {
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
                  ),
                  const SizedBox(height: 20),

                  _FieldLabel('Note (optional)'),
                  const SizedBox(height: 8),
                  _InputBox(controller: _noteController, focusNode: _noteFocus),

                  // Budget warning
                  _BudgetWarning(
                    category: _category,
                    customCategory: _customCategoryController.text.trim(),
                    currency: _currency,
                    newAmount:
                        double.tryParse(_amountController.text.trim()) ?? 0,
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

class _BudgetWarning extends ConsumerWidget {
  final ExpenseCategory category;
  final String customCategory;
  final String currency;
  final double newAmount;

  const _BudgetWarning({
    required this.category,
    required this.customCategory,
    required this.currency,
    required this.newAmount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetListProvider);
    final catKey = customCategory.isNotEmpty ? 'custom' : category.name;
    final matching = budgets
        .where((b) => b.categoryKey == catKey && b.currency == currency)
        .toList();
    if (matching.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        for (final budget in matching) ...[
          Builder(
            builder: (context) {
              final spent = ref.watch(budgetSpentProvider(budget));
              final afterAdd = spent + newAmount;
              if (afterAdd <= budget.limitAmount)
                return const SizedBox.shrink();
              final symbol = currencySymbol(budget.currency);
              final periodLabel = budget.period == BudgetPeriod.weekly
                  ? 'weekly'
                  : 'monthly';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(AppDimens.p12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimens.r8),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Iconsax.warning_2,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Exceeds $periodLabel budget ($symbol${budget.limitAmount.toStringAsFixed(0)}) — already spent $symbol${spent.toStringAsFixed(0)}',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
