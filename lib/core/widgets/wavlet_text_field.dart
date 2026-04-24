import 'package:flutter/widgets.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';
import '../theme/app_typography.dart';

class WavletTextField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final String? prefix;

  const WavletTextField({
    super.key,
    required this.hint,
    this.controller,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
    this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(AppDimens.r12),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppDimens.p16),
      child: Row(
        children: [
          if (prefix != null)
            Padding(
              padding: const EdgeInsets.only(left: AppDimens.p16),
              child: Text(
                prefix!,
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.p16),
              child: EditableText(
                controller: controller ?? TextEditingController(),
                focusNode: FocusNode(),
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
                cursorColor: AppColors.electricIndigo,
                backgroundCursorColor: AppColors.cardDark,
                keyboardType: keyboardType,
                maxLines: maxLines,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
