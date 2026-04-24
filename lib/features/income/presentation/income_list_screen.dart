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
import '../data/income.dart';
import '../data/income_providers.dart';
import '../../onboarding/data/user_providers.dart';

enum _DateRangePreset { last7Days, last30Days, last90Days, all }

class IncomeListScreen extends ConsumerStatefulWidget {
  const IncomeListScreen({super.key});

  @override
  ConsumerState<IncomeListScreen> createState() => _IncomeListScreenState();
}

class _IncomeListScreenState extends ConsumerState<IncomeListScreen> {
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

  List<Income> _applyDateFilter(List<Income> items) {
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

  String _categoryKeyFor(Income item) {
    if (item.customCategory?.trim().isNotEmpty ?? false) return 'custom';
    return item.category.name;
  }

  List<Income> _applyFilters(List<Income> items) {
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

  Map<String, double> _totalByCurrency(List<Income> items) {
    final map = <String, double>{};
    for (final item in items) {
      map[item.currency] = (map[item.currency] ?? 0) + item.amount;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomeListProvider);
    final filteredIncomes = _applyFilters(incomes);
    final incomeByCurrency = _totalByCurrency(filteredIncomes);
    final hasCustomCategory = incomes.any(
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
                        'Income',
                        style: AppTypography.h2.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/income/add'),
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
                            color: AppColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppDimens.r12),
                          ),
                          child: const Icon(
                            Iconsax.arrow_down,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Income',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (incomeByCurrency.isEmpty)
                              Text(
                                '\$0.00',
                                style: AppTypography.amountSmall.copyWith(
                                  color: AppColors.success,
                                ),
                              )
                            else
                              ...incomeByCurrency.entries.map(
                                (e) => Text(
                                  '${currencySymbol(e.key)}${e.value.toStringAsFixed(2)}',
                                  style: AppTypography.amountSmall.copyWith(
                                    color: AppColors.success,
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
                  _IncomeCategoryFilterBar(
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
          if (filteredIncomes.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.wallet_add,
                      size: 48,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No income entries for this range',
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
                itemCount: filteredIncomes.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final income = filteredIncomes[index];
                  return _IncomeRow(
                        income: income,
                        symbol: currencySymbol(income.currency),
                        onTap: () =>
                            context.push('/income/edit', extra: income.id),
                        onDismiss: () {
                          ref
                              .read(incomeListProvider.notifier)
                              .delete(income.id);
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

class _IncomeCategoryFilterBar extends StatelessWidget {
  final String selected;
  final bool includeCustom;
  final ValueChanged<String> onChanged;

  const _IncomeCategoryFilterBar({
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
    final keys = <String>['all', ...IncomeCategory.values.map((e) => e.name)];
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

class _IncomeRow extends StatelessWidget {
  final Income income;
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _IncomeRow({
    required this.income,
    required this.symbol,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final categoryLabel = (income.customCategory?.trim().isNotEmpty ?? false)
        ? income.customCategory!.trim()
        : income.category.name;
    final frequencyLabel = switch (income.frequency) {
      IncomeFrequency.daily => 'Daily',
      IncomeFrequency.weekly => 'Weekly',
      IncomeFrequency.monthly => 'Monthly',
      IncomeFrequency.oneTime => 'One-time',
    };

    return Dismissible(
      key: ValueKey(income.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showConfirmDialog(
        context,
        title: 'Delete Income',
        message: 'Are you sure you want to delete "${income.name}"?',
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
                  color: AppColors.electricIndigo.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDimens.r8),
                ),
                child: Icon(
                  _categoryIcon(income.category),
                  color: AppColors.electricIndigo,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      income.name,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '$categoryLabel • $frequencyLabel • ${DateFormat('MMM d').format(income.date)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '+$symbol${income.amount.toStringAsFixed(2)}',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(IncomeCategory cat) {
    return switch (cat) {
      IncomeCategory.salary => Iconsax.briefcase,
      IncomeCategory.freelance => Iconsax.code,
      IncomeCategory.investment => Iconsax.chart,
      IncomeCategory.gift => Iconsax.gift,
      IncomeCategory.other => Iconsax.more,
    };
  }
}
