import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../../core/widgets/animated_wave_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  String _currency = 'USD';
  int _step = 0; // 0 = welcome, 1 = name, 2 = currency

  final _currencies = const [
    ('USD', '\$', 'US Dollar'),
    ('SYP', '£S', 'Syrian Pound'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_onboarded', true);
    await prefs.setString('user_name', _nameController.text.trim());
    await prefs.setString('currency', _currency);
    if (!mounted) return;
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
    return Container(
      color: AppColors.deepNavy,
      child: Stack(
        children: [
          const Positioned.fill(
            child: AnimatedWaveBackground(fillPercent: 0.2),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimens.p24,
                padding.top + AppDimens.p48,
                AppDimens.p24,
                padding.bottom + AppDimens.p24,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _buildStep(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    return switch (_step) {
      0 => _WelcomeStep(
        key: const ValueKey(0),
        onNext: () => setState(() => _step = 1),
      ),
      1 => _NameStep(
        key: const ValueKey(1),
        controller: _nameController,
        focusNode: _nameFocus,
        onNext: () {
          if (_nameController.text.trim().isNotEmpty) {
            setState(() => _step = 2);
          }
        },
      ),
      _ => _CurrencyStep(
        key: const ValueKey(2),
        currencies: _currencies,
        selected: _currency,
        onSelect: (c) => setState(() => _currency = c),
        onComplete: _complete,
      ),
    };
  }
}

class _WelcomeStep extends StatelessWidget {
  final VoidCallback onNext;

  const _WelcomeStep({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 2),
        Text(
          'Welcome to',
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Wavlet',
          style: AppTypography.h1.copyWith(
            color: AppColors.pureWhite,
            fontSize: 48,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Feel your finances flow',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.aquaCyan),
        ),
        const Spacer(flex: 3),
        WavletButton(label: 'Get Started', onTap: onNext),
      ],
    );
  }
}

class _NameStep extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onNext;

  const _NameStep({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Text(
          "What's your name?",
          style: AppTypography.h2.copyWith(color: AppColors.pureWhite),
        ),
        const SizedBox(height: 8),
        Text(
          "We'll use this to personalize your experience",
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(AppDimens.r12),
            border: Border.all(color: AppColors.divider),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.p16,
            vertical: AppDimens.p16,
          ),
          child: EditableText(
            controller: controller,
            focusNode: focusNode,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            cursorColor: AppColors.electricIndigo,
            backgroundCursorColor: AppColors.cardDark,
          ),
        ),
        const Spacer(flex: 2),
        WavletButton(label: 'Continue', onTap: onNext),
      ],
    );
  }
}

class _CurrencyStep extends StatelessWidget {
  final List<(String, String, String)> currencies;
  final String selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onComplete;

  const _CurrencyStep({
    super.key,
    required this.currencies,
    required this.selected,
    required this.onSelect,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Text(
          'Choose your currency',
          style: AppTypography.h2.copyWith(color: AppColors.pureWhite),
        ),
        const SizedBox(height: 24),
        Expanded(
          flex: 4,
          child: ListView.separated(
            itemCount: currencies.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final (code, symbol, name) = currencies[i];
              final isSelected = code == selected;
              return GestureDetector(
                onTap: () => onSelect(code),
                child: Container(
                  padding: const EdgeInsets.all(AppDimens.p16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.electricIndigo.withValues(alpha: 0.15)
                        : AppColors.cardDark,
                    borderRadius: BorderRadius.circular(AppDimens.r12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.electricIndigo
                          : AppColors.divider,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.cardDarkAlt,
                          borderRadius: BorderRadius.circular(AppDimens.r8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          symbol,
                          style: AppTypography.h4.copyWith(
                            color: AppColors.pureWhite,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              code,
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              name,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.electricIndigo,
                          ),
                          child: const Center(
                            child: Icon(
                              IconData(0xe156, fontFamily: 'MaterialIcons'),
                              size: 16,
                              color: AppColors.pureWhite,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        WavletButton(label: 'Continue', onTap: onComplete),
      ],
    );
  }
}
