import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/glass_card.dart';
import '../data/expense.dart';
import '../data/expense_providers.dart';
import '../../onboarding/data/user_providers.dart';

enum _DateRangePreset { last7Days, last30Days, last90Days, all }

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  _DateRangePreset _range = _DateRangePreset.last30Days;
  String _categoryFilter = 'all';
  final _minAmountController = TextEditingController();
  final _maxAmountController = TextEditingController();
  final _minAmountFocus = FocusNode();
  final _maxAmountFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _minAmountController.addListener(_onAmountFilterChanged);
    _maxAmountController.addListener(_onAmountFilterChanged);
  }

  @override
  void dispose() {
    _minAmountController.removeListener(_onAmountFilterChanged);
    _maxAmountController.removeListener(_onAmountFilterChanged);
    _minAmountController.dispose();
    _maxAmountController.dispose();
    _minAmountFocus.dispose();
    _maxAmountFocus.dispose();
    super.dispose();
  }

  void _onAmountFilterChanged() {
    if (mounted) setState(() {});
  }

  double? _parseAmount(String value) {
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0) return null;
    return parsed;
  }

  List<Expense> _applyDateFilter(List<Expense> items) {
    if (_range == _DateRangePreset.all) return items;

    final now = DateTime.now();
    final days = switch (_range) {
      _DateRangePreset.last7Days => 7,
      _DateRangePreset.last30Days => 30,
      _DateRangePreset.last90Days => 90,
      _DateRangePreset.all => 0,
    };
    final cutoff = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days));

    return items.where((item) => !item.date.isBefore(cutoff)).toList();
  }

  String _categoryKeyFor(Expense item) {
    if (item.customCategory?.trim().isNotEmpty ?? false) return 'custom';
    return item.category.name;
  }

  List<Expense> _applyFilters(List<Expense> items) {
    final dateFiltered = _applyDateFilter(items);
    final categoryFiltered = _categoryFilter == 'all'
        ? dateFiltered
        : dateFiltered
              .where((item) => _categoryKeyFor(item) == _categoryFilter)
              .toList();

    final minAmount = _parseAmount(_minAmountController.text);
    final maxAmount = _parseAmount(_maxAmountController.text);

    return categoryFiltered.where((item) {
      if (minAmount != null && item.amount < minAmount) return false;
      if (maxAmount != null && item.amount > maxAmount) return false;
      return true;
    }).toList();
  }

  Map<String, double> _totalByCurrency(List<Expense> items) {
    final map = <String, double>{};
    for (final item in items) {
      map[item.currency] = (map[item.currency] ?? 0) + item.amount;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseListProvider);
    final filteredExpenses = _applyFilters(expenses);
    final expenseByCurrency = _totalByCurrency(filteredExpenses);
    final hasCustomCategory = expenses.any(
      (item) => item.customCategory?.trim().isNotEmpty ?? false,
    );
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Expenses',
                        style: AppTypography.h2.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/expense/add'),
                        child: Container(
                          padding: const EdgeInsets.all(AppDimens.p8),
                          decoration: BoxDecoration(
                            color: AppColors.electricIndigo.withValues(
                              alpha: 0.2,
                            ),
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
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppDimens.r12),
                          ),
                          child: const Icon(
                            Iconsax.arrow_up_1,
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Expenses',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (expenseByCurrency.isEmpty)
                              Text(
                                '\$0.00',
                                style: AppTypography.amountSmall.copyWith(
                                  color: AppColors.error,
                                ),
                              )
                            else
                              ...expenseByCurrency.entries.map(
                                (e) => Text(
                                  '${currencySymbol(e.key)}${e.value.toStringAsFixed(2)}',
                                  style: AppTypography.amountSmall.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DatePresetBar(
                    selected: _range,
                    onChanged: (next) => setState(() => _range = next),
                  ),
                  const SizedBox(height: 8),
                  _ExpenseCategoryFilterBar(
                    selected: _categoryFilter,
                    includeCustom: hasCustomCategory,
                    onChanged: (next) => setState(() => _categoryFilter = next),
                  ),
                  const SizedBox(height: 8),
                  _AmountRangeBar(
                    minController: _minAmountController,
                    maxController: _maxAmountController,
                    minFocus: _minAmountFocus,
                    maxFocus: _maxAmountFocus,
                    onClear: () {
                      _minAmountController.clear();
                      _maxAmountController.clear();
                    },
                  ),
                ],
              ),
            ),
          ),
          if (filteredExpenses.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.wallet_minus,
                      size: 48,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No expenses for this range',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.p24),
              sliver: SliverList.separated(
                itemCount: filteredExpenses.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final expense = filteredExpenses[index];
                  return _ExpenseRow(
                        expense: expense,
                        symbol: currencySymbol(expense.currency),
                        onTap: () =>
                            context.push('/expense/edit', extra: expense.id),
                        onDismiss: () {
                          ref
                              .read(expenseListProvider.notifier)
                              .delete(expense.id);
                        },
                      )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 50 * index),
                        duration: 300.ms,
                      )
                      .slideX(
                        begin: 0.1,
                        end: 0,
                        delay: Duration(milliseconds: 50 * index),
                        duration: 300.ms,
                      );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DatePresetBar extends StatelessWidget {
  final _DateRangePreset selected;
  final ValueChanged<_DateRangePreset> onChanged;

  const _DatePresetBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _PresetChip(
          label: '7D',
          selected: selected == _DateRangePreset.last7Days,
          onTap: () => onChanged(_DateRangePreset.last7Days),
        ),
        _PresetChip(
          label: '30D',
          selected: selected == _DateRangePreset.last30Days,
          onTap: () => onChanged(_DateRangePreset.last30Days),
        ),
        _PresetChip(
          label: '90D',
          selected: selected == _DateRangePreset.last90Days,
          onTap: () => onChanged(_DateRangePreset.last90Days),
        ),
        _PresetChip(
          label: 'All',
          selected: selected == _DateRangePreset.all,
          onTap: () => onChanged(_DateRangePreset.all),
        ),
      ],
    );
  }
}

class _ExpenseCategoryFilterBar extends StatelessWidget {
  final String selected;
  final bool includeCustom;
  final ValueChanged<String> onChanged;

  const _ExpenseCategoryFilterBar({
    required this.selected,
    required this.includeCustom,
    required this.onChanged,
  });

  String _labelFor(String key) {
    if (key == 'all') return 'Category: All';
    if (key == 'custom') return 'Custom';
    return key[0].toUpperCase() + key.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final keys = <String>['all', ...ExpenseCategory.values.map((e) => e.name)];
    if (includeCustom) keys.add('custom');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: keys
          .map(
            (key) => _PresetChip(
              label: _labelFor(key),
              selected: selected == key,
              onTap: () => onChanged(key),
            ),
          )
          .toList(),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.p12,
          vertical: AppDimens.p8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.electricIndigo.withValues(alpha: 0.2)
              : AppColors.cardDark,
          borderRadius: BorderRadius.circular(AppDimens.r8),
          border: Border.all(
            color: selected ? AppColors.electricIndigo : AppColors.divider,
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
  }
}

class _AmountRangeBar extends StatelessWidget {
  final TextEditingController minController;
  final TextEditingController maxController;
  final FocusNode minFocus;
  final FocusNode maxFocus;
  final VoidCallback onClear;

  const _AmountRangeBar({
    required this.minController,
    required this.maxController,
    required this.minFocus,
    required this.maxFocus,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasAmountFilter =
        minController.text.trim().isNotEmpty ||
        maxController.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Amount Range',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            if (hasAmountFilter)
              GestureDetector(
                onTap: onClear,
                child: Text(
                  'Clear',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.electricIndigo,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _AmountInputBox(
                controller: minController,
                focusNode: minFocus,
                label: 'Min',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _AmountInputBox(
                controller: maxController,
                focusNode: maxFocus,
                label: 'Max',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AmountInputBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;

  const _AmountInputBox({
    required this.controller,
    required this.focusNode,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.p12,
        vertical: AppDimens.p8,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(AppDimens.r8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Text(
            '$label ',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          Expanded(
            child: EditableText(
              controller: controller,
              focusNode: focusNode,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
              cursorColor: AppColors.electricIndigo,
              backgroundCursorColor: AppColors.cardDark,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  final Expense expense;
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _ExpenseRow({
    required this.expense,
    required this.symbol,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final categoryLabel = (expense.customCategory?.trim().isNotEmpty ?? false)
        ? expense.customCategory!.trim()
        : expense.category.name;

    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showConfirmDialog(
        context,
        title: 'Delete Expense',
        message: 'Are you sure you want to delete "${expense.name}"?',
      ),
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppDimens.p24),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(AppDimens.r12),
        ),
        child: const Icon(Iconsax.trash, color: AppColors.error),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppDimens.p16),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(AppDimens.r12),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDimens.r8),
                ),
                child: Icon(
                  _categoryIcon(expense.category),
                  color: AppColors.error,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.name,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '$categoryLabel • ${DateFormat('MMM d').format(expense.date)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '-$symbol${expense.amount.toStringAsFixed(2)}',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(ExpenseCategory cat) {
    return switch (cat) {
      ExpenseCategory.food => Iconsax.coffee,
      ExpenseCategory.transport => Iconsax.car,
      ExpenseCategory.rent => Iconsax.house,
      ExpenseCategory.health => Iconsax.heart,
      ExpenseCategory.entertainment => Iconsax.game,
      ExpenseCategory.shopping => Iconsax.bag_2,
      ExpenseCategory.other => Iconsax.more,
    };
  }
}
