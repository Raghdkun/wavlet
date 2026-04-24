import 'package:flutter/widgets.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';
import '../theme/app_typography.dart';

class WavletButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool isExpanded;
  final bool isLoading;

  const WavletButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isExpanded = true,
    this.isLoading = false,
  });

  @override
  State<WavletButton> createState() => _WavletButtonState();
}

class _WavletButtonState extends State<WavletButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.isExpanded ? double.infinity : null,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.p24,
            vertical: AppDimens.p16,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.electricIndigo, AppColors.aquaCyan],
            ),
            borderRadius: BorderRadius.circular(AppDimens.r16),
            boxShadow: [
              BoxShadow(
                color: AppColors.electricIndigo.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: _LoadingIndicator(),
                  )
                : Text(
                    widget.label,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _LoadingIndicator extends StatefulWidget {
  const _LoadingIndicator();

  @override
  State<_LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<_LoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 6.28,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.pureWhite, width: 2),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.pureWhite,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
