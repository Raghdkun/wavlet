import 'dart:ui';
import 'package:flutter/widgets.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double borderRadius;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = AppDimens.r16,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding ?? const EdgeInsets.all(AppDimens.p16),
          decoration: BoxDecoration(
            color: AppColors.cardDark.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? AppColors.divider.withValues(alpha: 0.3),
              width: AppDimens.cardBorderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
