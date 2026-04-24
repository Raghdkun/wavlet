import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/services/csv_exporter.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../expense/data/expense_providers.dart';
import '../../income/data/income_providers.dart';
import '../../onboarding/data/user_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  String _currency = 'USD';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _nameController.text = prefs.getString('user_name') ?? 'Friend';
      _currency = prefs.getString('currency') ?? 'USD';
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('currency', _currency);

    if (!mounted) return;

    ref.invalidate(userNameProvider);
    ref.invalidate(currencyProvider);

    setState(() => _isSaving = false);
    context.pop();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;

    return Container(
      color: AppColors.deepNavy,
      padding: EdgeInsets.fromLTRB(
        AppDimens.p24,
        padding.top + AppDimens.p16,
        AppDimens.p24,
        padding.bottom + AppDimens.p16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              Text(
                'Settings',
                style: AppTypography.h3.copyWith(color: AppColors.pureWhite),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Profile',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Name',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _InputBox(controller: _nameController, focusNode: _nameFocus),
                const SizedBox(height: 16),
                Text(
                  'Preferred Currency',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _CurrencyToggle(
                  selected: _currency,
                  onChanged: (value) => setState(() => _currency = value),
                ),
                const SizedBox(height: 20),
                WavletButton(
                  label: _isSaving ? 'Saving...' : 'Save Settings',
                  isLoading: _isSaving,
                  onTap: _save,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => context.push('/updates'),
            child: GlassCard(
              child: Row(
                children: [
                  const Icon(Iconsax.refresh, color: AppColors.aquaCyan),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'App Updates',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Iconsax.arrow_right_3,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context.push('/budgets'),
            child: GlassCard(
              child: Row(
                children: [
                  const Icon(Iconsax.chart_1, color: AppColors.electricIndigo),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Budgets',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Iconsax.arrow_right_3,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context.push('/recurring'),
            child: GlassCard(
              child: Row(
                children: [
                  const Icon(Iconsax.repeat, color: AppColors.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Recurring Rules',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Iconsax.arrow_right_3,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              final incomes = ref.read(incomeListProvider);
              final expenses = ref.read(expenseListProvider);
              final path = await CsvExporter.exportTransactions(
                incomes: incomes,
                expenses: expenses,
              );
              if (!context.mounted) return;
              _showExportResult(context, path);
            },
            child: GlassCard(
              child: Row(
                children: [
                  const Icon(Iconsax.export_1, color: AppColors.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Export CSV',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Iconsax.arrow_right_3,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showExportResult(BuildContext context, String path) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Export',
      pageBuilder: (_, __, ___) {
        return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: AppDimens.p24),
            padding: const EdgeInsets.all(AppDimens.p24),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(AppDimens.r16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Iconsax.tick_circle,
                  color: AppColors.success,
                  size: 40,
                ),
                const SizedBox(height: 12),
                Text(
                  'CSV exported!',
                  style: AppTypography.h4.copyWith(color: AppColors.pureWhite),
                ),
                const SizedBox(height: 8),
                Text(
                  path,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.p24,
                      vertical: AppDimens.p12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.electricIndigo,
                      borderRadius: BorderRadius.circular(AppDimens.r8),
                    ),
                    child: Text(
                      'OK',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InputBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  const _InputBox({required this.controller, required this.focusNode});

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
